# Formal check of the thesis before it goes to anybody. Run tools/compile.sh first.
#   Rscript tools/check.R

files <- c("paper/main.tex", "paper/preamble.tex", list.files("paper/sections", "\\.tex$", full.names = TRUE))
raw <- lapply(files, readLines, encoding = "UTF-8", warn = FALSE)
text <- lapply(raw, function(x) gsub("(?<!\\\\)%.*", "", x, perl = TRUE))   # without comments
names(raw) <- names(text) <- files
all_text <- paste(unlist(text), collapse = "\n")

report <- function(title, found) {
  if (length(found)) cat("\n[!] ", title, "\n", paste0("    ", found, "\n"), sep = "") else cat("[ok] ", title, "\n", sep = "")
}
# Places of a pattern as file:line
where <- function(pattern, skip = character(), source = text) {
  unlist(lapply(setdiff(files, skip), function(f) {
    n <- grep(pattern, source[[f]], perl = TRUE)
    if (length(n)) paste0(f, ":", n, "  ", substr(trimws(source[[f]][n]), 1, 90))
  }))
}
# Contents of all \command{a,b}
keys_of <- function(command) {
  hits <- regmatches(all_text, gregexpr(paste0("\\\\", command, "(\\[[^]]*\\])*\\{[^}]*\\}"), all_text, perl = TRUE))[[1]]
  unique(trimws(unlist(strsplit(sub(".*\\{([^}]*)\\}$", "\\1", hits), ","))))
}

# ---- Source files ----
report("Open placeholders \\ph{}", where("\\\\ph\\{", skip = "paper/preamble.tex"))
report("Marks left in the text (TODO, EXAMPLE, [verify])", where("TODO|EXAMPLE|\\[verify\\]", source = raw))
report("Date that changes with every run (\\today)", where("\\\\today"))
labels <- grep("^(fig|tab):", keys_of("label"), value = TRUE)
report("Tables and figures never mentioned in the text", setdiff(labels, keys_of("(?:[cC]ref|ref|autoref)")))
bib <- readLines("paper/references.bib", encoding = "UTF-8", warn = FALSE)
bib_keys <- trimws(sub("^@\\w+\\{([^,]+),.*", "\\1", grep("^@\\w+\\{", bib, value = TRUE)))
cited <- keys_of("(?:[a-zA-Z]*cite[a-zA-Z]*)\\*?")
report("Cited, but not in references.bib", setdiff(cited, bib_keys))

# ---- Compiled PDF ----
if (!file.exists("paper/main.pdf")) stop("No paper/main.pdf: run sh tools/compile.sh first.")
log <- readLines(".cache/main.log", warn = FALSE, encoding = "latin1")
report("Undefined references or citations", unique(grep("undefined", log, value = TRUE, useBytes = TRUE)))
wide <- regmatches(log, regexpr("Overfull \\\\hbox \\([0-9.]+pt.*", log, useBytes = TRUE))
report("Lines or tables wider than the page (more than 5pt)", wide[as.numeric(sub(".*\\(([0-9.]+)pt.*", "\\1", wide)) > 5])
fonts <- pdftools::pdf_fonts("paper/main.pdf")
report("Fonts not embedded (risk in print)", unique(fonts$name[!fonts$embedded]))

# ---- Length ----
body <- unlist(text[grepl("/0[1-9]_", files)])
body <- gsub("(?s)\\\\begin\\{(table|figure|equation|align)\\*?\\}.*?\\\\end\\{\\1\\*?\\}", " ", paste(body, collapse = "\n"), perl = TRUE)
body <- gsub("\\\\(label|[cC]ref|ref|input|includegraphics)(\\[[^]]*\\])?\\{[^}]*\\}", " x ", body, perl = TRUE)
body <- gsub("\\$[^$]*\\$", " x ", gsub("\\\\[a-zA-Z]+\\*?", " ", body))
words <- sum(grepl("[[:alnum:]]", strsplit(body, "\\s+")[[1]]))
cat("\nWords, introduction to conclusion, without tables and figures: about ", words,
    "\nPages of the PDF: ", pdftools::pdf_info("paper/main.pdf")$pages, "\n", sep = "")
