# 01_prepare_inputs.R
# Builds the model inputs from the source files in data/raw/: one row per
# country with HCI+ data, the HLO test panel for the growth curve and the
# working-age population. Regions and other country groups get the same inputs,
# as population-weighted averages of their countries (functions/region_inputs.R).
#
# Inputs (data/raw/; provenance in README.md):
#   hci_plus_index.csv            HCI+ 2026 (HLO and expected years of school)
#   hlo_test_panel.csv            HLO by country, assessment and round
#   wpp_population_single_age.csv UN WPP 2024, single ages, 2024-2100
#   ltgm_country_parameters.csv   LTGM v5.74 capital parameters
#   oecd_members.csv              OECD members (38)
#   population_2023.csv           total population, weights of the HCI+ app
#   CLASS.xlsx                    World Bank country groups
#   eys_panel.csv                 Annual EYS, 1999-2024 (pull_eys_panel.R)
# Outputs (data/inputs/):
#   country_inputs.csv, hlo_test_panel.csv, working_age_population.csv
#   region_members.csv, region_inputs.csv, region_working_age_population.csv
#   eys_2025.csv, eys_panel.csv

library(here)
library(dplyr)
library(readr)
library(tidyr)

source(here("code", "functions", "cohort_model.R"))
source(here("code", "functions", "region_inputs.R"))

raw_dir <- here("data", "raw")
input_dir <- here("data", "inputs")

assessments <- c("PISA", "TIMSS", "PIRLS", "LLECE", "PASEC", "SACMEQ",
                 "PILNA")

read_raw <- function(file) {
  read_csv(file.path(raw_dir, file), show_col_types = FALSE)
}

# HLO test panel --------------------------------------------------------------
# International and regional assessments only; EGRA, MICS and national
# assessments are not comparable over time within the same test.
hlo_panel <- read_raw("hlo_test_panel.csv") |>
  filter(test %in% assessments, !is.na(hlo_mf)) |>
  select(iso3c, test, year, hlo_mf)
stopifnot(!anyDuplicated(select(hlo_panel, iso3c, test, year)))
write_csv(hlo_panel, file.path(input_dir, "hlo_test_panel.csv"))

# Country inputs --------------------------------------------------------------
oecd_members <- read_raw("oecd_members.csv")

ltgm <- read_raw("ltgm_country_parameters.csv") |>
  select(iso3c, labor_share, depreciation, capital_output, investment_rate)

# Expected years of school include pre-primary, as in the HCI+.
hci_plus <- read_raw("hci_plus_index.csv")
countries <- hci_plus |>
  transmute(iso3c, country = wbcountryname, region = wbregion,
            income_group = wbincomegroup, hlo_2010 = hlo_mf_2010,
            hlo_2015 = hlo_mf_2015, hlo_2020 = hlo_mf_2020,
            hlo_2025 = hlo_mf_2025,
            eys_total = eys_pp_mf_2025 + eys_mf_2025) |>
  filter(!is.na(hlo_2025), !is.na(eys_total)) |>
  left_join(ltgm, by = "iso3c") |>
  mutate(oecd = iso3c %in% oecd_members$iso3c,
         labor_share = pmin(pmax(labor_share, labor_share_bounds[1]),
                            labor_share_bounds[2]))

# Gaps in LTGM parameters are filled with the income-group mean.
ltgm_cols <- c("labor_share", "depreciation", "capital_output",
               "investment_rate")
countries <- countries |>
  mutate(ltgm_imputed = if_any(all_of(ltgm_cols), is.na)) |>
  group_by(income_group) |>
  mutate(across(all_of(ltgm_cols), \(x) coalesce(x, mean(x, na.rm = TRUE)))) |>
  ungroup() |>
  arrange(iso3c)

stopifnot(
  !anyNA(select(countries, -income_group, -hlo_2010, -hlo_2015, -hlo_2020)),
  !anyDuplicated(countries$iso3c),
  sum(countries$oecd) == nrow(oecd_members)
)
write_csv(countries, file.path(input_dir, "country_inputs.csv"))

