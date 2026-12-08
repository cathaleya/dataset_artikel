# benchmark/run_bfi_and_clone.R — Reverse-coded psych::bfi benchmark & Simulated Fixed-Marginal Clone
dir.create("outputs", showWarnings = FALSE, recursive = TRUE)
source("R/00_setup_packages.R")
source("R/screen_ordinal_ega.R")

set.seed(2026)

# 1. Open-access benchmark: psych::bfi (complete cases N = 2,436, 25 items, 5 factors, 6-point)
data("bfi", package = "psych")
bfi_items <- na.omit(bfi[, 1:25])
bfi_dims <- rep(c("A", "C", "E", "N", "O"), each = 5)
bfi_neg_cols <- c("A1", "C4", "C5", "E1", "E2", "O2", "O5")

scr_bfi <- screen_ordinal_ega(
  data = bfi_items,
  dims = bfi_dims,
  B = 1000,
  categories = 1:6,
  reverse_cols = bfi_neg_cols,
  null_method = "multinomial",
  seed = 2026
)
crl_bfi <- compute_careless_baseline(bfi_items)
bfi_rev <- bfi_items
bfi_rev[, bfi_neg_cols] <- 7 - bfi_rev[, bfi_neg_cols]
efa_bfi <- eval_efa_pa(bfi_rev, K = 5)

# 2. Simulated fixed-marginal clone matching N = 2,436, K = 5, p = 5, C = 6
syn_clone <- gen_dgm1_fixed_marginal(
  N = nrow(bfi_items), K = 5, p_per_dim = 5,
  target_probs = c(0.10, 0.15, 0.20, 0.25, 0.20, 0.10), within_r = 0.25
)
scr_syn <- screen_ordinal_ega(
  data = syn_clone$X,
  dims = syn_clone$dims,
  B = 1000,
  categories = 1:6,
  null_method = "multinomial",
  seed = 2026
)
crl_syn <- compute_careless_baseline(syn_clone$X)
efa_syn <- eval_efa_pa(syn_clone$X, K = 5)

bench_tbl <- rbind(
  cbind(Dataset = "psych::bfi (Authentic)", scr_bfi$summary, crl_bfi, efa_bfi),
  cbind(Dataset = "Simulated Fixed-Marginal Clone", scr_syn$summary, crl_syn, efa_syn)
)
write.csv(bench_tbl, "outputs/Table3_BRM_Empirical_Benchmark.csv", row.names = FALSE)
message("Saved outputs/Table3_BRM_Empirical_Benchmark.csv")
