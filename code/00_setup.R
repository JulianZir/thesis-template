# Setup, loaded by every script: packages, switch between synthetic and real data, general functions.

library(tidyverse)
library(fixest)
library(modelsummary)

use_fake <- Sys.getenv("USE_FAKE_DATA", "TRUE") == "TRUE"
data_dir <- if (use_fake) "data/fake" else Sys.getenv("DATA_DIR", "data/raw")


# ---- 1. Data -------------------------------------------------------------------------------

# load_data("panel.rds") reads one file of the data folder
load_data <- function(file) {
  path <- file.path(data_dir, file)
  switch(tools::file_ext(file),
    csv = read_csv(path, show_col_types = FALSE),
    parquet = arrow::read_parquet(path),
    rds = readRDS(path)
  )
}

# Prepared data are saved next to the data they come from
save_data <- function(df, file) saveRDS(df, file.path(data_dir, file))

# Aggregated look at a data set that never shows single rows
peek <- function(df) {
  tibble(variable = names(df), class = map_chr(df, ~ class(.x)[1]),
         n_missing = map_int(df, ~ sum(is.na(.x))), n_distinct = map_int(df, n_distinct))
}


# ---- 2. Results ----------------------------------------------------------------------------
# Runs on real data write into the paper, runs on synthetic data into output/fake/, never into the paper.

paper_dir <- if (use_fake) "output/fake" else "paper"

result_path <- function(...) {
  path <- file.path(paper_dir, ...)
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  path
}

# cairo_pdf embeds the fonts, which print shops need
save_figure <- function(plot, file, height = 9) {
  ggsave(result_path("figures", file), plot, width = 16, height = height, units = "cm", device = cairo_pdf)
}

# Regression table in the usual layout, without caption and notes; both are written in the .tex file of the section
save_table <- function(models, file, ...) {
  cells <- modelsummary(models, output = "data.frame", fmt = 3, stars = c("*" = 0.1, "**" = 0.05, "***" = 0.01), ...)
  is_gof <- cells$part == "gof"
  label <- if_else(cells$statistic == "std.error", "", cells$term)
  values <- cells[names(models)] %>%
    mutate(across(everything(), ~ sub("(-?[0-9.,]+)", "$\\1$", .x)),       # real minus signs
           across(everything(), ~ sub("(\\*+)$", "$^{\\1}$", .x)))
  rows <- paste(do.call(paste, c(list(label), values, sep = " & ")), "\\\\")
  writeLines(c(sprintf("\\begin{tabular}{l%s}", strrep("c", length(models))), "\\toprule",
               paste(paste(c("", names(models)), collapse = " & "), "\\\\"), "\\midrule",
               rows[!is_gof], "\\midrule", rows[is_gof], "\\bottomrule", "\\end{tabular}"),
             result_path("tables", file))
}

# save_numbers(c(nObs = "1,000")) writes the numbers of the text as LaTeX macros, here \nObs
save_numbers <- function(numbers) {
  writeLines(c("% Written by code/03_results.R, do not edit",
               sprintf("\\newcommand{\\%s}{%s}", names(numbers), numbers)), result_path("numbers.tex"))
}

message(if (use_fake) "Using SYNTHETIC data." else "Using REAL data.")
