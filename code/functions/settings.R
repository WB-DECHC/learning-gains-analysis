# settings.R
# Choices shared across scripts.

# Paces of improvement: quantiles of the annual change in HLO at each level.
pace_quantiles <- c(0.50, 0.75, 0.95)
pace_names <- paste0("q", round(100 * pace_quantiles))
pace_labels <- setNames(
  paste0(round(100 * pace_quantiles), "th percentile pace"), pace_names)

# Pace shown in the wage and GDP chart.
figure_pace <- "q75"

# Country shown in the figures (ISO3 code); override with the FOCUS_COUNTRY
# environment variable.
focus_country <- Sys.getenv("FOCUS_COUNTRY", "IND")
