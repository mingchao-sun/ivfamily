# The tables are declared in .init() and filled in .run(): the rows must be the same (no row added twice), the confidence-interval
# columns carry the "x% Confidence Interval" super-title, and messages are Notices rather than text in the results.
ci <- list(outcome = "lq", endog = "lp", instruments = c("tdiff", "tax_r"), controls = "li", vce = "robust")

test_that("iv: coefficient rows are declared once and the interval columns have a super-title", {
    r <- do.call(run, c(list(iv, cg), ci, list(showFirst = TRUE, showOls = TRUE)))
    expect_equal(nrow(r$coef$asDF), 3)
    expect_equal(r$coef$asDF$term, c("lp", "li", "(Intercept)"))
    expect_equal(nrow(r$first$asDF), 2)
    expect_equal(nrow(r$ols$asDF), 1)
    expect_match(r$coef$getColumn("lo")$superTitle, "95% Confidence Interval")
})

test_that("ivweak and ivfirst rows keep their declared number", {
    w <- do.call(run, c(list(ivweak, cg), ci))
    expect_equal(nrow(w$tests$asDF), 3)
    expect_equal(nrow(w$csets$asDF), 4)
    f <- do.call(run, c(list(ivfirst, cg), ci))
    expect_equal(nrow(f$each$asDF), 1)
    expect_true(nrow(f$joint$asDF) >= 3)
})

test_that("start-up prompt is shown until the analysis can run, then hidden", {
    e <- run(iv, cg, outcome = "lq")
    expect_true(e$notes$visible)
    r <- do.call(run, c(list(iv, cg), ci))
    expect_false(r$notes$visible)
})

test_that("a choice made for the user is reported as a Notice", {
    cg3 <- cg; cg3$lq[1:3] <- NA
    r <- do.call(run, c(list(iv, cg3), ci))
    types <- vapply(r$items, function(z) class(z)[1], "")
    expect_true("Notice" %in% types)
})

test_that("plots and tables are cleared by every option that changes them", {
    for (n in c("iv", "ivcmp", "ivfirst", "ivlate", "ivmte", "ivover", "ivplaus", "ivweak", "shiftshare")) {
        a <- yaml::yaml.load_file(file.path(root, "jamovi", paste0(n, ".a.yaml")))
        r <- yaml::yaml.load_file(file.path(root, "jamovi", paste0(n, ".r.yaml")))
        model <- intersect(c("outcome", "endog", "instruments", "controls", "absorb", "treat", "treatment", "instrument", "covs", "region", "sector", "share", "shock", "weights"),
                           vapply(a$options, function(o) o$name, ""))
        for (it in r$items) if (it$type %in% c("Table", "Image"))
            expect_true(all(model %in% unlist(it$clearWith)), info = paste(n, it$name))
    }
})