# Working-age population ------------------------------------------------------
# Ages 20-64 from the first reform year to 2100 (end of the projections).
work_ages <- paste0("age_", work_age_min:work_age_max)
population <- read_raw("wpp_population_single_age.csv") |>
  filter(iso3c %in% countries$iso3c, year >= reform_start) |>
  select(iso3c, year, all_of(work_ages))
stopifnot(setequal(population$iso3c, countries$iso3c),
          !anyNA(population))
write_csv(population, file.path(input_dir, "working_age_population.csv"))

# Regions and other groups ----------------------------------------------------
# Kept in separate files, so that country_inputs.csv holds countries only.
weights <- read_raw("population_2023.csv") |>
  select(iso3c, population = population_2023)
stopifnot(all(countries$iso3c %in% weights$iso3c), !anyNA(weights$population))

members <- hci_plus |>
  select(iso3c, region = wbregion, income_group = wbincomegroup) |>
  region_members(file.path(raw_dir, "CLASS.xlsx")) |>
  filter(iso3c %in% countries$iso3c) |>
  arrange(match(type, c("region", "income", "other")), code, iso3c)
write_csv(members, file.path(input_dir, "region_members.csv"))

regions <- average_country(members, countries, weights) |>
  arrange(match(type, c("region", "income", "other")), iso3c)
stopifnot(
  !anyNA(select(regions, -hlo_2010, -hlo_2015, -hlo_2020)),
  # Every country belongs to exactly one region.
  setequal(members$iso3c[members$type == "region"], countries$iso3c),
  sum(regions$n_countries[regions$type == "region"]) == nrow(countries)
)
write_csv(regions, file.path(input_dir, "region_inputs.csv"))

# The workforce of a group is the sum over its countries.
region_population <- members |>
  select(code, iso3c) |>
  inner_join(population, by = "iso3c", relationship = "many-to-many") |>
  group_by(iso3c = code, year) |>
  summarise(across(all_of(work_ages), sum), .groups = "drop")
stopifnot(setequal(region_population$iso3c, regions$iso3c))
write_csv(region_population,
          file.path(input_dir, "region_working_age_population.csv"))

# Schooling inputs --------------------------------------------------------------
# 2025 school-age and pre-primary EYS (HCI+), and the annual EYS panel for the
# schooling paces. Pre-primary EYS is missing in about 40 percent of
# country-years; it changes slowly, so gaps are filled by linear
# interpolation within each country, holding the first and last observed
# values at the ends. Values of total EYS equal to the year before are
# carried forward, not new estimates, and are dropped.
eys_2025 <- read_raw("hci_plus_index.csv") |>
  transmute(iso3c, eys_sa_2025 = eys_mf_2025, eys_pp_2025 = eys_pp_mf_2025) |>
  filter(iso3c %in% countries$iso3c)
stopifnot(nrow(eys_2025) == nrow(countries), !anyNA(eys_2025))
write_csv(eys_2025, file.path(input_dir, "eys_2025.csv"))

#' Linear interpolation within a series, constant beyond the observed range.
#'
#' @param years Years of the series.
#' @param values Values with gaps (NA).
#' @return Values with gaps filled (all NA if none observed).
fill_gaps <- function(years, values) {
  ok <- !is.na(values)
  if (sum(ok) == 0) return(rep(NA_real_, length(values)))
  if (sum(ok) == 1) return(rep(values[ok], length(values)))
  approx(years[ok], values[ok], xout = years, rule = 2)$y
}

eys_panel <- read_raw("eys_panel.csv") |>
  arrange(iso3c, year) |>
  group_by(iso3c) |>
  mutate(eys_pp_filled = fill_gaps(year, eys_pp_mf),
         eys_total = eys_sa_mf + eys_pp_filled) |>
  filter(!is.na(eys_total),
         is.na(lag(eys_total)) | eys_total != lag(eys_total)) |>
  ungroup() |>
  select(iso3c, year, eys_total, eys_sa_mf, eys_pp_mf, eys_sa_type)
write_csv(eys_panel, file.path(input_dir, "eys_panel.csv"))

message("Country inputs: ", nrow(countries), " countries (",
        sum(countries$ltgm_imputed), " with imputed LTGM parameters); ",
        nrow(regions), " regions and groups; ",
        "HLO panel: ", nrow(hlo_panel), " rounds")
