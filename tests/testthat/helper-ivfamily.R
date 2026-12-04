# Loads the module code (development use from the module folder) and defines helpers.
library(testthat)
root <- normalizePath(file.path(test_path(), "..", ".."))
if (!exists("iv_fit")) {
    suppressMessages({library(jmvcore); library(R6); library(ggplot2)})
    for (f in c(file.path(root, "R", "00jmv.R"), list.files(file.path(root, "R"), "^engine_.*[.]R$", full.names = TRUE), file.path(root, "R", "common.R"),
                list.files(file.path(root, "R"), "[.]h[.]R$", full.names = TRUE), list.files(file.path(root, "R"), "[.]b[.]R$", full.names = TRUE))) source(f)
}
cg <- read.csv(file.path(root, "data", "cigarettes_sw.csv"))
# Headless calls need every optional variable given explicitly (jamovi supplies them itself).
run <- function(fn, d, ...) {
    a <- list(...)
    fm <- formals(fn)
    for (n in setdiff(names(fm)[vapply(fm, function(z) identical(z, quote(expr = )), logical(1))], c("data", names(a)))) a[n] <- list(NULL)
    do.call(fn, c(list(data = d), a))
}
# Runs one of the stand-alone check scripts of tests/ in a fresh R and returns its exit status and output.
run_script <- function(f) {
    old <- setwd(root); on.exit(setwd(old))
    out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), file.path("tests", f), stdout = TRUE, stderr = TRUE))
    list(status = attr(out, "status") %||% 0L, out = out)
}
`%||%` <- function(a, b) if (is.null(a)) b else a
