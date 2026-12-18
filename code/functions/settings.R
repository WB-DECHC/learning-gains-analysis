# settings.R
# Choices shared across scripts.

# Paces of improvement: quantiles of the annual change in HLO at each level.
pace_quantiles <- c(0.50, 0.75, 0.95)
pace_names <- paste0("q", round(100 * pace_quantiles))
pace_labels <- setNames(
  paste0(round(100 * pace_quantiles), "th percentile pace"), pace_names)

# Ceiling: test scores stop rising here. A round number just below the
# upper bound of the curve's support (HLO 552, the highest level observed in
# at least 10 countries).
hlo_ceiling <- 550

# Schooling paces (06_schooling_curve.R): school-age expected years of
# school (ages 6-17, at most 12 years). Trends are OLS slopes over windows of
# eight consecutive years with the same estimation method, starting every
# four years, ending by 2019 (before COVID-19 school closures).
eys_window_years <- 8
eys_window_step <- 4
eys_last_year <- 2019
# Ceiling: school-age EYS stops rising here. A round number just below the
# upper bound of the curve's support (the highest level observed in at least
# 10 countries).
eys_ceiling <- 11.5
# School ages: a cohort's EYS gain is the mean of the path gain over the
# years it is aged 6 to 17.
school_age_min <- 6
school_age_max <- 17

# Pace shown in the wage and GDP chart.
figure_pace <- "q75"

# Country shown in the figures (ISO3 code); override with the FOCUS_COUNTRY
# environment variable.
focus_country <- Sys.getenv("FOCUS_COUNTRY", "IND")
