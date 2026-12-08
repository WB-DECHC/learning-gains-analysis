# 01_prepare_inputs.R
# Builds the model inputs from the source files in data/raw/: one row per
# country with HCI+ data, the HLO test panel for the growth curve and the
# working-age population.
#
# Inputs (data/raw/; provenance in README.md):
#   hci_plus_index.csv            HCI+ 2026 (HLO and expected years of school)
#   hlo_test_panel.csv            HLO by country, assessment and round
#   wpp_population_single_age.csv UN WPP 2024, single ages, 2024-2100
#   ltgm_country_parameters.csv   LTGM v5.74 capital parameters
#   oecd_members.csv              OECD members (38)
# Outputs (data/inputs/):
#   country_inputs.csv, hlo_test_panel.csv, working_age_population.csv

library(here)
library(dplyr)
library(readr)
library(tidyr)

source(here("code", "functions", "cohort_model.R"))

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
countries <- read_raw("hci_plus_index.csv") |>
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

message("Country inputs: ", nrow(countries), " countries (",
        sum(countries$ltgm_imputed), " with imputed LTGM parameters); ",
        "HLO panel: ", nrow(hlo_panel), " rounds")
