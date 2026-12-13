# fig3_to_2200.R
# Figure 3 (wages of new workers and GDP per capita) for one country and
# pace, extended from 2100 to 2200 to show GDP approaching the long-run gain.
# Bangladesh at the typical pace (50th percentile) by default. Not part of
# 00_master.R; run after it.
#
# After 2100, the end of the UN population projections, the model holds the
# age structure fixed: the workforce gain is the average gain over a working
# life (simulate_country() in functions/cohort_model.R).
#
# Inputs: output/tables/learning_paths.csv, learning_path_milestones.csv,
#   long_run_gains.csv, wage_gdp_gains.csv (check only);
#   data/inputs/country_inputs.csv, working_age_population.csv
# Output: output/figures/fig3_wage_gdp_gains_<iso3c>_<pace>_2200.png

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(ggplot2)
library(scales)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "cohort_model.R"))
source(here("code", "functions", "plot_functions.R"))

input_dir <- here("data", "inputs")
table_dir <- here("output", "tables")
figure_dir <- here("output", "figures")

focus_iso <- "BGD"
focus_pace <- "q50"
end_year <- extended_end
# Positions of the arrows; set for Bangladesh, adjust for other countries.
turnover_year <- 2080
capital_year <- 2150

# Inputs ----------------------------------------------------------------------
read_table <- function(dir, file) {
  read_csv(file.path(dir, file), show_col_types = FALSE)
}

country <- read_table(input_dir, "country_inputs.csv") |>
  filter(iso3c == focus_iso)
stopifnot(nrow(country) == 1)

cohort_gains <- read_table(table_dir, "learning_paths.csv") |>
  filter(iso3c == focus_iso, pace == focus_pace) |>
  mutate(hlo_gain = hlo - hlo[year == min(year)]) |>
  filter(year >= reform_start) |>
  select(cohort_year = year, hlo_gain)

population <- read_table(input_dir, "working_age_population.csv") |>
  filter(iso3c == focus_iso) |>
  pivot_longer(starts_with("age_"), names_to = "age", names_prefix = "age_",
               values_to = "population") |>
  mutate(age = as.integer(age)) |>
  select(-iso3c)

long_run_gain <- read_table(table_dir, "long_run_gains.csv") |>
  filter(iso3c == focus_iso, pace == focus_pace) |>
  pull(long_run_gain)
milestones <- read_table(table_dir, "learning_path_milestones.csv") |>
  filter(iso3c == focus_iso, pace == focus_pace)
# At the typical pace, scores are still rising in 2200: the "long-run" gain
# is then the gain at the 2200 score, not a final level.
reaches_ceiling <- milestones$hlo_plateau >= hlo_ceiling - 1e-6

# Simulation to 2200 ----------------------------------------------------------
sim <- simulate_country(cohort_gains, country$eys_total, population,
                        country$labor_share, country$depreciation,
                        country$capital_output, country$investment_rate) |>
  filter(year <= end_year)

# Same results as 04_wage_gdp_gains.R up to 2100.
main <- read_table(table_dir, "wage_gdp_gains.csv") |>
  filter(iso3c == focus_iso, pace == focus_pace)
check <- inner_join(main, sim, by = "year", suffix = c("_main", "_sim"))
stopifnot(nrow(check) == nrow(main),
          isTRUE(all.equal(check$gdp_capital_main, check$gdp_capital_sim)),
          isTRUE(all.equal(check$entrant_wage_gain_main,
                           check$entrant_wage_gain_sim)))

# Figure ----------------------------------------------------------------------
series_names <- c(
  "Wages of workers starting work",
  "GDP per capita, capital adjusts after 3 years (benchmark)",
  "GDP per capita, capital accumulates (LTGM)",
  "GDP per capita, no capital response"
)
plot_df <- sim |>
  select(year, entrant_wage_gain, gdp_quick_capital, gdp_capital,
         gdp_no_capital) |>
  pivot_longer(-year, names_to = "series", values_to = "gain") |>
  mutate(series = factor(
    recode(series,
           entrant_wage_gain = series_names[1],
           gdp_quick_capital = series_names[2],
           gdp_capital = series_names[3],
           gdp_no_capital = series_names[4]),
    levels = series_names))

value_at <- function(series_label, yr) {
  plot_df$gain[plot_df$series == series_label & plot_df$year == yr]
}
top <- max(c(plot_df$gain, long_run_gain))
note_size <- 16 / 3.4
arrow_gap <- 0.01 * top
turnover_top <- value_at(series_names[1], turnover_year)
turnover_bottom <- value_at(series_names[2], turnover_year)
capital_top <- value_at(series_names[3], capital_year)
capital_bottom <- value_at(series_names[4], capital_year)
pace_name <- c(q50 = "typical", q75 = "rapid",
               q95 = "among the fastest")[focus_pace]

