# 01_screen_ordinal_ega.R — Core diagnostic tool & DGM generators for BRM

#' Pre-modeling forensic screening for ordinal matrices prior to EGA
#' @param data N x P data.frame or matrix of integer ordinal responses
#' @param dims Integer/character vector of length P assigning items to dimensions
#' @param B Number of row-bootstrap resamples (default 2000)
#' @param categories Integer vector of response categories (default 1:5)
#' @param reverse_cols Optional vector of column names or indices to reverse-score
#' @param null_method Null distribution method: "multinomial" (parametric per-item multinomial, unbiased E[FDR] ~ 1.00 for parallel items) or "row_bootstrap" (nonparametric row-wise bootstrap)
#' @param seed Random seed for bootstrap reproducibility
screen_ordinal_ega <- function(data, dims, B = 2000, categories = 1:5, reverse_cols = NULL,
                               null_method = c("multinomial", "row_bootstrap"), seed = 2026) {
  null_method <- match.arg(null_method)
  set.seed(seed)
  X <- as.matrix(data)
  if (!is.null(reverse_cols) && length(reverse_cols) > 0) {
    rev_sum <- min(categories) + max(categories)
    if (is.character(reverse_cols)) {
      rev_idx <- match(reverse_cols, colnames(X))
      rev_idx <- rev_idx[!is.na(rev_idx)]
    } else {
      rev_idx <- reverse_cols
    }
    if (length(rev_idx) > 0) {
      X[, rev_idx] <- rev_sum - X[, rev_idx, drop = FALSE]
    }
  }
  N <- nrow(X)
  P <- ncol(X)
  dim_levels <- unique(dims)
  C <- length(categories)

  calc_dim_sd <- function(mat, idx) {
    sub <- mat[, idx, drop = FALSE]
    cat_sds <- vapply(categories, function(cat_val) {
      counts <- colSums(sub == cat_val, na.rm = TRUE)
      sd(counts)
    }, numeric(1))
    mean(cat_sds)
  }

  dim_results <- lapply(dim_levels, function(d) {
    idx <- which(dims == d)
    obs_sd <- calc_dim_sd(X, idx)
    sub <- X[, idx, drop = FALSE]
    pooled_probs <- vapply(categories, function(cat_val) {
      mean(sub == cat_val, na.rm = TRUE)
    }, numeric(1))
    pooled_probs <- pooled_probs / max(sum(pooled_probs), 1e-12)
    n_eff <- max(1L, as.integer(round(mean(colSums(!is.na(sub))))))

    if (null_method == "multinomial") {
      boot_sds <- replicate(B, {
        cnt_mat <- stats::rmultinom(length(idx), size = n_eff, prob = pooled_probs)
        mean(apply(cnt_mat, 1, stats::sd))
      })
    } else {
      boot_sds <- replicate(B, {
        r_idx <- sample.int(N, size = N, replace = TRUE)
        calc_dim_sd(X[r_idx, idx, drop = FALSE], seq_along(idx))
      })
    }

    med_boot <- median(boot_sds)
    p025_boot <- as.numeric(quantile(boot_sds, 0.025))
    fdr_median <- obs_sd / med_boot
    fdr_p025 <- obs_sd / p025_boot
    p_fdr <- (1 + sum(boot_sds <= obs_sd)) / (B + 1)

    pooled_pct <- 100 * pooled_probs
    mrpi <- max(abs(pooled_pct - round(pooled_pct)))

    data.frame(
      Dimension = as.character(d),
      n_items = length(idx),
      Observed_SD = obs_sd,
      Bootstrap_Median = med_boot,
      Bootstrap_p025 = p025_boot,
      FDR_median = fdr_median,
      FDR_p025 = fdr_p025,
      p_FDR = p_fdr,
      MRPI = mrpi,
      stringsAsFactors = FALSE
    )
  })

  dim_table <- do.call(rbind, dim_results)

  # Between-dimension score correlations & item-level correlation separation
  dim_scores <- sapply(dim_levels, function(d) {
    rowMeans(X[, which(dims == d), drop = FALSE], na.rm = TRUE)
  })
  cor_scores <- cor(dim_scores, use = "pairwise.complete.obs")
  off_diag <- abs(cor_scores[upper.tri(cor_scores)])
  max_abs_r <- max(off_diag)

  item_cor <- cor(X, use = "pairwise.complete.obs")
  within_vals <- c()
  between_vals <- c()
  for (i in seq_len(P - 1)) {
    for (j in (i + 1):P) {
      if (dims[i] == dims[j]) {
        within_vals <- c(within_vals, item_cor[i, j])
      } else {
        between_vals <- c(between_vals, item_cor[i, j])
      }
    }
  }
  mean_r_within <- mean(within_vals, na.rm = TRUE)
  mean_r_between <- mean(between_vals, na.rm = TRUE)
  soi_ratio <- abs(mean_r_between) / max(abs(mean_r_within), 1e-6)
  soi_flag <- as.integer(max_abs_r < 0.10 & mean_r_within > 0.15 & soi_ratio < 0.10)

  list(
    dimension_table = dim_table,
    summary = data.frame(
      FDR_min = min(dim_table$FDR_median),
      p_FDR_min = min(dim_table$p_FDR),
      MRPI_max = max(dim_table$MRPI),
      Max_abs_dim_r = max_abs_r,
      Mean_r_within = mean_r_within,
      Mean_r_between = mean_r_between,
      SOI_Flag = soi_flag,
      Flag_Anomaly = as.integer(min(dim_table$FDR_median) < 0.25 & min(dim_table$p_FDR) < (0.025 / length(dim_levels)))
    )
  )
}

