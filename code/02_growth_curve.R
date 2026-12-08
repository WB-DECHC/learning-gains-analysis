# 02_growth_curve.R
# How fast do test scores rise at each level of learning? Following Mahler et
# al. (2026, PRWP 11350), the annual change in harmonized test scores (HLO) is
# modelled as a function of the HLO level with quantile regressions on a
# quadratic in the level. The quadratic avoids the spikes a B-spline shows at
# the ends of the support, where data are thin (compare_curve_forms.R). The
# 50th, 75th and 95th quantiles (settings.R) give paces of
# improvement from typical to among the fastest observed at the same level.
#
# 1. Sample: international and regional assessments, rounds up to 2019
#    (before COVID-19 school closures).
# 2. Sustained trends: within each country and assessment, every window of
#    three consecutive rounds spanning at least six years. Gain = OLS slope of
#    HLO on year (points a year); level = fitted HLO at the window start.
#    Declines are kept: the quantiles describe all trends, not only gains.
# 3. Curves: rq(gain ~ level + level^2) at each pace quantile, and the mean
#    (least squares), used only over levels informed by at least 10 countries.
#
# Inputs: data/inputs/hlo_test_panel.csv, country_inputs.csv
# Outputs: output/tables/growth_spells.csv, growth_curve.csv,
#   growth_curve_support.csv; output/figures/fig1_growth_curve.png

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(purrr)
library(ggplot2)
library(ggrepel)
library(quantreg)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "plot_functions.R"))

input_dir <- here("data", "inputs")
table_dir <- here("output", "tables")
figure_dir <- here("output", "figures")

last_round <- 2019
rounds_per_window <- 3
min_window_years <- 6
curve_formula <- gain ~ level + I(level^2)
min_countries_support <- 10
# Spells labelled in Figure 1: extremes (Qatar, Cameroon), large countries
# and notable outliers among countries of 5 million or more.
label_spells <- tribble(
  ~iso3c, ~test, ~start_year, ~name, ~nudge_x, ~nudge_y,
  "QAT", "TIMSS", 2007, "Qatar", 0, 0,
  "CMR", "PASEC", 2006, "Cameroon", 0, 0,
  "BRA", "LLECE", 2006, "Brazil", 0, 0,
  "IDN", "PISA", 2012, "Indonesia", 0, 0,
  "ZAF", "TIMSS", 2003, "South Africa", 0, 0,
  "ARE", "TIMSS", 2011, "United Arab Emirates", 0, 0,
  "TUR", "PISA", 2006, "Turkiye", 5, 2.5,
  "MYS", "TIMSS", 2003, "Malaysia", 0, 0,
  "USA", "PIRLS", 2006, "United States", 15, 6,
  "DEU", "PISA", 2003, "Germany", -25, 5
)

# Spells --------------------------------------------------------------------
panel <- read_csv(file.path(input_dir, "hlo_test_panel.csv"),
                  show_col_types = FALSE)

#' Rolling OLS trends over windows of consecutive rounds.
#'
#' @param years Round years for one country and assessment (sorted).
#' @param scores HLO scores matching years.
#' @return Tibble with one row per window: start and end year, gain (points
#'   a year) and level (fitted HLO at window start).
rolling_trends <- function(years, scores) {
  n_windows <- length(years) - rounds_per_window + 1
  if (n_windows < 1) return(tibble())
  map_dfr(seq_len(n_windows), function(i) {
    idx <- i:(i + rounds_per_window - 1)
    fit <- lm(scores[idx] ~ years[idx])
    tibble(start_year = years[idx[1]], end_year = years[max(idx)],
           gain = unname(coef(fit)[2]),
           level = unname(coef(fit)[1] + coef(fit)[2] * years[idx[1]]))
  })
}

spells <- panel |>
  filter(year <= last_round) |>
  arrange(iso3c, test, year) |>
  group_by(iso3c, test) |>
  reframe(rolling_trends(year, hlo_mf)) |>
  filter(end_year - start_year >= min_window_years)

countries <- read_csv(file.path(input_dir, "country_inputs.csv"),
                      show_col_types = FALSE) |>
  select(iso3c, country)
spells <- left_join(spells, countries, by = "iso3c")
write_csv(spells, file.path(table_dir, "growth_spells.csv"))

# Support: levels informed by at least 10 countries ---------------------------
# Lower bound: the 10th-lowest country minimum level; upper bound: the
# 10th-highest country maximum level.
by_country <- spells |>
  group_by(iso3c) |>
  summarise(lo = min(level), hi = max(level))
support <- tibble(
  lower = sort(by_country$lo)[min_countries_support],
  upper = sort(by_country$hi, decreasing = TRUE)[min_countries_support])
write_csv(support, file.path(table_dir, "growth_curve_support.csv"))

# Quantile regressions --------------------------------------------------------
level_grid <- tibble(level = seq(ceiling(support$lower),
                                 floor(support$upper), by = 1))

quantile_curves <- map(pace_quantiles, function(tau) {
  fit <- rq(curve_formula, tau = tau, data = spells)
  predict(fit, newdata = level_grid)
}) |>
  set_names(pace_names)
fit_mean <- lm(curve_formula, data = spells)

growth_curve <- bind_cols(level_grid, as_tibble(quantile_curves)) |>
  mutate(mean = predict(fit_mean, newdata = level_grid))

# Higher quantiles must give faster paces at every level.
stopifnot(all(apply(as.matrix(growth_curve[pace_names]), 1,
                    \(x) all(diff(x) > 0))))
write_csv(growth_curve, file.path(table_dir, "growth_curve.csv"))

message("Spells: ", nrow(spells), " from ", n_distinct(spells$iso3c),
        " countries; support HLO ", round(support$lower), " to ",
        round(support$upper))

# Figure 1 ------------------------------------------------------------------
fig1 <- plot_growth_curve(spells, growth_curve, label_spells)
ggsave(file.path(figure_dir, "fig1_growth_curve.png"), fig1, width = 11,
       height = 6.6, dpi = 300, bg = "white")
