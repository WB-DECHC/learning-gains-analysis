# 03_learning_paths.R
# Learning paths when a country improves every year at a given quantile of
# the change in HLO for its level (02_growth_curve.R), starting from its
# 2025 HLO in the HCI+. Path rule: L[t + 1] = L[t] + g(L[t]); growth stops at
# the upper bound of the curve's support (see learning_path()). Regions and
# other groups follow the same rule, from their average 2025 HLO.
#
# Inputs: output/tables/growth_curve.csv; data/inputs/country_inputs.csv,
#   region_inputs.csv
# Outputs: output/tables/learning_paths.csv, learning_path_milestones.csv;
#   output/figures/fig2_learning_path_<iso3c>.png

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(purrr)
library(ggplot2)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "cohort_model.R"))
source(here("code", "functions", "region_inputs.R"))
source(here("code", "functions", "plot_functions.R"))

input_dir <- here("data", "inputs")
table_dir <- here("output", "tables")
figure_dir <- here("output", "figures")

base_year <- 2025
path_years <- base_year:extended_end
milestone_levels <- c(400, 450, 500)
report_years <- c(2030, 2040, 2050, 2060, 2075, 2100)

# Paths stop at the ceiling (settings.R): the curve is cut there, and
# learning_path() holds growth at zero from its last level.
growth_curve <- read_csv(file.path(table_dir, "growth_curve.csv"),
                         show_col_types = FALSE) |>
  filter(level <= hlo_ceiling)
stopifnot(max(growth_curve$level) == hlo_ceiling)
countries <- read_economies(input_dir)
oecd_average <- mean(countries$hlo_2025[countries$oecd])

# Paths ---------------------------------------------------------------------
paths <- expand_grid(select(countries, iso3c, hlo_2025),
                     pace = pace_names) |>
  mutate(path = map2(hlo_2025, pace, function(l0, p) {
    tibble(year = path_years,
           hlo = learning_path(l0, growth_curve$level, growth_curve[[p]],
                               path_years))
  })) |>
  select(-hlo_2025) |>
  unnest(path)

stopifnot(all(paths |>
                group_by(iso3c, pace) |>
                summarise(ok = all(diff(hlo) >= 0), .groups = "drop") |>
                pull(ok)))
write_csv(paths, file.path(table_dir, "learning_paths.csv"))

# Milestones ------------------------------------------------------------------

#' First year a path reaches a level (NA if never, base year if already).
#'
#' @param years Years of the path.
#' @param levels HLO by year.
#' @param target Level to reach.
#' @return Year.
year_reaching <- function(years, levels, target) {
  hit <- years[levels >= target]
  if (length(hit) == 0) NA_integer_ else as.integer(min(hit))
}

milestones <- paths |>
  group_by(iso3c, pace) |>
  summarise(
    year_400 = year_reaching(year, hlo, 400),
    year_450 = year_reaching(year, hlo, 450),
    year_500 = year_reaching(year, hlo, 500),
    year_oecd_average = year_reaching(year, hlo, oecd_average),
    hlo_plateau = max(hlo),
    year_plateau = year_reaching(year, hlo, max(hlo) - 0.5),
    .groups = "drop"
  ) |>
  left_join(paths |>
              filter(year %in% report_years) |>
              pivot_wider(names_from = year, values_from = hlo,
                          names_prefix = "hlo_"),
            by = c("iso3c", "pace")) |>
  mutate(oecd_average = oecd_average)
write_csv(milestones, file.path(table_dir, "learning_path_milestones.csv"))

print(filter(milestones, iso3c == focus_country) |>
        select(pace, hlo_2050, year_oecd_average, hlo_plateau))

# Figure 2: focus country ------------------------------------------------------
fig2 <- plot_learning_path(filter(paths, iso3c == focus_country),
                           oecd_average)
ggsave(file.path(figure_dir, paste0("fig2_learning_path_", focus_country,
                                    ".png")),
       fig2, width = 11, height = 6.6, dpi = 300, bg = "white")
