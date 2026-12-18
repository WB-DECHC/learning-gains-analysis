# pull_eys_panel.R
# Extracts the annual expected years of school (EYS) panel used for the
# schooling paces from the HCI+ source file (World Bank Education Analytics
# team, December 2025), kept in the HCI-Plus repository. Run once; the
# output is committed so that the package runs on its own. Not part of
# 00_master.R.
#
# Input: HCI-Plus/01_raw_data/hci_education/
#   eys_data_for_HCI_Team_Dec_11_2025_v2.dta (sibling repository)
# Output: data/raw/eys_panel.csv

library(here)
library(dplyr)
library(haven)
library(readr)

hci_plus_repo <- Sys.getenv("HCI_PLUS_REPO",
                            here("..", "HCI-Plus"))
source_file <- file.path(hci_plus_repo, "01_raw_data", "hci_education",
                         "eys_data_for_HCI_Team_Dec_11_2025_v2.dta")

# School-age EYS (ages 6-17, at most 12 years) and pre-primary EYS, both
# sexes, with the method of each estimate (with or without the adjustment
# for repetition).
eys_panel <- read_dta(source_file) |>
  transmute(iso3c = countrycode, year = as.integer(year),
            eys_sa_mf = eys_sa_mf_fill,
            eys_sa_type = as.character(as_factor(eys_sa_mf_type)),
            eys_pp_mf = eys_pp_mf_fill) |>
  filter(!is.na(eys_sa_mf)) |>
  arrange(iso3c, year)

stopifnot(!anyDuplicated(select(eys_panel, iso3c, year)),
          all(eys_panel$eys_sa_mf >= 0 & eys_panel$eys_sa_mf <= 12))
write_csv(eys_panel, here("data", "raw", "eys_panel.csv"))
