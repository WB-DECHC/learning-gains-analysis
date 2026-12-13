# fig_paces_examples.R
# The growth curve (Figure 1) with example spells for each pace and a
# vertical line at one country's 2025 test score, with the pace each curve
# gives there. Bangladesh by default. Two sets of examples: one spell per
# pace spread along the curves, and up to three per pace close to the
# country's score. Not part of 00_master.R; run after it.
#
# Inputs: output/tables/growth_spells.csv, growth_curve.csv,
#   learning_paths.csv; data/inputs/country_inputs.csv
# Output: output/figures/fig1_paces_examples_<iso3c>.png (spread),
#   fig1_paces_examples_near_<iso3c>.png (close to the country's score)

library(here)
library(dplyr)
library(readr)
library(tidyr)
library(ggplot2)
library(ggrepel)

source(here("code", "functions", "settings.R"))
source(here("code", "functions", "plot_functions.R"))

table_dir <- here("output", "tables")
figure_dir <- here("output", "figures")

focus_iso <- "BGD"

# Spread: one spell per pace, each within 0.35 points a year of its curve
# and labelled; nudges move the labels into empty areas of the chart.
spread_distance <- 0.35
spread <- tribble(
  ~pace, ~iso3c, ~test,   ~start_year, ~nudge_x, ~nudge_y,
  "q50", "IDN",  "PISA",  2009,        -60,      -7,
  "q75", "BRA",  "PISA",  2003,        5,        9,
  "q95", "TUR",  "PISA",  2006,        45,       6
)

# Near: up to three spells per curve close to Bangladesh's score (347),
# within 0.4 points a year of the curve. Morocco is 0.37 below the 50th
# percentile curve; the others within 0.35. Only two spells are near
# Bangladesh's score at the 95th percentile, both Qatar; the next starts at
# 411.
near_distance <- 0.4
near <- tribble(
  ~pace, ~iso3c, ~test,    ~start_year,
  "q50", "MAR",  "TIMSS",  2007,
  "q50", "ZAF",  "TIMSS",  2011,
  "q50", "SWZ",  "SACMEQ", 2000,
  "q75", "BWA",  "TIMSS",  2007,
  "q75", "PER",  "PISA",   2000,
  "q75", "OMN",  "TIMSS",  2007,
  "q95", "QAT",  "PISA",   2006,
  "q95", "QAT",  "PIRLS",  2006
)
# One text block per pace, in an empty area of the chart: x and y place the
# heading's baseline corner, on the side given by hjust; leader lines run
# from (from_x, from_y) to each spell.
near_blocks <- tribble(
  ~pace, ~x,  ~y,    ~hjust, ~from_x, ~from_y,
  "q95", 337, 13.5,  1,      339,     11.8,
  "q75", 410, 13.4,  0,      425,     9.2,
  "q50", 330, -5.6,  1,      332,     -6.2
)

# Inputs ----------------------------------------------------------------------
read_table <- function(dir, file) {
  read_csv(file.path(dir, file), show_col_types = FALSE)
}

spells <- read_table(table_dir, "growth_spells.csv")
curve <- read_table(table_dir, "growth_curve.csv")
focus_name <- read_table(here("data", "inputs"), "country_inputs.csv") |>
  filter(iso3c == focus_iso) |>
  pull(country)
# The 2025 score is the start of every path, so the same at each pace.
focus_level <- read_table(table_dir, "learning_paths.csv") |>
  filter(iso3c == focus_iso, year == 2025) |>
  pull(hlo) |>
  unique()
stopifnot(length(focus_name) == 1, length(focus_level) == 1)

# Peru's PISA 2000-12 spell starts at 329.98, just below the curve's
# support (330): rule = 2 gives it the value at 330.
pace_at <- function(level, pace) {
  approx(curve$level, curve[[pace]], level, rule = 2)$y
}

curve_long <- curve |>
  select(level, all_of(pace_names), mean) |>
  pivot_longer(-level, names_to = "curve", values_to = "gain") |>
  mutate(curve = factor(
    if_else(curve == "mean", "Mean", pace_labels[curve]),
    levels = c(rev(pace_labels), "Mean")))

# Where the vertical line crosses each pace curve.
focus_points <- tibble(pace = pace_names, level = focus_level) |>
  mutate(gain = mapply(pace_at, level, pace),
         curve = factor(pace_labels[pace], levels = levels(curve_long$curve)),
         label = formatC(gain, format = "f", digits = 1),
         # Value above the point, but below it on the top curve, clear of
         # the leader lines that come down from above.
         below = pace == pace_names[length(pace_names)],
         vjust = if_else(below, 1, 0),
         label_y = gain + if_else(below, -0.6, 0.3))

#' The example spells, with their labels, checked against the curves.
#'
#' @param max_distance Largest distance allowed from the curve, in points a
#'   year.
example_spells <- function(examples, max_distance) {
  out <- spells |>
    inner_join(examples, by = c("iso3c", "test", "start_year")) |>
    mutate(curve_gain = mapply(pace_at, level, pace),
           spell = paste0(country, ", ", test, " ", start_year, "-",
                          sprintf("%02d", end_year %% 100)))
  stopifnot(nrow(out) == nrow(examples),
            all(abs(out$gain - out$curve_gain) < max_distance))
  out
}

# Figure ----------------------------------------------------------------------
y_range <- range(spells$gain)

#' Examples to ring: spells that start within 1.5 points of an earlier one,
#' with a gain within 0.3 points a year, share its ring (two rings that
#' close would merge into a blot).
ring_points <- function(examples) {
  keep <- rep(TRUE, nrow(examples))
  for (i in seq_len(nrow(examples))) {
    near_earlier <- seq_len(i - 1)[
      keep[seq_len(i - 1)] &
        abs(examples$level[seq_len(i - 1)] - examples$level[i]) < 1.5 &
        abs(examples$gain[seq_len(i - 1)] - examples$gain[i]) < 0.3]
    keep[i] <- length(near_earlier) == 0
  }
  examples[keep, ]
}

