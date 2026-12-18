# 06_schooling_curve.R
# How fast does schooling rise at each level? The same method as the test
# score curve (02_growth_curve.R), applied to expected years of school (EYS)
# with pre-primary, as in the HCI+ (at most 13 years).
#
# 1. Sample: the annual HCI+ EYS panel, 1999-2019 (before COVID-19 school
#    closures). Values carried forward from the year before are dropped
#    (01_prepare_inputs.R). Gaps in pre-primary EYS are interpolated.
# 2. Sustained trends: windows of eight consecutive years, starting every
#    four years, in which every year has an estimate made with the same
#    method (with or without the adjustment for repetition). Switches in
#    method shift EYS by up to a year and would otherwise look like progress.
#    Gain = OLS slope of EYS on year (years a year); level = fitted EYS at the
#    window start. Declines are kept.
# 3. Curves: rq(gain ~ level + level^2) at each pace quantile, and the mean,
#    used only over levels informed by at least 10 countries.
#
# Inputs: data/inputs/eys_panel.csv, country_inputs.csv
# Outputs: output/tables/schooling_spells.csv, schooling_curve.csv,
#   schooling_curve_support.csv; output/figures/fig4_schooling_curve.png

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

curve_formula <- gain ~ level + I(level^2)
min_countries_support <- 10
eys_grid_step <- 0.05

# Spells ----------------------------------------------------------------------
panel <- read_csv(file.path(input_dir, "eys_panel.csv"),
                  show_col_types = FALSE) |>
  filter(year <= eys_last_year)

#' OLS trends over windows of consecutive years with one estimation method.
#'
#' @param df One country's panel (year, eys_total, eys_sa_type), sorted.
#' @return Tibble with one row per window: start and end year, gain (years
#'   a year), level (fitted EYS at window start) and method.
eys_trends <- function(df) {
  first <- min(df$year)
  last <- max(df$year) - eys_window_years + 1
  if (last < first) return(tibble())
  map_dfr(seq(first, last, by = eys_window_step), function(y0) {
    w <- filter(df, year >= y0, year < y0 + eys_window_years)
    if (nrow(w) < eys_window_years || n_distinct(w$eys_sa_type) > 1) {
      return(tibble())
    }
    fit <- lm(eys_total ~ year, data = w)
    tibble(start_year = y0, end_year = y0 + eys_window_years - 1,
           gain = unname(coef(fit)[2]),
           level = unname(coef(fit)[1] + coef(fit)[2] * y0),
           method = w$eys_sa_type[1])
  })
}

countries <- read_csv(file.path(input_dir, "country_inputs.csv"),
                      show_col_types = FALSE) |>
  select(iso3c, country)
spells <- panel |>
  arrange(iso3c, year) |>
  group_by(iso3c) |>
  group_modify(~ eys_trends(.x)) |>
  ungroup() |>
  left_join(countries, by = "iso3c")
write_csv(spells, file.path(table_dir, "schooling_spells.csv"))

# Support: levels informed by at least 10 countries ---------------------------
by_country <- spells |>
  group_by(iso3c) |>
  summarise(lo = min(level), hi = max(level))
support <- tibble(
  lower = sort(by_country$lo)[min_countries_support],
  upper = sort(by_country$hi, decreasing = TRUE)[min_countries_support])
write_csv(support, file.path(table_dir, "schooling_curve_support.csv"))
stopifnot(eys_ceiling <= support$upper)

# Quantile regressions --------------------------------------------------------
# The grid stops at the ceiling (settings.R): paths stop rising there.
level_grid <- tibble(level = seq(floor(support$lower / eys_grid_step) *
                                   eys_grid_step,
                                 eys_ceiling, by = eys_grid_step))

quantile_curves <- map(pace_quantiles, function(tau) {
  fit <- rq(curve_formula, tau = tau, data = spells)
  predict(fit, newdata = level_grid)
}) |>
  set_names(pace_names)
fit_mean <- lm(curve_formula, data = spells)

schooling_curve <- bind_cols(level_grid, as_tibble(quantile_curves)) |>
  mutate(mean = predict(fit_mean, newdata = level_grid))

stopifnot(all(apply(as.matrix(schooling_curve[pace_names]), 1,
                    \(x) all(diff(x) > 0))))
write_csv(schooling_curve, file.path(table_dir, "schooling_curve.csv"))

message("Schooling spells: ", nrow(spells), " from ",
        n_distinct(spells$iso3c), " countries; support EYS ",
        round(support$lower, 1), " to ", round(support$upper, 1))

# Figure 4 --------------------------------------------------------------------
fig4 <- plot_schooling_curve(spells, schooling_curve)
ggsave(file.path(figure_dir, "fig4_schooling_curve.png"), fig4, width = 11,
       height = 6.6, dpi = 300, bg = "white")
