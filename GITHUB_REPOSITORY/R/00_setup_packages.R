# 00_setup_packages.R — Install and load required R packages for ARTIKEL 1 (BRM)
required_pkgs <- c(
  "EGAnet", "psych", "GPArotation", "lavaan", "careless", "mvtnorm",
  "future", "future.apply", "ggplot2", "dplyr", "tidyr", "writexl"
)

missing_pkgs <- required_pkgs[!vapply(required_pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_pkgs) > 0) {
  message("Installing missing packages: ", paste(missing_pkgs, collapse = ", "))
  install.packages(missing_pkgs, repos = "https://cloud.r-project.org")
}

invisible(lapply(required_pkgs, library, character.only = TRUE))
dir.create("output", showWarnings = FALSE, recursive = TRUE)
dir.create("figures", showWarnings = FALSE, recursive = TRUE)
message("All BRM packages loaded successfully.")