fig <- ggplot(plot_df, aes(year, gain, colour = series,
                           linetype = series)) +
  # Context: end of the population projections, and where test scores are.
  geom_vline(xintercept = 2100, colour = "grey80") +
  annotate("text", x = 2101, y = 0.02 * top,
           label = "UN population projections end;\nage structure fixed after",
           hjust = 0, vjust = 0, colour = "grey45", size = 16 / 4,
           lineheight = 0.9) +
  annotate("text",
           x = if (reaches_ceiling) milestones$year_plateau +
             work_age_min - age_at_test else end_year,
           y = long_run_gain + 0.06 * top,
           label = if (reaches_ceiling) {
             paste0("Test scores reach ", hlo_ceiling, " in ",
                    milestones$year_plateau)
           } else {
             paste0("Test scores still rising in ", end_year, ": ",
                    round(milestones$hlo_plateau), " (ceiling ",
                    hlo_ceiling, ")")
           },
           hjust = if (reaches_ceiling) 0 else 1, vjust = 0, colour = copper,
           size = 16 / 4) +
  annotate("text", x = reform_start, y = 0.92 * top,
           label = paste0("Education reform:\nnew cohorts\nlearn more ",
                          "and\nstart work\n5 years later"),
           hjust = 0, vjust = 1, colour = copper, size = note_size,
           lineheight = 0.9) +
  annotate("segment", x = turnover_year, xend = turnover_year,
           y = turnover_bottom + arrow_gap, yend = turnover_top - arrow_gap,
           colour = "grey35", linewidth = 0.6,
           arrow = arrow(ends = "both", length = unit(0.1, "inches"))) +
  # Short label: the axis is twice as long as in Figure 3, so the full one
  # would run into the education reform note.
  annotate("text", x = turnover_year - 1, y = turnover_top + 0.03 * top,
           label = "Workforce\nturnover",
           hjust = 1, vjust = 0, colour = "grey25", size = note_size,
           lineheight = 0.9) +
  annotate("segment", x = capital_year, xend = capital_year,
           y = capital_bottom + arrow_gap, yend = capital_top - arrow_gap,
           colour = "grey35", linewidth = 0.6,
           arrow = arrow(ends = "both", length = unit(0.1, "inches"))) +
  annotate("text", x = capital_year, y = capital_bottom - 0.03 * top,
           label = "Capital\nresponse", hjust = 0.5, vjust = 1,
           colour = "grey25", size = note_size, lineheight = 0.9) +
  geom_hline(yintercept = long_run_gain, colour = "grey70",
             linetype = "dotted") +
  annotate("text", x = 2027, y = long_run_gain,
           label = paste0(if (reaches_ceiling) "Long run: " else
                            paste0("Gain at the ", end_year, " score: "),
                          round(100 * long_run_gain), "%"),
           hjust = 0, vjust = -0.5, colour = "grey40", size = 16 / 3.6) +
  geom_line(linewidth = 1.2) +
  scale_colour_manual(values = setNames(c(copper, "#7F9BB8", navy, navy),
                                        series_names),
                      name = NULL) +
  scale_linetype_manual(values = setNames(c("solid", "dotdash", "solid",
                                            "dashed"),
                                          series_names),
                        name = NULL) +
  scale_y_continuous(breaks = function(limits) pretty(limits),
                     labels = percent_format(accuracy = 1),
                     limits = c(0, NA),
                     expand = expansion(mult = c(0.02, 0.08))) +
  scale_x_continuous(breaks = seq(2025, end_year, by = 25),
                     sec.axis = sec_axis(~ . - (reform_start - 1),
                                         name = "Years since the reform",
                                         breaks = seq(25, 175, by = 25))) +
  labs(title = paste0("Wages and GDP per capita at the ", pace_name,
                      " pace, ", country$country, ", to ", end_year),
       x = NULL, y = "Increase over no reform") +
  guides(colour = guide_legend(ncol = 1),
         linetype = guide_legend(ncol = 1)) +
  theme_note() +
  theme(legend.justification = "left",
        plot.title = element_text(size = 18, face = "bold"))

out_file <- file.path(figure_dir, paste0("fig3_wage_gdp_gains_", focus_iso,
                                         "_", focus_pace, "_", end_year,
                                         ".png"))
ggsave(out_file, fig, width = 11, height = 6.6, dpi = 300, bg = "white")

sim |>
  filter(year %in% c(2050, 2100, 2125, 2150, 2175, 2200)) |>
  select(year, entrant_wage_gain, workforce_gain, gdp_capital) |>
  mutate(across(-year, \(x) round(100 * x, 1))) |>
  print()
message("Long-run gain: ", round(100 * long_run_gain, 1), "%. Saved ",
        out_file)