#' Row-level careless responding baseline detectors
compute_careless_baseline <- function(data) {
  X <- as.data.frame(data)
  ls_vals <- careless::longstring(X)
  irv_vals <- careless::irv(X)
  md_vals <- careless::mahad(X, plot = FALSE, flag = TRUE)
  data.frame(
    Pct_Longstring_gt15 = 100 * mean(ls_vals > 15, na.rm = TRUE),
    Median_Longstring = median(ls_vals, na.rm = TRUE),
    Mean_IRV = mean(irv_vals, na.rm = TRUE),
    Pct_Mahad_Flagged = 100 * mean(md_vals$flagged, na.rm = TRUE)
  )
}

#' DGM-0: Genuine correlated ordinal data
gen_dgm0 <- function(N, K, p_per_dim, rho = 0.35, C = 5) {
  P <- K * p_per_dim
  dims <- rep(seq_len(K), each = p_per_dim)
  Phi <- matrix(rho, K, K); diag(Phi) <- 1
  eta <- mvtnorm::rmvnorm(N, sigma = Phi)
  X <- matrix(0L, N, P)
  base_tau <- qnorm(seq(1, C - 1) / C)
  for (j in seq_len(P)) {
    d <- dims[j]
    lam <- runif(1, 0.45, 0.75)
    ystar <- lam * eta[, d] + sqrt(1 - lam^2) * rnorm(N)
    tau <- base_tau + rnorm(1, 0, 0.25)
    X[, j] <- findInterval(ystar, tau) + 1L
  }
  list(X = X, dims = dims)
}

#' DGM-1: Block-independent with fixed integer-percentage marginals (forensic mechanism)
gen_dgm1_fixed_marginal <- function(N, K, p_per_dim, target_probs = c(0.10, 0.20, 0.30, 0.25, 0.15), within_r = 0.25) {
  P <- K * p_per_dim
  dims <- rep(seq_len(K), each = p_per_dim)
  X <- matrix(0L, N, P)
  counts <- round(target_probs * N)
  counts[which.max(counts)] <- counts[which.max(counts)] + (N - sum(counts))
  template_vec <- rep(seq_along(target_probs), times = counts)

  for (d in seq_len(K)) {
    f_d <- rnorm(N)
    for (j in which(dims == d)) {
      z <- sqrt(within_r) * f_d + sqrt(1 - within_r) * rnorm(N)
      ord <- order(z)
      col_vals <- integer(N)
      col_vals[ord] <- sort(template_vec)
      X[, j] <- col_vals
    }
  }
  list(X = X, dims = dims)
}

#' Polychoric Parallel Analysis + EFA (minres + oblimin) comparator
eval_efa_pa <- function(data, K) {
  X <- as.data.frame(data)
  pa <- tryCatch(
    suppressMessages(suppressWarnings(
      psych::fa.parallel(X, cor = "poly", fa = "fa", n.iter = 20, plot = FALSE)
    )),
    error = function(e) NULL
  )
  pa_k <- if (!is.null(pa)) pa$nfact else NA_integer_

  efa_fit <- tryCatch(
    suppressMessages(suppressWarnings(
      psych::fa(X, nfactors = K, cor = "poly", rotate = "oblimin", fm = "minres")
    )),
    error = function(e) NULL
  )
  mean_pri <- max_cross <- max_fcor <- NA_real_
  if (!is.null(efa_fit)) {
    L <- abs(unclass(efa_fit$loadings))
    pri <- apply(L, 1, max)
    sec <- apply(L, 1, function(r) sort(r, decreasing = TRUE)[min(2, ncol(L))])
    mean_pri <- mean(pri, na.rm = TRUE)
    max_cross <- max(sec, na.rm = TRUE)
    if (!is.null(efa_fit$Phi)) {
      phi_mat <- abs(efa_fit$Phi)
      max_fcor <- max(phi_mat[upper.tri(phi_mat)], na.rm = TRUE)
    }
  }

  data.frame(
    PA_K = pa_k,
    EFA_Mean_Primary_Loading = mean_pri,
    EFA_Max_Cross_Loading = max_cross,
    EFA_Max_Factor_r = max_fcor
  )
}
