# Runs the testthat suite of the module (from the module folder):  Rscript tests/testthat.R
# Reference comparisons need AER, sandwich and fixest (iv engine) and ShiftShareSE (shift-share); they are skipped when a package is missing.
library(testthat)
lib <- Sys.getenv("IV_REFLIB"); if (nzchar(lib)) .libPaths(c(lib, .libPaths()))
path <- if (dir.exists("tests/testthat")) "tests/testthat" else "testthat"
test_dir(path, stop_on_failure = TRUE)
