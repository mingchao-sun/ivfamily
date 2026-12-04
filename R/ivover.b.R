# jamovi analysis class: overidentification, orthogonality (C) and endogeneity tests.

ivoverClass <- R6::R6Class(
    "ivoverClass",
    inherit = ivoverBase,
    private = list(

        .init = function() {
            iv_tr_set(self)
            opts <- self$options
            o <- list(outcome = opts$outcome, endog = unique(c(opts$endog, opts$endogTest)), instruments = unique(c(opts$instruments, opts$suspects)),
                      controls = opts$controls, absorb = opts$absorb, cluster = opts$cluster, weights = opts$weights, vce = opts$vce, small = opts$small)
            if (!iv_ready(o)) { iv_prompt(self, xl("<p>Select an outcome, at least one endogenous regressor and at least as many excluded instruments (instruments to test count as instruments).</p>")); return() }
            iv_prompt(self, NULL)
            if (length(opts$suspects) > 0)
                iv_add(self$results$ctest, 1, list(label = paste(opts$suspects, collapse = ", ")))
            tested <- if (length(opts$endogTest) > 0) opts$endogTest else o$endog
            iv_add(self$results$endog, 1, list(label = paste(tested, collapse = ", ")))
            if (isTRUE(opts$showEach))
                for (z in o$instruments) iv_add(self$results$each, z, list(label = z))
        },

        .run = function() {
            iv_tr_set(self)
            opts <- self$options
            # A variable can sit in one box only, so the instruments to test and the regressors to test are in addition to the
            # other boxes: they are used as instruments / endogenous regressors too.
            o <- list(outcome = opts$outcome, endog = unique(c(opts$endog, opts$endogTest)), instruments = unique(c(opts$instruments, opts$suspects)),
                      controls = opts$controls, absorb = opts$absorb, cluster = opts$cluster, weights = opts$weights, vce = opts$vce, small = opts$small)
            if (!iv_ready(o)) {
                iv_prompt(self, xl("<p>Select an outcome, at least one endogenous regressor and at least as many excluded instruments (instruments to test count as instruments).</p>"))
                return()
            }
            iv_prompt(self, NULL)
            st <- iv_setup(o, self$data)
            pp <- st$pp; res <- st$res
            nm <- res$endog; ins <- pp$instr
            lab <- function(v) paste(v, collapse = ", ")

            ot <- self$results$overid
            if (!is.null(res$J)) {
                iv_set(ot, 1, list(stat = res$J$label, value = res$J$stat, df = res$J$df, p = res$J$p))
                ot$setNote("h0", xl("H0: all excluded instruments are valid (uncorrelated with the error). Rejection means at least one instrument is invalid or effects differ across instruments."))
            } else if (length(ins) == length(nm)) {
                ot$setNote("exact", xl("The model is exactly identified: validity of the instruments cannot be tested."))
            } else {
                ot$setNote("na", xl("Not available: too few clusters for the cluster-robust weight matrix."))
            }

            if (length(opts$suspects) > 0) {
                ct <- self$results$ctest
                private$.checkpoint()
                r <- iv_guard(iv_orthog_test(pp, res, opts$suspects))
                iv_set(ct, 1, list(label = lab(opts$suspects), C = r$C, df = r$df, p = r$p))
                ct$setNote("c", xl("C = difference between the Hansen J of the full instrument set and of the set without the tested instruments. H0: the tested instruments are valid, given that the others are."))
            }

            et <- self$results$endog
            tested <- if (length(opts$endogTest) > 0) opts$endogTest else nm
            private$.checkpoint()
            r <- iv_guard(iv_endog_test(pp, res, tested))
            iv_set(et, 1, list(label = lab(tested), C = r$C, df = r$df, p = r$p))
            et$setNote("c", xl("H0: the tested regressors can be treated as exogenous (OLS is consistent). Rejection supports instrumenting them. Valid only if the remaining instruments are valid."))

            if (isTRUE(opts$showEach)) {
                tb <- self$results$each
                k <- 0
                private$.checkpoint()
                for (z in ins) {
                    rr <- tryCatch(iv_orthog_test(pp, res, z), error = function(e) NULL)
                    k <- k + 1
                    if (is.null(rr)) iv_set(tb, z, nonan(list(label = z, C = NaN, df = 1L, p = NaN)))
                    else iv_set(tb, z, list(label = z, C = rr$C, df = rr$df, p = rr$p))
                }
                tb$setNote("n", xl("Not available (blank) when dropping the instrument would leave the model underidentified or, with cluster errors, when clusters are too few."))
            }

            notes <- character(0)
            if (pp$n_drop > 0) notes <- c(notes, sprintf(xl("%d observation(s) with missing values were dropped."), pp$n_drop))
            iv_notices(self, notes)
        }
    )
)
