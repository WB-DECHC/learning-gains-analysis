# hlo_ranking.R
# Ranking of countries by their latest harmonized test score: the HCI+ HLO
# for 2025 (both sexes), with the assessments it comes from and the change
# since 2015. Not part of 00_master.R.
#
# Inputs: data/raw/hci_plus_index.csv, hlo_test_panel.csv
# Output: output/tables/hlo_ranking_2025.xlsx

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(openxlsx)

raw_dir <- here("data", "raw")
out_file <- here("output", "tables", "hlo_ranking_2025.xlsx")

hci <- read_csv(file.path(raw_dir, "hci_plus_index.csv"),
                show_col_types = FALSE)
panel <- read_csv(file.path(raw_dir, "hlo_test_panel.csv"),
                  show_col_types = FALSE)

scores <- hci |>
  filter(!is.na(hlo_mf_2025)) |>
  transmute(iso3c, country = wbcountryname, region = wbregion,
            income_group = wbincomegroup, hlo_2025 = hlo_mf_2025,
            hlo_2015 = hlo_mf_2015)

# Assessments behind each 2025 score: the panel round with the same HLO
# (the latest, if several match) or, for countries with several recent
# tests, the latest rounds of two or more tests whose average gives it (e.g.
# PISA 2022 and TIMSS 2023).
find_sources <- function(iso, target) {
  rounds <- filter(panel, iso3c == iso)
  single <- rounds |>
    filter(abs(hlo_mf - target) < 0.01) |>
    slice_max(year, n = 1, with_ties = FALSE)
  if (nrow(single) == 1) {
    return(tibble(iso3c = iso, based_on = paste(single$test, single$year),
                  latest_year = single$year))
  }
  latest <- rounds |>
    group_by(test) |>
    slice_max(year, n = 1, with_ties = FALSE) |>
    ungroup()
  for (k in seq_len(nrow(latest))[-1]) {
    for (idx in combn(nrow(latest), k, simplify = FALSE)) {
      used <- latest[idx, ]
      if (abs(mean(used$hlo_mf) - target) < 0.01) {
        return(tibble(iso3c = iso,
                      based_on = paste0(paste(used$test, used$year,
                                              collapse = " and "),
                                        " (average)"),
                      latest_year = max(used$year)))
      }
    }
  }
  tibble(iso3c = iso, based_on = "Not found in the HLO test panel",
         latest_year = NA_real_)
}
sources <- bind_rows(Map(find_sources, scores$iso3c, scores$hlo_2025))

ranking <- scores |>
  left_join(sources, by = "iso3c") |>
  mutate(rank = min_rank(desc(hlo_2025)),
         change = hlo_2025 - hlo_2015) |>
  arrange(rank, country) |>
  transmute(Rank = rank, Country = country, ISO3 = iso3c, Region = region,
            `Income group` = income_group,
            `HLO 2025` = round(hlo_2025, 1),
            `Based on` = based_on, `Latest test year` = latest_year,
            `HLO 2015` = round(hlo_2015, 1),
            `Change since 2015` = round(change, 1))
stopifnot(!anyDuplicated(ranking$ISO3))

notes <- tibble(Notes = c(
  "Ranking of countries by their latest harmonized test score (HLO).",
  paste0("Source: Human Capital Index Plus (HCI+), HLO for 2025, boys and ",
         "girls (hlo_mf_2025). ", nrow(ranking), " countries."),
  paste0("The 2025 HLO is based on each country's latest available ",
         "assessments, so their year differs across countries. For countries ",
         "with several recent international tests it is the average of the ",
         "latest rounds (most often PISA 2022 and TIMSS 2023). The columns ",
         "Based on and Latest test year show the rounds, matched from the HLO ",
         "test panel. Not found there: ",
         paste(ranking$Country[is.na(ranking$`Latest test year`)],
               collapse = ", "), "."),
  paste0("Rank 1 is the highest score. Countries with equal scores share ",
         "a rank."),
  paste0("Change since 2015: HLO 2025 minus HLO 2015, where both exist."),
  paste0("HLO scores are on a scale like PISA and TIMSS: about 300 is ",
         "minimal attainment and 625 advanced.")
))

wb <- createWorkbook()
addWorksheet(wb, "Ranking")
writeData(wb, "Ranking", ranking,
          headerStyle = createStyle(textDecoration = "bold",
                                    border = "bottom"))
freezePane(wb, "Ranking", firstRow = TRUE)
addFilter(wb, "Ranking", rows = 1, cols = seq_along(ranking))
setColWidths(wb, "Ranking", cols = seq_along(ranking),
             widths = c(6, 30, 6, 40, 20, 10, 42, 15, 10, 17))
addStyle(wb, "Ranking", createStyle(numFmt = "0.0"),
         rows = 2:(nrow(ranking) + 1),
         cols = which(names(ranking) %in%
                        c("HLO 2025", "HLO 2015", "Change since 2015")),
         gridExpand = TRUE)
addWorksheet(wb, "Notes")
writeData(wb, "Notes", notes, headerStyle = createStyle(textDecoration = "bold"))
setColWidths(wb, "Notes", cols = 1, widths = 120)
addStyle(wb, "Notes", createStyle(wrapText = TRUE), rows = 2:(nrow(notes) + 1),
         cols = 1)
saveWorkbook(wb, out_file, overwrite = TRUE)

message("Saved ", out_file, ": ", nrow(ranking), " countries, ",
        sum(is.na(ranking$`Latest test year`)),
        " without a matched assessment.")
