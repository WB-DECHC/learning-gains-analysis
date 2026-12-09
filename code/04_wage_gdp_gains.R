# 04_wage_gdp_gains.R
# Earnings and GDP gains when learning rises along each path
# (03_learning_paths.R) and better-educated cohorts replace older workers
# (functions/cohort_model.R). Each cohort aged 15 in year c scores
# path[c] - path[2025] higher and starts work at 20; earnings rise with
# learning-adjusted years of school (HCI+ return); GDP follows the LTGM with
# and without a capital response.
#
# Inputs: output/tables/learning_paths.csv; data/inputs/country_inputs.csv,
#   working_age_population.csv
# Outputs: output/tables/wage_gdp_gains.csv, long_run_gains.csv;
#   output/figures/fig3_wage_gdp_gains_<iso3c>.png

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(purrr)
library(ggplot2)
library(scales)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "cohort_model.R"))
source(here("code", "functions", "plot_functions.R"))

input_dir <- here("data", "inputs")
table_dir <- here("output", "tables")
figure_dir <- here("output", "figures")

countries <- read_csv(file.path(input_dir, "country_inputs.csv"),
                      show_col_types = FALSE)

# Cohort gains: HLO at age 15 over the 2025 level.
cohort_gains <- read_csv(file.path(table_dir, "learning_paths.csv"),
                         show_col_types = FALSE) |>
  group_by(iso3c, pace) |>
  mutate(hlo_gain = hlo - hlo[year == min(year)]) |>
  ungroup() |>
  filter(year >= reform_start) |>
  select(iso3c, pace, cohort_year = year, hlo_gain)

population <- read_csv(file.path(input_dir, "working_age_population.csv"),
                       show_col_types = FALSE) |>
  pivot_longer(starts_with("age_"), names_to = "age", names_prefix = "age_",
               values_to = "population") |>
  mutate(age = as.integer(age))
population_by_country <- split(select(population, -iso3c),
                               population$iso3c)
gains_by_path <- split(select(cohort_gains, cohort_year, hlo_gain),
                       paste(cohort_gains$iso3c, cohort_gains$pace))

# Simulation ------------------------------------------------------------------
results <- expand_grid(countries, pace = pace_names) |>
  mutate(sim = pmap(
    list(iso3c, pace, eys_total, labor_share, depreciation, capital_output,
         investment_rate),
    function(iso, p, eys, b, d, ky, s0) {
      simulate_country(gains_by_path[[paste(iso, p)]], eys,
                       population_by_country[[iso]], b, d, ky, s0)
    })) |>
  select(iso3c, pace, sim) |>
  unnest(sim) |>
  filter(year <= 2100) |>
  select(iso3c, pace, year, entrant_wage_gain, workforce_gain,
         treated_share, gdp_no_capital, gdp_capital, gdp_quick_capital)

first_work_year <- reform_start + work_age_min - age_at_test
stopifnot(
  !anyNA(results),
  all(results$workforce_gain[results$year < first_work_year] == 0),
  all(results |> group_by(iso3c, pace) |>
        summarise(ok = all(diff(gdp_capital) >= -1e-12), .groups = "drop") |>
        pull(ok))
)
write_csv(results, file.path(table_dir, "wage_gdp_gains.csv"))

# Long-run gain: earnings gain of cohorts educated once scores reach the
# ceiling. Every pace keeps rising until the ceiling (the typical pace only
# very slowly), so the pace changes the timing but not the end point. With
# all workers treated and capital adjusted, GDP per capita rises by the same
# proportion.
long_run <- expand_grid(select(countries, iso3c, hlo_2025, eys_total),
                        pace = pace_names) |>
  mutate(hlo_gain = pmax(hlo_ceiling - hlo_2025, 0)) |>
  select(iso3c, pace, hlo_gain, eys_total) |>
  mutate(long_run_gain = earnings_gain(hlo_gain, eys_total)) |>
  select(-eys_total)
write_csv(long_run, file.path(table_dir, "long_run_gains.csv"))

results |>
  filter(iso3c == focus_country, year %in% c(2050, 2060)) |>
  select(pace, year, entrant_wage_gain, gdp_capital) |>
  print()

# Figure 3: focus country ------------------------------------------------------
fig3 <- plot_cohort_gains(
  filter(results, iso3c == focus_country, pace == figure_pace),
  long_run$long_run_gain[long_run$iso3c == focus_country &
                           long_run$pace == figure_pace])
ggsave(file.path(figure_dir, paste0("fig3_wage_gdp_gains_", focus_country,
                                    ".png")),
       fig3, width = 11, height = 6.6, dpi = 300, bg = "white")
