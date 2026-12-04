# Writes the HTML of the setup guides and method notes (dev/docs_html/<lang>/<analysis>.guide.html and .notes.html) from dev/guide_source.R and the
# translations in dev/docs_tr.json. dev/html_to_md.py turns them into docs/<lang>/<analysis>.md. Run from the module folder:  Rscript dev/make_docs.R
suppressMessages(library(jsonlite))
tr <- fromJSON("dev/docs_tr.json", simplifyVector = FALSE)
keys <- c("iv", "ivcmp", "ivlate", "ivmte", "shiftshare", "ivfirst", "ivweak", "ivover", "ivplaus")
for (lang in c("en", "ja", "zh")) {
    dict <- if (lang == "en") list() else tr[[lang]]
    missing_tr <- character(0)
    xl <- function(text) { if (lang == "en") return(text); v <- dict[[text]]; if (is.null(v)) { missing_tr <<- c(missing_tr, text); text } else v }
    source("dev/guide_source.R", local = TRUE)
    dir.create(file.path("dev/docs_html", lang), recursive = TRUE, showWarnings = FALSE)
    missing_tr <- character(0)
    for (k in keys) for (part in c("guide", "notes")) {
        html <- if (part == "guide") iv_guide_html(k) else iv_notes_html(k)
        con <- file(file.path("dev/docs_html", lang, paste0(k, ".", part, ".html")), "w", encoding = "UTF-8"); writeLines(html, con); close(con)
    }
    if (lang != "en") { mt <- unique(missing_tr); cat(lang, ": ", length(mt), " fragment(s) without translation
", sep = ""); for (x in mt) cat("   ", substr(x, 1, 110), "
") }
}
cat("html written\n")

