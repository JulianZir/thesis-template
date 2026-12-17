# EXAMPLE, replace it during the project. Tables, figures and numbers of the text.
#
# Input:  panel.rds, models.rds
# Output: tables/main.tex, figures/fig_outcome.pdf, numbers.tex

source("code/00_setup.R")

panel <- load_data("panel.rds")
models <- load_data("models.rds")

save_table(models, "main.tex", coef_map = c(treated = "Treated"), 
           gof_map = tribble(~raw, ~clean, ~fmt, "nobs", "Observations", 0, "r.squared", "$R^2$", 3))

p <- panel %>%
  group_by(year, group = if_else(unit <= 20, "Treated units", "Other units")) %>%
  summarise(outcome = mean(outcome), .groups = "drop") %>%
  ggplot(aes(year, outcome, colour = group)) +
  geom_line() +
  labs(x = NULL, y = "Outcome", colour = NULL) +
  theme_classic(base_size = 10) +
  theme(legend.position = "bottom")
save_figure(p, "fig_outcome.pdf")

save_numbers(c(
  nObs = format(nrow(panel), big.mark = ","),
  effectMain = sprintf("%.2f", coef(models[["(2)"]])[["treated"]])
))
