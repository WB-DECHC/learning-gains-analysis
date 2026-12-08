# compare_curve_forms.R
# Sensitivity: quadratic in the starting level (main, 02_growth_curve.R)
# against a B-spline (4 degrees of freedom, the earlier specification) for
# the pace quantile regressions. The quadratic is smoother and avoids the
# spikes of the spline at the ends of the support, where data are thin. Not
# part of 00_master.R; run after it to compare.
#
# Inputs: output/tables/growth_spells.csv, growth_curve.csv,
#   growth_curve_support.csv; data/inputs/country_inputs.csv
# Outputs: output/figures/compare_curve_forms.png,
#   output/tables/compare_curve_forms.csv

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(purrr)
library(ggplot2)
library(quantreg)
library(splines)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "cohort_model.R"))

table_dir <- here("output", "tables")
figure_dir <- here("output", "figures")

spells <- read_csv(file.path(table_dir, "growth_spells.csv"),
                   show_col_types = FALSE)
quadratic_curve <- read_csv(file.path(table_dir, "growth_curve.csv"),
                            show_col_types = FALSE) |>
  select(level, all_of(pace_names))
countries <- read_csv(here("data", "inputs", "country_inputs.csv"),
                      show_col_types = FALSE)

# B-spline quantile regressions on the same support grid.
grid <- select(quadratic_curve, level)
spline_curve <- grid |>
  bind_cols(map(set_names(pace_quantiles, pace_names), function(tau) {
    fit <- rq(gain ~ bs(level, df = 4), tau = tau, data = spells)
    predict(fit, newdata = grid)
  }) |> as_tibble())

curves <- bind_rows(
  `Quadratic (main)` = quadratic_curve,
  `B-spline` = spline_curve,
  .id = "form"
)

# India's path under each form (ceiling as in settings.R).
path_years <- 2025:2100
india_hlo <- countries$hlo_2025[countries$iso3c == "IND"]
paths <- curves |>
  filter(level <= hlo_ceiling) |>
  pivot_longer(all_of(pace_names), names_to = "pace", values_to = "gain") |>
  group_by(form, pace) |>
  summarise(hlo = list(learning_path(india_hlo, level, gain, path_years)),
            .groups = "drop") |>
  mutate(gain_at_399 = map2_dbl(form, pace, \(f, p) curves[[p]][
           curves$form == f & curves$level == round(india_hlo)]),
         hlo_2050 = map_dbl(hlo, \(x) x[path_years == 2050]),
         hlo_2075 = map_dbl(hlo, \(x) x[path_years == 2075]),
         year_550 = map_int(hlo, \(x) {
           hit <- path_years[x >= hlo_ceiling]
           if (length(hit) == 0) NA_integer_ else as.integer(min(hit))
         })) |>
  select(-hlo)
write_csv(paths, file.path(table_dir, "compare_curve_forms.csv"))
print(paths, n = Inf)

# Figure: both forms, one panel per form.
curve_long <- curves |>
  pivot_longer(all_of(pace_names), names_to = "pace", values_to = "gain") |>
  mutate(pace = factor(pace_labels[pace], levels = rev(pace_labels)))

fig <- ggplot(spells, aes(level, gain)) +
  geom_hline(yintercept = 0, colour = "grey60") +
  geom_point(colour = "grey70", alpha = 0.6, size = 1.8) +
  geom_line(data = curve_long, aes(colour = pace), linewidth = 1.3) +
  facet_wrap(~form) +
  scale_colour_manual(values = setNames(c("#002244", "#3E6590", "#8FA9C4"),
                                        rev(pace_labels)),
                      name = NULL) +
  labs(x = "Test score at the start of the period",
       y = "Change in test score (points a year)") +
  theme_minimal(base_size = 16) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        strip.text = element_text(face = "bold", size = 16))

ggsave(file.path(figure_dir, "compare_curve_forms.png"), fig, width = 12,
       height = 6, dpi = 200, bg = "white")
