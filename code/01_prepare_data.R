# EXAMPLE, replace it during the project. Data set of the analysis.
#
# Input:  raw.csv
# Output: panel.rds  one row per unit and year

source("code/00_setup.R")

panel <- load_data("raw.csv") %>%
  filter(!is.na(outcome))

save_data(panel, "panel.rds")
