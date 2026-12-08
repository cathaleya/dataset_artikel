# simulation/run_monte_carlo_52cells.R — 52-cell Monte Carlo simulation (8 regimes, 100 reps/cell)
dir.create("outputs", showWarnings = FALSE, recursive = TRUE)
source("R/00_setup_packages.R")
source("R/screen_ordinal_ega.R")

set.seed(2026)
plan(multisession, workers = max(1, parallel::detectCores() - 1))

# Jittered fixed-marginal generator (partial quota smoothing)
gen_dgm_jitter <- function(N, K, p_per_dim, jitter_sd = 0.02,
                           target_probs = c(0.05, 0.20, 0.30, 0.30, 0.15), within_r = 0.23) {
  P <- K * p_per_dim
  dims <- rep(seq_len(K), each = p_per_dim)
  X <- matrix(0L, N, P)
  for (d in seq_len(K)) {
    f_d <- rnorm(N)
    for (j in which(dims == d)) {
      probs_j <- pmax(0.01, target_probs + rnorm(length(target_probs), 0, jitter_sd))
      probs_j <- probs_j / sum(probs_j)
      counts <- round(probs_j * N)
      counts[which.max(counts)] <- counts[which.max(counts)] + (N - sum(counts))
      template_vec <- sort(rep(seq_along(target_probs), times = counts))
      z <- sqrt(within_r) * f_d + sqrt(1 - within_r) * rnorm(N)
      col_vals <- integer(N)
      col_vals[order(z)] <- template_vec
      X[, j] <- col_vals
    }
  }
  list(X = X, dims = dims)
}

# Held-out skewed/weak-rho generator
gen_dgm_heldout_skewed <- function(N, K, p_per_dim, rho = 0.10, C = 5) {
  P <- K * p_per_dim
  dims <- rep(seq_len(K), each = p_per_dim)
  Phi <- matrix(rho, K, K); diag(Phi) <- 1
  eta <- mvtnorm::rmvnorm(N, sigma = Phi)
  X <- matrix(0L, N, P)
  base_tau <- qnorm(c(0.05, 0.18, 0.45, 0.78))
  for (j in seq_len(P)) {
    d <- dims[j]
    lam <- runif(1, 0.40, 0.72)
    ystar <- lam * eta[, d] + sqrt(1 - lam^2) * rnorm(N)
    X[, j] <- findInterval(ystar, base_tau + rnorm(1, 0, 0.25)) + 1L
  }
  list(X = X, dims = dims)
}

# Parallel-item authentic generator (identical item thresholds)
gen_dgm_parallel <- function(N, K, p_per_dim, rho = 0.35) {
  P <- K * p_per_dim
  dims <- rep(seq_len(K), each = p_per_dim)
  Phi <- matrix(rho, K, K); diag(Phi) <- 1
  eta <- mvtnorm::rmvnorm(N, sigma = Phi)
  X <- matrix(0L, N, P)
  tau <- qnorm(c(0.05, 0.25, 0.55, 0.85))
  for (j in seq_len(P)) {
    d <- dims[j]
    ystar <- 0.60 * eta[, d] + 0.80 * rnorm(N)
    X[, j] <- findInterval(ystar, tau) + 1L
  }
  list(X = X, dims = dims)
}

grid <- rbind(
  expand.grid(N = c(300, 800, 1600), K = c(4, 8), p_per_dim = c(4, 7),
              Regime = c("Idealized_Normal_rho0.35", "Hybrid_50pct", "Synthetic_FixedMarginal"), stringsAsFactors = FALSE),
  expand.grid(N = c(300, 800), K = 4, p_per_dim = c(4, 7),
              Regime = "Authentic_Parallel_rho0.35", stringsAsFactors = FALSE),
  expand.grid(N = c(300, 800), K = 4, p_per_dim = 5,
              Regime = c("Jitter_1pct", "Jitter_2pct", "Jitter_5pct"), stringsAsFactors = FALSE),
  expand.grid(N = c(150, 300, 800), K = c(4, 8), p_per_dim = 5,
              Regime = "HeldOut_Skewed_rho0.10", stringsAsFactors = FALSE)
)

