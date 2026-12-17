# Runs the whole pipeline in order.
# Synthetic data: create them first with code/make_fake_data.R. Real data: USE_FAKE_DATA=FALSE in .Renviron, restart R.

scripts <- c(
  "01_prepare_data.R",   # raw data -> data set of the analysis
  "02_estimate.R",       # main regressions
  "03_results.R"         # tables, figures and numbers of the text
)

for (script in scripts) {
  message("\n==== ", script)
  source(file.path("code", script), local = new.env())   # own environment: no objects of the script before
}
