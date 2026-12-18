# plot_functions.R
# Figures: the growth curve (Figure 1), a country's learning paths (Figure 2)
# and its wage and GDP gains (Figure 3). Requires settings.R.

navy <- "#002244"
copper <- "#C46A2B"
# Light to dark: slower to faster paces.
pace_colours <- setNames(c("#8FA9C4", "#3E6590", navy)[seq_along(pace_names)],
                         pace_labels)
pace_linetypes <- setNames(c("dashed", "longdash", "solid")[
  seq_along(pace_names)], pace_labels)

theme_note <- function() {
  theme_minimal(base_size = 16) +
    theme(legend.position = "bottom", panel.grid.minor = element_blank())
}

#' Annual change in HLO against level, with the quantile and mean curves.
#'
#' @param spells Spells (iso3c, test, start_year, end_year, gain, level).
#' @param growth_curve Curve grid (level, one column per pace, mean).
#' @param label_spells Spells to label (iso3c, test, start_year, name,
#'   nudge_x, nudge_y).
#' @param highlight_pace Optional pace name (e.g. "q75"): that curve is
#'   drawn in navy over the others, which turn light grey, the labelled
#'   spells are drawn in copper, and labels keep clear of the curve.
#' @return ggplot.
plot_growth_curve <- function(spells, growth_curve, label_spells,
                              highlight_pace = NULL) {
  labels <- spells |>
    inner_join(label_spells, by = c("iso3c", "test", "start_year")) |>
    mutate(label = paste0(name, ", ", test, " ", start_year, "-",
                          sprintf("%02d", end_year %% 100)))
  stopifnot(nrow(labels) == nrow(label_spells))

  curve_long <- growth_curve |>
    select(level, all_of(pace_names), mean) |>
    pivot_longer(-level, names_to = "curve", values_to = "gain") |>
    mutate(curve = factor(
      if_else(curve == "mean", "Mean", pace_labels[curve]),
      levels = c(rev(pace_labels), "Mean")))

  curve_colours <- c(pace_colours, Mean = "grey30")
  label_colour <- navy
  top_curve <- NULL
  repel_data <- labels
  if (!is.null(highlight_pace)) {
    highlight <- pace_labels[highlight_pace]
    curve_colours[] <- "grey80"
    curve_colours[highlight] <- navy
    label_colour <- copper
    top_curve <- filter(curve_long, curve == highlight)
    # Unlabelled points every 5 HLO along the curve: labels repel from them.
    repel_data <- bind_rows(
      labels,
      top_curve |>
        filter(level %% 5 == 0) |>
        transmute(level, gain, label = "", nudge_x = 0, nudge_y = 0))
  }

  ggplot(spells, aes(level, gain)) +
    geom_hline(yintercept = 0, colour = "grey60") +
    geom_point(colour = "grey70", alpha = 0.6, size = 2) +
    geom_line(data = curve_long, aes(colour = curve, linetype = curve),
              linewidth = 1.3) +
    (if (!is.null(top_curve))
      geom_line(data = top_curve, aes(colour = curve, linetype = curve),
                linewidth = 1.6)) +
    geom_point(data = labels, colour = label_colour, size = 3) +
    geom_label_repel(data = repel_data, aes(label = label),
                     colour = "grey10", size = 4.6,
                     fill = alpha("white", 0.9), label.size = 0.2,
                     min.segment.length = 0, box.padding = 0.6,
                     point.padding = 0.3, nudge_x = repel_data$nudge_x,
                     nudge_y = repel_data$nudge_y, max.overlaps = Inf,
                     seed = 1) +
    scale_colour_manual(values = curve_colours, name = NULL) +
    scale_linetype_manual(values = c(pace_linetypes, Mean = "dotted"),
                          name = NULL) +
    labs(x = "Harmonized test score at the start of the period",
         y = "Change in test score (points a year)") +
    theme_note() +
    theme(legend.key.width = unit(1.5, "cm"))
}

#' Annual change in school-age EYS against level, with the pace curves.
#'
#' Labels the fastest spell of each AFW country with one.
#'
#' @param spells Spells (iso3c, country, start_year, end_year, gain, level).
#' @param schooling_curve Curve grid (level, one column per pace, mean).
#' @param highlight ISO3 codes whose spells are drawn in copper.
#' @return ggplot.
plot_schooling_curve <- function(spells, schooling_curve, highlight = NULL) {
  curve_long <- schooling_curve |>
    select(level, all_of(pace_names), mean) |>
    pivot_longer(-level, names_to = "curve", values_to = "gain") |>
    mutate(curve = factor(
      if_else(curve == "mean", "Mean", pace_labels[curve]),
      levels = c(rev(pace_labels), "Mean")))
  marked <- filter(spells, iso3c %in% highlight)

  ggplot(spells, aes(level, gain)) +
    geom_hline(yintercept = 0, colour = "grey60") +
    geom_point(colour = "grey70", alpha = 0.6, size = 2) +
    geom_point(data = marked, colour = copper, alpha = 0.8, size = 2.4) +
    geom_line(data = curve_long, aes(colour = curve, linetype = curve),
              linewidth = 1.3) +
    scale_colour_manual(values = c(pace_colours, Mean = "grey30"),
                        name = NULL) +
    scale_linetype_manual(values = c(pace_linetypes, Mean = "dotted"),
                          name = NULL) +
    scale_x_continuous(breaks = seq(0, 12, by = 2)) +
    labs(x = "Expected years of school (ages 6-17) at the start of the period",
         y = "Change in expected years of school\n(years a year)") +
    theme_note() +
    theme(legend.key.width = unit(1.5, "cm"))
}

