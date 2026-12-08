# run_all.R — Portable Master Reproduction Script for Behavior Research Methods
# Run from the root of OSF_REPOSITORY: setwd("path/to/OSF_REPOSITORY"); source("run_all.R")

get_script_dir <- function() {
  for (i in rev(seq_len(sys.nframe()))) {
    f <- sys.frame(i)$ofile
    if (!is.null(f)) return(dirname(normalizePath(f)))
  }
  cmd_args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", cmd_args, value = TRUE)
  if (length(file_arg) > 0) return(dirname(normalizePath(sub("^--file=", "", file_arg[1]))))
  if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
    p <- tryCatch(rstudioapi::getSourceEditorContext()$path, error = function(e) "")
    if (nzchar(p)) return(dirname(p))
  }
  getwd()
}

proj_dir <- get_script_dir()
if (file.exists(file.path(proj_dir, "R/screen_ordinal_ega.R"))) {
  setwd(proj_dir)
}
stopifnot(file.exists("R/screen_ordinal_ega.R"))
message("Working directory set to: ", getwd())

dir.create("outputs", showWarnings = FALSE, recursive = TRUE)
dir.create("figures", showWarnings = FALSE, recursive = TRUE)

source("R/00_setup_packages.R")
source("simulation/run_monte_carlo_52cells.R")
source("benchmark/run_bfi_and_clone.R")
source("figures/generate_figures_1_to_3.R")

sink("sessionInfo.txt")
cat("=== R Session Info for OSF Reproducibility ===\n")
cat("Timestamp:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), "\n\n")
print(sessionInfo())
sink()

message("All analyses complete. Check outputs/, figures/, and sessionInfo.txt.")
