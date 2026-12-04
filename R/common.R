# Helpers shared by the IV analyses. Nothing here depends on jamovi except iv_guard().

iv_fmt <- function(x, d = 3) formatC(x, format = "f", digits = d, drop0trailing = TRUE)

# Turn engine errors into readable jamovi messages.
iv_guard <- function(expr) tryCatch(expr, error = function(e) {
    m <- conditionMessage(e)
    if (grepl("singular|rank", m, ignore.case = TRUE) && !grepl("rank deficient|collinear|identify", m))
        m <- paste0(xl("The model could not be estimated; the variables may be perfectly collinear or have no variation."), " (", m, ")")
    jmvcore::reject(m)
})

iv_method_label <- function(method, k) {
    switch(method, ols = "OLS", `2sls` = "2SLS", liml = sprintf(xl("LIML (k = %s)"), iv_fmt(k, 4)),
           fuller = sprintf(xl("Fuller (k = %s)"), iv_fmt(k, 4)), kclass = sprintf(xl("k-class (k = %s)"), iv_fmt(k, 4)),
           gmm = xl("Two-step GMM"))
}

iv_vce_label <- function(res) {
    base <- switch(res$vce, classical = xl("Classical standard errors."), robust = xl("Heteroskedasticity-robust (HC1) standard errors."),
                   cluster = xl("Cluster-robust standard errors."), cluster2 = xl("Two-way cluster-robust standard errors."))
    if (isTRUE(res$small)) paste(base, xl("Small-sample corrections applied.")) else base
}

# Shared set-up of the diagnostic analyses: validates the selections, builds the sample and fits 2SLS with the chosen errors.
iv_setup <- function(opts, data) {
    pp <- iv_guard(iv_prepare(data, opts$outcome, opts$endog, opts$instruments, opts$controls, opts$absorb, opts$cluster, opts$weights))
    if (opts$vce %in% c("cluster", "cluster2") && length(opts$cluster) < (if (opts$vce == "cluster2") 2 else 1))
        jmvcore::reject(if (opts$vce == "cluster2") xl("Two-way clustering needs two cluster variables.")
                        else xl("Select a cluster variable for cluster-robust standard errors."))
    res <- iv_guard(iv_fit(pp, "2sls", vce = opts$vce, small = opts$small))
    list(pp = pp, res = res)
}

iv_ready <- function(opts) !is.null(opts$outcome) && length(opts$endog) > 0 && length(opts$instruments) > 0

# Drop the missing (NA or NaN) numeric entries of a row so that jamovi shows the empty cell (a dot) instead of the text "NaN".
nonan <- function(v) v[!vapply(v, function(x) length(x) == 1L && is.numeric(x) && is.na(x), logical(1))]


# ---- translation of strings built in R code -----------------------------------------------
# jmvcore::. () only works inside an R6 method; the helpers of this module are plain functions,
# so every analysis entry point and plot method stores a translator here first (iv_tr_set(self)).
.iv_i18n <- new.env()
iv_tr_set <- function(self) {
    .iv_i18n$f <- function(text) tryCatch(self$options$translate(text), error = function(e) text)
    invisible(NULL)
}
xl <- function(text) {
    f <- .iv_i18n$f
    if (is.null(f)) text else f(text)
}

# ---- results helpers -----------------------------------------------------------------------------------------------------------------
# The "notes" Html item holds only the start-up prompt ("Select ... to begin"); it is hidden once the analysis can run.
iv_prompt <- function(self, text = NULL) {
    nt <- self$results$notes
    if (is.null(text)) nt$setVisible(FALSE) else { nt$setContent(text); nt$setVisible(TRUE) }
}

# Messages about the state of the results (dropped rows, choices made for the user, warnings) are jmvcore Notices at the top of
# the results. `notes` is a character vector; an element named "warning" is shown as a warning, the others as information.
iv_notices <- function(self, notes) {
    if (length(notes) == 0) return(invisible(NULL))
    for (i in rev(seq_along(notes))) {
        ty <- if (identical(names(notes)[i], "warning")) jmvcore::NoticeType$WARNING else jmvcore::NoticeType$INFO
        self$results$insert(1, jmvcore::Notice$new(self$options, name = paste0(".note", i), type = ty, content = notes[[i]]))
    }
    invisible(NULL)
}

# Fill a row that was declared in .init(); a row that was not declared is added. Missing (NA/NaN) cells stay empty.
iv_set <- function(tbl, key, values) {
    v <- nonan(values); key <- iv_key(key)
    ok <- tryCatch({ tbl$setRow(rowKey = key, values = v); TRUE }, error = function(e) FALSE)
    if (!ok) tbl$addRow(rowKey = key, values = v)
    invisible(NULL)
}

# Super-title "95% Confidence Interval" over the two interval columns of a table.
iv_ci_titles <- function(tbl, level, lo = "lo", hi = "hi") {
    st <- sprintf(xl("%s%% Confidence Interval"), iv_fmt(level, 1))
    for (cn in c(lo, hi)) tbl$getColumn(cn)$setSuperTitle(st)
    invisible(NULL)
}

# Names of the coefficients of the exogenous controls (factors become dummies), with the constant unless fixed effects are absorbed.
iv_control_names <- function(data, controls, absorb = NULL) {
    nm <- character(0)
    if (length(controls)) nm <- tryCatch(colnames(iv_design(data, controls)), error = function(e) controls)
    if (length(absorb) == 0) nm <- c(nm, "(Intercept)")
    nm
}

# Row keys are compared with identical(), so 1 and 1L differ: numeric keys are always integers.
iv_key <- function(key) if (is.numeric(key)) as.integer(key) else key
iv_add <- function(tbl, key, values = list()) { tbl$addRow(rowKey = iv_key(key), values = values); invisible(NULL) }