n_rep <- 100
B_null <- 500

run_cell <- function(row_idx) {
  set.seed(2026 + row_idx) # Explicit per-cell seed
  pars <- grid[row_idx, ]
  res_list <- vector("list", n_rep)
  for (r in seq_len(n_rep)) {
    if (pars$Regime == "Idealized_Normal_rho0.35") {
      dat <- gen_dgm0(pars$N, pars$K, pars$p_per_dim, rho = 0.35)
    } else if (pars$Regime == "Authentic_Parallel_rho0.35") {
      dat <- gen_dgm_parallel(pars$N, pars$K, pars$p_per_dim, rho = 0.35)
    } else if (pars$Regime == "Synthetic_FixedMarginal") {
      dat <- gen_dgm1_fixed_marginal(pars$N, pars$K, pars$p_per_dim)
    } else if (pars$Regime == "Hybrid_50pct") {
      d0 <- gen_dgm0(pars$N, pars$K, pars$p_per_dim, rho = 0.35)
      d1 <- gen_dgm1_fixed_marginal(pars$N, pars$K, pars$p_per_dim)
      half_cols <- seq_len(floor(ncol(d0$X) / 2))
      d0$X[, half_cols] <- d1$X[, half_cols]
      dat <- d0
    } else if (pars$Regime == "Jitter_1pct") {
      dat <- gen_dgm_jitter(pars$N, pars$K, pars$p_per_dim, jitter_sd = 0.01)
    } else if (pars$Regime == "Jitter_2pct") {
      dat <- gen_dgm_jitter(pars$N, pars$K, pars$p_per_dim, jitter_sd = 0.02)
    } else if (pars$Regime == "Jitter_5pct") {
      dat <- gen_dgm_jitter(pars$N, pars$K, pars$p_per_dim, jitter_sd = 0.05)
    } else {
      dat <- gen_dgm_heldout_skewed(pars$N, pars$K, pars$p_per_dim, rho = 0.10)
    }

    scr <- screen_ordinal_ega(dat$X, dat$dims, B = B_null, null_method = "multinomial",
                              seed = 1000 * row_idx + r)$summary
    crl <- compute_careless_baseline(dat$X)
    ega_fit <- suppressMessages(EGAnet::EGA(dat$X, plot.EGA = FALSE))
    res_list[[r]] <- cbind(pars, Rep = r, scr, crl, EGA_K = ega_fit$n.dim)
  }
  do.call(rbind, res_list)
}

message("Running BRM Monte Carlo (", nrow(grid), " cells x ", n_rep, " reps)...")
all_res <- do.call(rbind, future_lapply(seq_len(nrow(grid)), run_cell, future.seed = TRUE))
write.csv(all_res, "outputs/brm_simulation_raw.csv", row.names = FALSE)

summary_tbl <- all_res %>%
  group_by(Regime, N, K, p_per_dim) %>%
  summarise(
    FDR_Flag_Rate_Unadj = mean(p_FDR_min < 0.025),
    Calibrated_Flag_Rate = mean(Flag_Anomaly),
    MCSE_Flag_Rate = sqrt(mean(Flag_Anomaly) * (1 - mean(Flag_Anomaly)) / dplyr::n()),
    Mean_FDR_min = mean(FDR_min),
    SD_FDR_min = sd(FDR_min),
    MCSE_FDR_min = sd(FDR_min) / sqrt(dplyr::n()),
    Mean_MRPI_max = mean(MRPI_max),
    SOI_Flag_Rate = mean(SOI_Flag),
    Longstring_gt15_Pct = mean(Pct_Longstring_gt15),
    Mahad_Flag_Pct = mean(Pct_Mahad_Flagged),
    EGA_Exact_K_Rate = mean(EGA_K == K),
    .groups = "drop"
  )

write.csv(summary_tbl, "outputs/Table2_BRM_Simulation_Summary.csv", row.names = FALSE)
writexl::write_xlsx(list(Table2_Summary = summary_tbl), "outputs/Table2_BRM_Simulation_Summary.xlsx")
message("Saved outputs/Table2_BRM_Simulation_Summary.csv & .xlsx")
