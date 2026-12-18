# 07_schooling_scenarios.R
# Earnings and GDP gains when schooling and learning both rise. School-age
# EYS follows the schooling curve (06_schooling_curve.R) and HLO the
# learning paths (03_learning_paths.R), at the same pace. Pre-primary EYS is
# held at its 2025 level.
#
# Three scenarios for each country and pace:
#   learning:  HLO rises, EYS held at 2025 (equals 04_wage_gdp_gains.R)
#   schooling: EYS rises, HLO held at 2025
#   both:      both rise; the gain over the sum of the two is the
#              interaction (an extra year is worth more with more learning)
# A cohort's HLO gain is the path gain in the year it is aged 15; its EYS gain
# is the mean path gain over the years it is aged 6 to 17
# (cohort_eys_gain()). Earnings follow learning-adjusted years of school
# (earnings_gain_lays()); GDP follows the LTGM with gradual capital
# accumulation (functions/cohort_model.R).
#
# Inputs: output/tables/learning_paths.csv, schooling_curve.csv;
#   data/inputs/country_inputs.csv, eys_2025.csv, working_age_population.csv
# Outputs: output/tables/schooling_paths.csv, schooling_scenarios.csv,
#   schooling_long_run.csv

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(purrr)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "cohort_model.R"))

input_dir <- here("data", "inputs")
table_dir <- here("output", "tables")

base_year <- 2025
path_years <- base_year:extended_end
scenarios <- c("learning", "schooling", "both")

countries <- read_csv(file.path(input_dir, "country_inputs.csv"),
                      show_col_types = FALSE) |>
  left_join(read_csv(file.path(input_dir, "eys_2025.csv"),
                     show_col_types = FALSE), by = "iso3c")
schooling_curve <- read_csv(file.path(table_dir, "schooling_curve.csv"),
                            show_col_types = FALSE)
hlo_paths <- read_csv(file.path(table_dir, "learning_paths.csv"),
                      show_col_types = FALSE)

# Schooling paths ---------------------------------------------------------------
eys_paths <- expand_grid(select(countries, iso3c, eys_sa_2025),
                         pace = pace_names) |>
  mutate(path = map2(eys_sa_2025, pace, function(e0, p) {
    tibble(year = path_years,
           eys_sa = learning_path(e0, schooling_curve$level,
                                  schooling_curve[[p]], path_years))
  })) |>
  select(-eys_sa_2025) |>
  unnest(path)
stopifnot(all(eys_paths |>
                group_by(iso3c, pace) |>
                summarise(ok = all(diff(eys_sa) >= 0), .groups = "drop") |>
                pull(ok)),
          max(eys_paths$eys_sa) <= max(eys_ceiling, countries$eys_sa_2025))
write_csv(filter(eys_paths, year <= 2100),
          file.path(table_dir, "schooling_paths.csv"))

# Cohort gains ------------------------------------------------------------------
# Every cohort at work between 2026 and extended_end.
cohort_years <- (reform_start - work_age_max + age_at_test):
  (extended_end - work_age_min + age_at_test)

cohort_gains <- function(iso, p) {
  hlo <- filter(hlo_paths, iso3c == iso, pace == p)
  eys <- filter(eys_paths, iso3c == iso, pace == p)
  hlo_gain <- hlo$hlo[match(cohort_years, hlo$year)] - hlo$hlo[1]
  tibble(cohort_year = cohort_years,
         hlo_gain = if_else(cohort_years < reform_start, 0,
                            coalesce(hlo_gain, last(hlo$hlo) - hlo$hlo[1])),
         eys_gain = cohort_eys_gain(cohort_years, eys$year,
                                    eys$eys_sa - eys$eys_sa[1]))
}

population <- read_csv(file.path(input_dir, "working_age_population.csv"),
                       show_col_types = FALSE) |>
  pivot_longer(starts_with("age_"), names_to = "age", names_prefix = "age_",
               values_to = "population") |>
  mutate(age = as.integer(age))
population_by_country <- split(select(population, -iso3c),
                               population$iso3c)

# Simulation --------------------------------------------------------------------
#' Simulate the three scenarios for one country and pace.
#'
#' @param row One row of country inputs with a pace column.
#' @return Tibble by scenario and year (to 2100).
simulate_scenarios <- function(row) {
  gains <- cohort_gains(row$iso3c, row$pace)
  map_dfr(scenarios, function(s) {
    eys_gain <- if (s %in% c("schooling", "both")) gains$eys_gain else 0
    hlo_gain <- if (s %in% c("learning", "both")) gains$hlo_gain else 0
    earn <- tibble(cohort_year = gains$cohort_year,
                   earnings_gain = earnings_gain_lays(
                     row$eys_total, row$hlo_2025, eys_gain, hlo_gain))
    simulate_earnings(earn, population_by_country[[row$iso3c]],
                      row$labor_share, row$depreciation, row$capital_output,
                      row$investment_rate) |>
      filter(year <= 2100) |>
      transmute(iso3c = row$iso3c, pace = row$pace, scenario = s, year,
                entrant_wage_gain, workforce_gain, treated_share,
                gdp_capital)
  })
}

runs <- expand_grid(countries, pace = pace_names)
results <- map_dfr(seq_len(nrow(runs)), \(i) simulate_scenarios(runs[i, ]))

# The learning scenario reproduces the learning-only results.
check <- read_csv(file.path(table_dir, "wage_gdp_gains.csv"),
                  show_col_types = FALSE) |>
  inner_join(filter(results, scenario == "learning"),
             by = c("iso3c", "pace", "year"), suffix = c("", "_new"))
stopifnot(nrow(check) == nrow(filter(results, scenario == "learning")),
          max(abs(check$gdp_capital - check$gdp_capital_new)) < 1e-9,
          max(abs(check$entrant_wage_gain -
                    check$entrant_wage_gain_new)) < 1e-9)
write_csv(results, file.path(table_dir, "schooling_scenarios.csv"))

# Long-run gains ----------------------------------------------------------------
# Once HLO reaches 550 and school-age EYS reaches 11.5, every worker has been
# educated at those levels and capital has adjusted.
long_run <- countries |>
  transmute(iso3c,
            hlo_gain = pmax(hlo_ceiling - hlo_2025, 0),
            eys_gain = pmax(eys_ceiling - eys_sa_2025, 0),
            learning = earnings_gain_lays(eys_total, hlo_2025, 0, hlo_gain),
            schooling = earnings_gain_lays(eys_total, hlo_2025, eys_gain, 0),
            both = earnings_gain_lays(eys_total, hlo_2025, eys_gain,
                                      hlo_gain))
write_csv(long_run, file.path(table_dir, "schooling_long_run.csv"))

results |>
  filter(iso3c %in% c("NER", "NGA", "CIV"), pace == "q75",
         year %in% c(2040, 2050, 2060)) |>
  select(iso3c, scenario, year, gdp_capital) |>
  pivot_wider(names_from = scenario, values_from = gdp_capital) |>
  mutate(interaction = both - learning - schooling) |>
  print()
