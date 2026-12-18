# 08_afw_outputs.R
# Tables, figures and a shareable workbook for Western and Central Africa
# (AFW): learning and schooling scenarios (07_schooling_scenarios.R).
#
# Inputs: output/tables/schooling_scenarios.csv, schooling_paths.csv,
#   schooling_long_run.csv, schooling_spells.csv, schooling_curve.csv,
#   learning_paths.csv; data/inputs/country_inputs.csv, eys_2025.csv
# Outputs: output/tables/afw_summary.csv, afw_paths.csv, afw_gains.csv;
#   output/afw_learning_schooling_data.xlsx (copy for sharing);
#   output/figures/fig5_afw_starting_point.png,
#   fig6_afw_schooling_curve.png, fig7_afw_gdp_gains.png

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(ggplot2)
library(ggrepel)
library(scales)
library(writexl)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "plot_functions.R"))

input_dir <- here("data", "inputs")
table_dir <- here("output", "tables")
figure_dir <- here("output", "figures")

# World Bank Western and Central Africa region (AFW), 22 economies
# (https://www.worldbank.org/ext/en/region/afr/western-and-central-africa,
# accessed December 2026). Cabo Verde, Equatorial Guinea, Liberia and
# Mauritania have no HCI+ HLO for 2025 and drop out.
afw_iso3c <- c("BEN", "BFA", "CPV", "CMR", "CAF", "TCD", "COG", "CIV",
               "GNQ", "GAB", "GMB", "GHA", "GIN", "GNB", "LBR", "MLI",
               "MRT", "NER", "NGA", "SEN", "SLE", "TGO")
stopifnot(length(afw_iso3c) == 22)
summary_years <- c(2040, 2050, 2060)
pace_short <- c(q50 = "Typical", q75 = "Rapid", q95 = "Among the fastest")
scenario_labels <- c(learning = "Learning only", schooling = "Schooling only",
                     interaction = "Interaction (both together)")

countries <- read_csv(file.path(input_dir, "country_inputs.csv"),
                      show_col_types = FALSE) |>
  left_join(read_csv(file.path(input_dir, "eys_2025.csv"),
                     show_col_types = FALSE), by = "iso3c") |>
  mutate(afw = iso3c %in% afw_iso3c)
afw <- filter(countries, afw)
read_table <- function(file) {
  read_csv(file.path(table_dir, file), show_col_types = FALSE)
}
scenarios <- read_table("schooling_scenarios.csv") |>
  filter(iso3c %in% afw$iso3c)
long_run <- read_table("schooling_long_run.csv") |>
  filter(iso3c %in% afw$iso3c)

# Paths: HLO and school-age EYS by year ---------------------------------------
paths <- read_table("learning_paths.csv") |>
  filter(iso3c %in% afw$iso3c, year <= 2100) |>
  left_join(read_table("schooling_paths.csv"),
            by = c("iso3c", "pace", "year")) |>
  left_join(select(afw, iso3c, country, eys_pp_2025), by = "iso3c") |>
  transmute(iso3c, country, pace, pace_label = pace_short[pace], year,
            hlo, eys_school_age = eys_sa,
            eys_total = eys_sa + eys_pp_2025)
stopifnot(!anyNA(paths))
write_csv(paths, file.path(table_dir, "afw_paths.csv"))

# Gains by year: the three scenarios and the interaction -----------------------
gains <- scenarios |>
  select(iso3c, pace, scenario, year, entrant_wage_gain, workforce_gain,
         gdp_capital) |>
  pivot_wider(names_from = scenario,
              values_from = c(entrant_wage_gain, workforce_gain,
                              gdp_capital)) |>
  mutate(gdp_capital_interaction = gdp_capital_both - gdp_capital_learning -
           gdp_capital_schooling) |>
  left_join(select(afw, iso3c, country), by = "iso3c") |>
  relocate(country, .after = iso3c) |>
  mutate(pace_label = pace_short[pace], .after = pace)
write_csv(gains, file.path(table_dir, "afw_gains.csv"))

# Summary: one row per country and pace ----------------------------------------
summary_table <- afw |>
  select(iso3c, country, hlo_2025, eys_sa_2025, eys_pp_2025, eys_total) |>
  expand_grid(pace = pace_names) |>
  left_join(paths |>
              filter(year == 2050) |>
              select(iso3c, pace, hlo_2050 = hlo,
                     eys_sa_2050 = eys_school_age),
            by = c("iso3c", "pace")) |>
  left_join(gains |>
              filter(year %in% summary_years) |>
              select(iso3c, pace, year, gdp_capital_learning,
                     gdp_capital_schooling, gdp_capital_interaction,
                     gdp_capital_both) |>
              pivot_wider(names_from = year,
                          values_from = starts_with("gdp_capital")),
            by = c("iso3c", "pace")) |>
  left_join(long_run |>
              select(iso3c, long_run_learning = learning,
                     long_run_schooling = schooling, long_run_both = both),
            by = "iso3c") |>
  mutate(pace_label = pace_short[pace], .after = pace) |>
  arrange(country, pace)
write_csv(summary_table, file.path(table_dir, "afw_summary.csv"))