#' A country's learning paths at each pace, to 2100.
#'
#' @param country_paths Paths for one country (pace, year, hlo).
#' @param oecd_average OECD average HLO, drawn as a reference line.
#' @return ggplot.
plot_learning_path <- function(country_paths, oecd_average) {
  plot_df <- country_paths |>
    filter(year <= 2100) |>
    mutate(pace = factor(pace_labels[pace], levels = rev(pace_labels)))
  end_labels <- filter(plot_df, year %in% c(2050, 2100))

  ggplot(plot_df, aes(year, hlo, colour = pace, linetype = pace)) +
    geom_hline(yintercept = oecd_average, colour = "grey60",
               linetype = "dotted") +
    annotate("text", x = 2026, y = oecd_average,
             label = paste0("OECD average: ", round(oecd_average)),
             hjust = 0, vjust = -0.5, colour = "grey40", size = 5) +
    geom_line(linewidth = 1.3) +
    geom_point(data = end_labels, size = 2.5) +
    geom_text(data = end_labels, aes(label = round(hlo)), size = 5,
              hjust = 1, vjust = -0.4, nudge_x = -0.8, show.legend = FALSE) +
    scale_colour_manual(values = pace_colours, name = NULL) +
    scale_linetype_manual(values = pace_linetypes, name = NULL) +
    scale_x_continuous(breaks = seq(2030, 2100, by = 10)) +
    scale_y_continuous(expand = expansion(mult = c(0.03, 0.08))) +
    labs(x = NULL, y = "Harmonized test score (15-year-olds)") +
    theme_note() +
    theme(legend.key.width = unit(1.5, "cm"))
}

#' Wages of new workers and GDP per capita over time, for one path.
#'
#' Annotations mark the three sources of delay: the reform reaches workers
#' five years later, new cohorts replace older workers slowly, and capital
#' adjusts gradually. Their positions are computed from the data so the
#' chart works for any country.
#'
#' @param plot_data One country and pace: year, entrant_wage_gain,
#'   gdp_quick_capital, gdp_capital and gdp_no_capital.
#' @param long_run_gain Long-run gain, drawn as a dotted reference line.
#' @param turnover_year Year of the workforce turnover arrow.
#' @param capital_year Year of the capital response arrow.
#' @return ggplot.
plot_cohort_gains <- function(plot_data, long_run_gain, turnover_year = 2060,
                              capital_year = 2095) {
  series_names <- c(
    "Wages of workers starting work",
    "GDP per capita, capital adjusts after 3 years (benchmark)",
    "GDP per capita, capital accumulates (LTGM)",
    "GDP per capita, no capital response"
  )
  plot_df <- plot_data |>
    filter(year <= 2100) |>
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

  p <- ggplot(plot_df, aes(year, gain, colour = series, linetype = series))

  # Annotations only when the path brings a gain (countries already at the
  # top of the curve's support do not improve).
  if (top > 0.005) {
    turnover_top <- value_at(series_names[1], turnover_year)
    turnover_bottom <- value_at(series_names[2], turnover_year)
    capital_top <- value_at(series_names[3], capital_year)
    capital_bottom <- value_at(series_names[4], capital_year)
    p <- p +
      annotate("text", x = reform_start, y = 0.92 * top,
               label = paste0("Education reform:\nnew cohorts\nlearn more ",
                              "and\nstart work\n5 years later"),
               hjust = 0, vjust = 1, colour = copper, size = note_size,
               lineheight = 0.9) +
      annotate("segment", x = turnover_year, xend = turnover_year,
               y = turnover_bottom + arrow_gap,
               yend = turnover_top - arrow_gap, colour = "grey35",
               linewidth = 0.6,
               arrow = arrow(ends = "both", length = unit(0.1, "inches"))) +
      # Labels sit in empty areas: turnover above the wage line, left of
      # its arrow; capital below the lowest line.
      annotate("text", x = turnover_year - 0.5,
               y = turnover_top + 0.03 * top,
               label = "Workforce turnover:\nnew cohorts replace\nolder workers",
               hjust = 1, vjust = 0, colour = "grey25", size = note_size,
               lineheight = 0.9) +
      annotate("segment", x = capital_year, xend = capital_year,
               y = capital_bottom + arrow_gap,
               yend = capital_top - arrow_gap, colour = "grey35",
               linewidth = 0.6,
               arrow = arrow(ends = "both", length = unit(0.1, "inches"))) +
      annotate("text", x = capital_year, y = capital_bottom - 0.03 * top,
               label = "Capital\nresponse", hjust = 0.5, vjust = 1,
               colour = "grey25", size = note_size, lineheight = 0.9)
  }

  p +
    geom_hline(yintercept = long_run_gain, colour = "grey70",
               linetype = "dotted") +
    annotate("text", x = 2027, y = long_run_gain,
             label = paste0("Long run: ", round(100 * long_run_gain), "%"),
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
    scale_x_continuous(breaks = seq(2030, 2100, by = 10),
                       sec.axis = sec_axis(~ . - (reform_start - 1),
                                           name = "Years since the reform",
                                           breaks = seq(5, 75, by = 10))) +
    labs(x = NULL, y = "Increase over no reform") +
    guides(colour = guide_legend(ncol = 1),
           linetype = guide_legend(ncol = 1)) +
    theme_note() +
    theme(legend.justification = "left")
}
