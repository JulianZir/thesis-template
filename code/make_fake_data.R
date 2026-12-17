# EXAMPLE, replace it during the project. Synthetic data with the structure of the real data; all values are invented.
# They show that the code runs, not what the results are.
#
# Output: data/fake/raw.csv

source("code/00_setup.R")
if (!use_fake) stop("USE_FAKE_DATA is not TRUE: this script only writes synthetic data.")
set.seed(1)

fake <- expand_grid(unit = 1:40, year = 2000:2019) %>%
  mutate(treated = as.integer(unit <= 20 & year >= 2010),
         outcome = 10 + unit / 10 + 0.1 * (year - 2000) + rnorm(n()))

write_csv(fake, "data/fake/raw.csv")
