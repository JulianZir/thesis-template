# Reads the PDFs of the Zotero library without copying them. Zotero (Better BibLaTeX, "Keep updated") writes the paths
# of the PDFs into the field "file" of paper/references.bib; the texts are stored in .cache/lit/ (not in Git).
#
#   Rscript tools/lit.R list             all entries: key, year, PDF yes/no, title
#   Rscript tools/lit.R text <key>       full text of one entry, prints the path of the .txt
#   Rscript tools/lit.R grep <pattern>   searches all PDFs

args <- commandArgs(trailingOnly = TRUE)
bib <- paste(readLines("paper/references.bib", encoding = "UTF-8", warn = FALSE), collapse = "\n")
cache <- ".cache/lit"
dir.create(cache, recursive = TRUE, showWarnings = FALSE)

# One element per entry, from "@type{" to the next one
entries <- regmatches(bib, gregexpr("(?s)@\\w+\\{[^,\\s]+,.*?(?=\\n@|$)", bib, perl = TRUE))[[1]]
keys <- sub("(?s)^@\\w+\\{([^,]+),.*", "\\1", entries, perl = TRUE)
field <- function(entry, name) {
  hit <- regmatches(entry, regexec(paste0("\n\\s*", name, "\\s*=\\s*\\{([^\n]*)\\},?\\s*(\n|$)"), entry))[[1]]
  if (length(hit)) hit[2] else ""
}
pdf_of <- function(entry) {
  files <- strsplit(field(entry, "file"), ";")[[1]]
  files <- gsub("\\\\([:_&%#])", "\\1", gsub("\\\\\\\\", "/", files))   # escaped characters, Windows paths
  grep("\\.pdf$", files, value = TRUE, ignore.case = TRUE)[1]
}
pdfs <- vapply(entries, pdf_of, "", USE.NAMES = FALSE)

# Text of one PDF with page numbers; extracted once
extract <- function(i) {
  txt <- file.path(cache, paste0(gsub("[^A-Za-z0-9_-]", "_", keys[i]), ".txt"))
  if (!file.exists(txt) || file.mtime(txt) < file.mtime(pdfs[i])) {
    pages <- pdftools::pdf_text(pdfs[i])
    writeLines(paste0("=== page ", seq_along(pages), " of the PDF ===\n", pages), txt, useBytes = TRUE)
  }
  txt
}

command <- if (length(args)) args[1] else "list"
if (command == "list") {
  year <- substr(vapply(entries, function(e) paste0(field(e, "date"), field(e, "year")), ""), 1, 4)
  title <- gsub("[{}]", "", vapply(entries, field, "", name = "title"))
  cat(sprintf("%-45s %-5s %-4s %s\n", keys, year, ifelse(is.na(pdfs), "---", "PDF"), substr(title, 1, 80)), sep = "")
} else if (command == "text") {
  i <- match(args[2], keys)
  if (is.na(i)) stop("No entry with the key ", args[2])
  cat(if (is.na(pdfs[i])) "No PDF attached in Zotero" else extract(i), "\n")
} else if (command == "grep") {
  for (i in which(!is.na(pdfs) & file.exists(pdfs))) {
    lines <- readLines(extract(i), encoding = "UTF-8", warn = FALSE)
    page <- cumsum(grepl("^=== page ", lines))
    hits <- grep(args[2], lines, ignore.case = TRUE, perl = TRUE)
    cat(sprintf("%s, PDF page %d: %s\n", keys[i], page[hits], substr(trimws(lines[hits]), 1, 160)), sep = "")
  }
} else stop("Unknown command: ", command)
