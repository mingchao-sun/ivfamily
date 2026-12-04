test_that("all analyses run on the sample data (tests/smoke.R)", {
    r <- run_script("smoke.R")
    expect_equal(r$status, 0L, info = paste(tail(r$out, 15), collapse = "\n"))
})
