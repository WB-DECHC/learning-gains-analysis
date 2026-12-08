# cohort_model.R
# Learning path and cohort model. Each cohort's test score gain comes from a
# learning path (a value for each year). Earnings follow the HCI+ return to
# learning-adjusted years of school; GDP follows the World Bank Long-Term
# Growth Model (LTGM-HC) with gradual capital accumulation.

# Parameters ------------------------------------------------------------------
reform_start <- 2026          # first cohort aged 15 with better learning
age_at_test <- 15
work_age_min <- 20           # LTGM-HC working ages, 20-64
work_age_max <- 64
return_per_lays <- 0.12
hlo_max <- 625
labor_share_bounds <- c(0.45, 0.70)
investment_target <- 0.22
investment_persistence <- 0.42
extended_end <- 2200          # capital keeps adjusting after 2100
quick_capital_lag <- 3        # benchmark: capital catches up after 3 years

#' Learning path when a country always improves at a given quantile.
#'
#' L[t + 1] = L[t] + g(L[t]), where g is the growth curve. Below the support
#' of the curve, growth is held at its value at the lower bound; above the
#' upper bound, growth is zero (no evidence on fast progress there). Scores
#' never exceed the HLO maximum.
#'
#' @param start_level HLO in the base year.
#' @param curve_level Levels of the growth curve (sorted grid).
#' @param curve_gain Annual gains matching curve_level.
#' @param years Years of the path; the first is the base year.
#' @return Numeric vector of HLO by year.
learning_path <- function(start_level, curve_level, curve_gain, years) {
  upper <- max(curve_level)
  path <- numeric(length(years))
  path[1] <- start_level
  for (i in seq_along(years)[-1]) {
    level <- path[i - 1]
    gain <- if (level >= upper) 0 else
      approx(curve_level, curve_gain, xout = level, rule = 2)$y
    path[i] <- min(level + max(gain, 0), max(level, upper), hlo_max)
  }
  path
}

#' Earnings gain of a cohort from a test score gain (HCI+ return).
#'
#' @param hlo_gain HLO gain over the base year.
#' @param eys Expected years of school (pre-primary included).
#' @return Proportional earnings gain.
earnings_gain <- function(hlo_gain, eys) {
  exp(return_per_lays * eys * hlo_gain / hlo_max) - 1
}

#' Workforce earnings gain by year for one country.
#'
#' @param gain_by_cohort Tibble of cohort_year (year aged 15) and hlo_gain.
#' @param eys Expected years of school (pre-primary included).
#' @param pop WPP rows for the country (year, age, population), ages 20-64.
#' @return Tibble of year, workforce_gain and treated_share.
simulate_workforce <- function(gain_by_cohort, eys, pop) {
  pop |>
    mutate(cohort_year = year - age + age_at_test) |>
    left_join(gain_by_cohort, by = "cohort_year") |>
    mutate(hlo_gain = coalesce(hlo_gain, 0),
           earnings_gain = earnings_gain(hlo_gain, eys)) |>
    group_by(year) |>
    summarise(workforce_gain = weighted.mean(earnings_gain, population),
              treated_share = weighted.mean(hlo_gain > 0, population),
              .groups = "drop")
}

#' Investment rate path, as in the LTGM-HC.
#'
#' Constant at its recent level until 2029, then converging to the world
#' average with targets for 2050, 2075 and 2100, linear in between.
#'
#' @param s0 Recent investment rate (share of GDP).
#' @param years Years to return.
#' @return Numeric vector of investment rates.
investment_path <- function(s0, years) {
  target_years <- c(2029, 2050, 2075, 2100)
  weights <- investment_persistence^((target_years - 2025) / 25)
  targets <- c(s0, (weights * s0 + (1 - weights) * investment_target)[-1])
  approx(target_years, targets, xout = years, rule = 2)$y
}

#' GDP gain over no reform, without and with capital accumulation.
#'
#' Relative to a no-reform path with the same TFP, population and
#' investment rate: y = k^(1-b) (1 + w)^b, where k is capital relative to
#' the no-reform path, and k' = ((1 - d) k + phi y) / ((1 - d) + phi), with
#' phi = s / (K/Y).
#'
#' @param workforce_gain Workforce earnings gain by year (sorted by year).
#' @param years Years matching workforce_gain.
#' @param b Labor share.
#' @param d Depreciation rate.
#' @param ky Capital-output ratio.
#' @param s0 Recent investment rate.
#' @return List of three numeric vectors.
gdp_gains <- function(workforce_gain, years, b, d, ky, s0) {
  phi <- investment_path(s0, years) / ky
  k <- 1
  y <- numeric(length(years))
  for (i in seq_along(years)) {
    y[i] <- k^(1 - b) * (1 + workforce_gain[i])^b
    k <- ((1 - d) * k + phi[i] * y[i]) / ((1 - d) + phi[i])
  }
  lagged <- c(rep(0, quick_capital_lag),
              head(workforce_gain, -quick_capital_lag))
  list(no_capital = (1 + workforce_gain)^b - 1, capital = y - 1,
       quick_capital = (1 + workforce_gain)^b * (1 + lagged)^(1 - b) - 1)
}

#' Full cohort simulation for one country.
#'
#' @param gain_by_cohort Tibble of cohort_year and hlo_gain.
#' @param eys Expected years of school.
#' @param pop WPP rows (year, age, population), ages 20-64, to 2100.
#' @param b,d,ky,s0 Capital parameters (see gdp_gains).
#' @return Tibble by year to extended_end: workforce_gain, treated_share,
#'   entrant_wage_gain, gdp_no_capital, gdp_capital, gdp_quick_capital.
simulate_country <- function(gain_by_cohort, eys, pop, b, d, ky, s0) {
  out <- simulate_workforce(gain_by_cohort, eys, pop) |> arrange(year)
  # Beyond 2100 (end of the UN projections) the workforce gain is the
  # average over a cohort's working life, as all workers are treated.
  steady <- earnings_gain(gain_by_cohort$hlo_gain, eys)
  later <- tibble(year = (max(out$year) + 1):extended_end) |>
    rowwise() |>
    mutate(workforce_gain = mean(steady[match(
      year - (work_age_min:work_age_max) + age_at_test,
      gain_by_cohort$cohort_year)]),
      treated_share = 1) |>
    ungroup()
  out <- bind_rows(out, later)
  gdp <- gdp_gains(out$workforce_gain, out$year, b, d, ky, s0)
  entrants <- gain_by_cohort |>
    transmute(year = cohort_year + work_age_min - age_at_test,
              entrant_wage_gain = earnings_gain(hlo_gain, eys))
  out |>
    mutate(gdp_no_capital = gdp$no_capital, gdp_capital = gdp$capital,
           gdp_quick_capital = gdp$quick_capital) |>
    left_join(entrants, by = "year") |>
    mutate(entrant_wage_gain = coalesce(entrant_wage_gain, 0))
}