#' Everything but the example labels: spells, curves and the focus country.
#'
#' @param examples Example spells (level, gain), ringed. Leader lines, if
#'   any, must be drawn before the rings, which hide their ends.
#' @param leaders Optional layer of leader lines.
base_figure <- function(examples, leaders = NULL) {
  ggplot(spells, aes(level, gain)) +
    geom_hline(yintercept = 0, colour = "grey60") +
    geom_vline(xintercept = focus_level, colour = copper, linewidth = 0.9) +
    annotate("text", x = focus_level + 3, y = y_range[2],
             label = paste0(focus_name, ", 2025: ", round(focus_level)),
             hjust = 0, vjust = 1, colour = copper, size = 5,
             fontface = "bold") +
    annotate("text", x = focus_level + 3, y = y_range[2] - 1.3,
             label = "Points a year at each pace, at this score",
             hjust = 0, vjust = 1, colour = copper, size = 4.2) +
    geom_point(colour = "grey70", alpha = 0.6, size = 2) +
    geom_line(data = curve_long, aes(colour = curve, linetype = curve),
              linewidth = 1.3) +
    leaders +
    # White-filled rings, visible on any curve colour.
    geom_point(data = ring_points(examples), shape = 21, fill = "white",
               colour = navy, stroke = 2, size = 4.2) +
    # Crossing points on top, so they show when an example sits on the line.
    geom_point(data = focus_points, aes(fill = curve), shape = 21,
               colour = "white", stroke = 0.8, size = 3, show.legend = FALSE) +
    # Values just right of each point, in the gaps between curves.
    geom_text(data = focus_points,
              aes(y = label_y, label = label, vjust = vjust), hjust = 0,
              nudge_x = 2.5, colour = "grey10", size = 4.6,
              fontface = "bold") +
    scale_colour_manual(values = c(pace_colours, Mean = "grey30"),
                        name = NULL) +
    scale_fill_manual(values = c(pace_colours, Mean = "grey30"),
                      guide = "none") +
    scale_linetype_manual(values = c(pace_linetypes, Mean = "dotted"),
                          name = NULL) +
    labs(x = "Harmonized test score at the start of the period",
         y = "Change in test score (points a year)") +
    theme_note() +
    theme(legend.key.width = unit(1.5, "cm"))
}

#' One example per pace, each with its own label, kept clear of the curves
#' and the vertical line.
spread_figure <- function(examples) {
  labels <- example_spells(examples, spread_distance) |>
    mutate(label = paste0(spell, "\n", pace_labels[pace]))
  # Unlabelled points along the curves and the vertical line: the labels
  # repel from them.
  repel_data <- bind_rows(
    labels |> select(level, gain, label, nudge_x, nudge_y),
    curve_long |>
      filter(level %% 5 == 0) |>
      transmute(level, gain, label = "", nudge_x = 0, nudge_y = 0),
    tibble(level = focus_level,
           gain = seq(y_range[1], y_range[2], length.out = 40),
           label = "", nudge_x = 0, nudge_y = 0)
  )
  fig <- base_figure(labels) +
    geom_label_repel(data = repel_data, aes(label = label),
                     colour = "grey10", size = 4.6,
                     fill = alpha("white", 0.9), label.size = 0.2,
                     min.segment.length = 0, box.padding = 0.6,
                     point.padding = 0.3, nudge_x = repel_data$nudge_x,
                     nudge_y = repel_data$nudge_y, max.overlaps = Inf,
                     seed = 1)
  list(fig = fig, labels = labels)
}

#' Several examples per pace, listed in one text block per pace with leader
#' lines to each spell.
block_figure <- function(examples, blocks) {
  labels <- example_spells(examples, near_distance)
  stopifnot(setequal(labels$pace, blocks$pace))
  block_text <- labels |>
    arrange(pace, level) |>
    group_by(pace) |>
    summarise(items = paste(spell, collapse = "\n")) |>
    inner_join(blocks, by = "pace") |>
    mutate(heading = pace_labels[pace])
  leaders <- labels |> inner_join(blocks, by = "pace")

  fig <- base_figure(
    labels,
    geom_segment(data = leaders,
                 aes(x = from_x, y = from_y, xend = level, yend = gain),
                 colour = "grey20", linewidth = 0.5)) +
    geom_text(data = block_text,
              aes(x = x, y = y, label = heading, hjust = hjust),
              vjust = 0, colour = "grey10", size = 4.6, fontface = "bold") +
    geom_text(data = block_text,
              aes(x = x, y = y - 0.35, label = items, hjust = hjust),
              vjust = 1, colour = "grey10", size = 4.6, lineheight = 0.95)
  list(fig = fig, labels = labels)
}

figures <- list(
  list(result = spread_figure(spread), suffix = ""),
  list(result = block_figure(near, near_blocks), suffix = "near_")
)
for (f in figures) {
  out_file <- file.path(figure_dir, paste0("fig1_paces_examples_", f$suffix,
                                           focus_iso, ".png"))
  ggsave(out_file, f$result$fig, width = 11, height = 6.6, dpi = 300,
         bg = "white")
  f$result$labels |>
    arrange(pace, level) |>
    select(pace, spell, level, gain, curve_gain) |>
    print()
  message("Saved ", out_file)
}
focus_points |> select(pace, gain) |> print()
message(focus_name, " 2025: ", round(focus_level, 1))