# Workbook for sharing ----------------------------------------------------------
read_me <- tribble(
  ~sheet, ~column, ~description,
  "All", "pace", "q50, q75, q95: test scores and school-age EYS both rise at the 50th (typical), 75th (rapid) or 95th (among the fastest) percentile of historical progress at the same level",
  "All", "hlo", "Harmonized learning outcome (test score, 15-year-olds); HCI+ 2025 starting point; stops rising at 550",
  "All", "eys_school_age / eys_sa", "Expected years of school, ages 6-17 (at most 12); HCI+ 2025 starting point; stops rising at 11.5",
  "All", "eys_pp", "Expected years of pre-primary school, held at its 2025 value",
  "All", "eys_total", "School-age plus pre-primary EYS, as in the HCI+",
  "Gains", "entrant_wage_gain_*", "Earnings gain of the cohort starting work that year, over no improvement",
  "Gains", "workforce_gain_*", "Average earnings gain of all workers aged 20-64",
  "Gains", "gdp_capital_*", "GDP per capita gain over no improvement, with gradual capital accumulation (LTGM)",
  "Gains, Summary", "*_learning", "Test scores rise; years of school held at 2025",
  "Gains, Summary", "*_schooling", "Years of school rise; test scores held at 2025",
  "Gains, Summary", "*_both", "Both rise",
  "Gains, Summary", "*_interaction", "Both minus learning only minus schooling only: more years are worth more when learning is higher",
  "Summary", "long_run_*", "GDP per capita gain once scores reach 550, school-age EYS reaches 11.5, every worker has been educated at those levels and capital has adjusted",
  "Schooling spells", "gain, level", "Historical trends in school-age EYS: OLS slope over 8 years (years a year) and fitted level at the start; used to estimate the paces",
  "Source", "", "People Chief Economist Office, World Bank. HCI+ (2026), HLO, Education Analytics EYS panel, UN WPP 2024, LTGM v5.74. Preliminary; for internal discussion."
)
afw_spells <- read_table("schooling_spells.csv") |>
  mutate(afw = iso3c %in% afw_iso3c)
write_xlsx(
  list("Read me" = read_me, "Summary" = summary_table, "Paths" = paths,
       "Gains" = gains, "Schooling spells" = afw_spells,
       "Schooling curve" = read_table("schooling_curve.csv")),
  here("output", "afw_learning_schooling_data.xlsx"))

# Figure 5: where AFW starts --------------------------------------------------
fig5 <- ggplot(countries, aes(eys_total, hlo_2025)) +
  geom_point(data = filter(countries, !afw), colour = "grey75", size = 2.4,
             alpha = 0.7) +
  geom_point(data = afw, colour = copper, size = 3.2) +
  geom_text_repel(data = afw, aes(label = country), size = 4.6,
                  colour = "grey15", min.segment.length = 0, seed = 1,
                  max.overlaps = Inf, box.padding = 0.4) +
  labs(x = "Expected years of school, 2025 (pre-primary included)",
       y = "Harmonized test score, 2025") +
  theme_note()
ggsave(file.path(figure_dir, "fig5_afw_starting_point.png"), fig5,
       width = 11, height = 7.5, dpi = 300, bg = "white")

# Figure 6: schooling curve with AFW spells -------------------------------------
fig6 <- plot_schooling_curve(read_table("schooling_spells.csv"),
                             read_table("schooling_curve.csv"),
                             highlight = afw_iso3c)
ggsave(file.path(figure_dir, "fig6_afw_schooling_curve.png"), fig6,
       width = 11, height = 6.6, dpi = 300, bg = "white")

# Figure 7: GDP gains in 2060, rapid pace, by source ----------------------------
fig7_data <- gains |>
  filter(pace == figure_pace, year == 2060) |>
  select(country, learning = gdp_capital_learning,
         schooling = gdp_capital_schooling,
         interaction = gdp_capital_interaction, both = gdp_capital_both) |>
  mutate(country = reorder(country, both)) |>
  pivot_longer(c(learning, schooling, interaction), names_to = "source",
               values_to = "gain") |>
  mutate(source = factor(scenario_labels[source],
                         levels = rev(scenario_labels)))
fig7 <- ggplot(fig7_data, aes(gain, country, fill = source)) +
  geom_col(width = 0.7) +
  geom_text(data = distinct(fig7_data, country, both),
            aes(both, country, label = percent(both, accuracy = 0.1)),
            inherit.aes = FALSE, hjust = -0.15, size = 4.4) +
  scale_fill_manual(values = setNames(c("#E3A97E", copper, navy),
                                      rev(scenario_labels)),
                    breaks = unname(scenario_labels), name = NULL) +
  scale_x_continuous(labels = percent_format(accuracy = 1),
                     expand = expansion(mult = c(0, 0.12))) +
  labs(x = "GDP per capita gain in 2060 over no improvement (rapid pace)",
       y = NULL) +
  theme_note() +
  theme(panel.grid.major.y = element_blank())
ggsave(file.path(figure_dir, "fig7_afw_gdp_gains.png"), fig7, width = 11,
       height = 7.5, dpi = 300, bg = "white")

message("AFW: ", nrow(afw), " countries with HCI+ data")
