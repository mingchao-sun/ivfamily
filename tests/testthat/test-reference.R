test_that("2SLS, LIML, Fuller, GMM, tests and plausibly exogenous bounds agree with AER, sandwich, fixest", {
    skip_if_not_installed("AER"); skip_if_not_installed("sandwich"); skip_if_not_installed("fixest")
    r <- run_script("reference.R")
    expect_equal(r$status, 0L, info = paste(grep("FAIL", r$out, value = TRUE), collapse = "\n"))
})
test_that("marginal treatment effects recover a known MTE", {
    r <- run_script("mte.R")
    expect_equal(r$status, 0L, info = paste(grep("FAIL", r$out, value = TRUE), collapse = "\n"))
})
test_that("shift-share engine agrees with ShiftShareSE", {
    skip_if_not_installed("ShiftShareSE")
    r <- run_script("shiftshare.R")
    expect_equal(r$status, 0L, info = paste(grep("FAIL", r$out, value = TRUE), collapse = "\n"))
})
