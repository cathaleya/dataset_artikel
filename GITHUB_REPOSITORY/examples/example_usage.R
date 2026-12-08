# examples/example_usage.R — Minimal 5-second demonstration of screen_ordinal_ega()
source("R/screen_ordinal_ega.R")

data("bfi", package = "psych")
bfi_items <- na.omit(bfi[, 1:25])
bfi_dims <- rep(c("A", "C", "E", "N", "O"), each = 5)
bfi_neg <- c("A1", "C4", "C5", "E1", "E2", "O2", "O5")

# Screen authentic psych::bfi after reverse-scoring negatively keyed items
res_auth <- screen_ordinal_ega(
  data = bfi_items,
  dims = bfi_dims,
  B = 2000,
  categories = 1:6,
  reverse_cols = bfi_neg,
  null_method = "multinomial",
  seed = 2026
)
print(res_auth$summary)
print(res_auth$dimension_table)
