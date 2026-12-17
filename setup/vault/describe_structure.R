# Describes the files in the vault without showing a single row: names, types, missing values, number of distinct
# values, ranges, and the categories of variables with few categories. Run only by you, on the real data, never by Claude.
#
# Output: structure_for_review.md in the vault. Review it, remove anything sensitive, then copy it to
# internal/structure.md as the basis of the synthetic data.

source("code/00_setup.R")
stopifnot(!use_fake)

max_categories <- 15   # categories are only listed for variables with at most this many
min_persons <- 10      # categories with fewer rows are not listed

describe_variable <- function(x, name) {
  range <- if (is.numeric(x) && !all(is.na(x))) {
    paste0(" | range (1st to 99th percentile): ", paste(signif(quantile(x, c(0.01, 0.99), na.rm = TRUE), 3), collapse = " to "))
  }
  counts <- table(as.character(x))
  categories <- if (!is.numeric(x) && length(counts) <= max_categories) {
    paste0(" | categories: ", paste(names(counts)[counts >= min_persons], collapse = "; "))
  }
  paste0("- `", name, "` (", class(x)[1], ") | missing: ", sum(is.na(x)), " | distinct: ", n_distinct(x), range, categories)
}

files <- list.files(data_dir, pattern = "\\.(csv|parquet|rds)$", recursive = TRUE)
lines <- map(files, function(file) {
  df <- load_data(file)
  c(paste("##", file), paste0("Rows: ", nrow(df), " | Variables: ", ncol(df)), "", imap_chr(df, describe_variable), "")
})
writeLines(c("# Data structure (REVIEW BEFORE SHARING)", "", unlist(lines)), file.path(data_dir, "structure_for_review.md"))
