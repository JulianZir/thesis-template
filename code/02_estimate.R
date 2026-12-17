# EXAMPLE, replace it during the project. Main regressions.
#
# Input:  panel.rds
# Output: models.rds

source("code/00_setup.R")

panel <- load_data("panel.rds")

# Standard errors are clustered at the level of the treatment
models <- list(
  "(1)" = feols(outcome ~ treated, panel, cluster = ~unit),
  "(2)" = feols(outcome ~ treated | unit + year, panel, cluster = ~unit)
)

save_data(models, "models.rds")
