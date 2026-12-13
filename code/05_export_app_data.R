# 05_export_app_data.R
# Writes the static JSON files an interactive app would load, following the
# World Bank Atlas pattern (sdga2025): data are prepared in R and shipped as
# JSON, and the browser recomputes paths by stepping along the growth curve.
# The files hold everything needed to rerun the model client-side when a user
# changes assumptions (pace, return to learning, capital parameters), plus
# the default results for each country.
#
# Inputs: data/inputs/country_inputs.csv, working_age_population.csv,
#   region_members.csv, region_inputs.csv, region_working_age_population.csv;
#   output/tables/growth_curve.csv, growth_curve_support.csv,
#   growth_spells.csv, learning_paths.csv, wage_gdp_gains.csv,
#   long_run_gains.csv
# Outputs (output/app_data/): parameters.json, growth_curve.json,
#   growth_spells.json, countries.json, countries/<iso3c>.json (regions and
#   other groups included, under their World Bank code)

library(here)
library(dplyr)
library(readr)
library(purrr)
library(tidyr)
library(jsonlite)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "cohort_model.R"))
source(here("code", "functions", "region_inputs.R"))

input_dir <- here("data", "inputs")
table_dir <- here("output", "tables")
app_dir <- here("output", "app_data")
country_dir <- file.path(app_dir, "countries")
dir.create(country_dir, recursive = TRUE, showWarnings = FALSE)

read_table <- function(dir, file) {
  read_csv(file.path(dir, file), show_col_types = FALSE)
}
write_app_json <- function(x, file) {
  write_json(x, file, auto_unbox = TRUE, digits = 5, na = "null")
}

countries <- read_economies(input_dir)
members <- read_table(input_dir, "region_members.csv")
population <- read_working_age_population(input_dir)
growth_curve <- read_table(table_dir, "growth_curve.csv")
support <- read_table(table_dir, "growth_curve_support.csv")
spells <- read_table(table_dir, "growth_spells.csv")
paths <- read_table(table_dir, "learning_paths.csv") |> filter(year <= 2100)
gains <- read_table(table_dir, "wage_gdp_gains.csv")
long_run <- read_table(table_dir, "long_run_gains.csv")
milestones <- read_table(table_dir, "learning_path_milestones.csv")

# Model parameters ------------------------------------------------------------
write_app_json(list(
  base_year = min(paths$year),
  reform_start = reform_start,
  age_at_test = age_at_test,
  work_age_min = work_age_min,
  work_age_max = work_age_max,
  return_per_lays = return_per_lays,
  hlo_max = hlo_max,
  labor_share_bounds = labor_share_bounds,
  investment_target = investment_target,
  investment_persistence = investment_persistence,
  quick_capital_lag = quick_capital_lag,
  extended_end = extended_end,
  oecd_average = mean(countries$hlo_2025[countries$oecd]),
  hlo_ceiling = hlo_ceiling,
  paces = tibble(id = pace_names, quantile = pace_quantiles,
                 label = unname(pace_labels))
), file.path(app_dir, "parameters.json"))

# Growth curve and the spells behind it ---------------------------------------
# The curve is cut at the ceiling, as in the paths.
write_app_json(list(support = as.list(support),
                    curve = filter(growth_curve, level <= hlo_ceiling)),
               file.path(app_dir, "growth_curve.json"))
write_app_json(spells, file.path(app_dir, "growth_spells.json"))

# Country list ----------------------------------------------------------------
# type: "country", "region", "income" or "other" (other World Bank groups).
# earnings_gain_10: earnings gain of a cohort whose HLO is 10 points higher.
write_app_json(countries |>
                 transmute(iso3c, country, type, region, income_group,
                           hlo_2025, eys_total,
                           earnings_gain_10 = earnings_gain(10, eys_total)),
               file.path(app_dir, "countries.json"))

# One file per country: inputs, population and default results -----------------
# Population: one row per year (2026-2100), one column per age (20-64).
work_ages <- paste0("age_", work_age_min:work_age_max)

walk(countries$iso3c, function(iso) {
  pop <- filter(population, iso3c == iso) |> arrange(year)
  by_pace <- map(set_names(pace_names), function(p) {
    list(
      hlo = round(paths$hlo[paths$iso3c == iso & paths$pace == p], 2),
      results = gains |>
        filter(iso3c == iso, pace == p) |>
        select(-iso3c, -pace),
      long_run_gain = long_run$long_run_gain[long_run$iso3c == iso &
                                               long_run$pace == p],
      milestones = as.list(milestones |>
                             filter(iso3c == iso, pace == p) |>
                             select(year_400, year_450, year_500,
                                    year_oecd_average, hlo_plateau,
                                    year_plateau, hlo_2030, hlo_2050,
                                    hlo_2100))
    )
  })
  # Regions and other groups also list the countries they average over.
  group_members <- sort(countries$country[
    countries$iso3c %in% members$iso3c[members$code == iso]])
  write_app_json(c(list(
    inputs = as.list(filter(countries, iso3c == iso) |>
                       select(-hlo_2010, -hlo_2015, -hlo_2020, -type,
                              -n_countries)),
    # Past HLO in the HCI+ (2010-2025), for the history on the path chart.
    history = countries |>
      filter(iso3c == iso) |>
      select(starts_with("hlo_")) |>
      pivot_longer(everything(), names_to = "year", names_prefix = "hlo_",
                   values_to = "hlo") |>
      filter(!is.na(hlo)) |>
      mutate(year = as.integer(year)),
    path_years = sort(unique(paths$year)),
    population = list(years = pop$year,
                      ages = work_age_min:work_age_max,
                      values = unname(as.matrix(pop[work_ages]))),
    paces = by_pace
  ), if (length(group_members) > 0) list(members = I(group_members))),
  file.path(country_dir, paste0(iso, ".json")))
})

message("App data: ", length(list.files(country_dir)), " country files in ",
        app_dir)
