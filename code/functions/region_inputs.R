# region_inputs.R
# Regions and other World Bank country groups, treated as if each were one
# "average country" (as in the HCI+ app): inputs are population-weighted means
# over the group's countries, and the model then runs on them unchanged.
#
# Membership follows the HCI+ app:
#   - Regions and income groups: the classification in the HCI+ file. It is
#     current: Afghanistan and Pakistan are in the Middle East group (checked
#     against the World Bank API with wbstats, December 2026).
#   - Other groups: the "compositions" sheet of CLASS.xlsx.
# CLASS.xlsx predates the move of Afghanistan and Pakistan and the latest
# income classification, so groups that combine a region or income group with
# another criterion are rebuilt from the HCI+ classification.

# Weighting -------------------------------------------------------------------
# Past scores exist for fewer countries than the 2025 score (China, for
# example, has none before 2020). A past year is kept only if countries with a
# score hold at least this share of the group's population; otherwise the
# series would mostly show countries entering the average.
min_history_coverage <- 0.95

# World Bank codes of each region, of the region excluding high income and of
# the region's IDA and IBRD countries (NA where the group is not defined).
region_codes <- tibble::tribble(
  ~region, ~code, ~code_not_high, ~code_ida_ibrd,
  "East Asia & Pacific", "EAS", "EAP", "TEA",
  "Europe & Central Asia", "ECS", "ECA", "TEC",
  "Latin America & Caribbean", "LCN", "LAC", "TLA",
  "Middle East, North Africa, Afghanistan & Pakistan", "MEA", "MNA", "TMN",
  "North America", "NAC", NA, NA,
  "South Asia", "SAS", NA, "TSA",
  "Sub-Saharan Africa", "SSF", "SSA", "TSS"
)

income_codes <- tibble::tribble(
  ~code, ~group, ~income_groups,
  "HIC", "High income", "High income",
  "UMC", "Upper middle income", "Upper middle income",
  "LMC", "Lower middle income", "Lower middle income",
  "LIC", "Low income", "Low income",
  "MIC", "Middle income", c("Lower middle income", "Upper middle income"),
  "LMY", "Low & middle income",
  c("Low income", "Lower middle income", "Upper middle income")
)

# Groups taken as listed in CLASS.xlsx. Left out: the four demographic
# dividend groups (not in the HCI+ app) and OECD members, whose weighted
# average would sit next to the app's OECD reference line, a simple average.
class_codes <- c("AFE", "AFW", "ARB", "CEB", "CSS", "EMU", "EUU", "FCS",
                 "HPC", "IBD", "IBT", "IDA", "IDB", "IDX", "LDC", "OSS",
                 "PSS", "SST", "WLD")

#' Countries in each region or group.
#'
#' @param economies Tibble with iso3c, region and income_group, as classified
#'   in the HCI+ file.
#' @param class_file Path to the World Bank CLASS.xlsx.
#' @return Tibble with one row per group and country: code, group, type
#'   ("region", "income" or "other") and iso3c.
region_members <- function(economies, class_file) {
  lending <- readxl::read_excel(class_file, sheet = "List of economies") |>
    filter(!is.na(`Lending category`)) |>
    pull(Code)
  by_region <- inner_join(economies, region_codes, by = "region")

  regions <- transmute(by_region, code, group = region, type = "region", iso3c)
  not_high <- by_region |>
    filter(!is.na(code_not_high), !income_group %in% "High income") |>
    transmute(code = code_not_high,
              group = paste(region, "(excluding high income)"),
              type = "other", iso3c)
  ida_ibrd <- by_region |>
    filter(!is.na(code_ida_ibrd), iso3c %in% lending) |>
    transmute(code = code_ida_ibrd, group = paste(region, "(IDA & IBRD)"),
              type = "other", iso3c)
  income <- income_codes |>
    unnest(income_groups) |>
    inner_join(economies, by = c(income_groups = "income_group"),
               relationship = "many-to-many") |>
    transmute(code, group, type = "income", iso3c)
  listed <- readxl::read_excel(class_file, sheet = "compositions") |>
    filter(WB_Group_Code %in% class_codes) |>
    transmute(code = WB_Group_Code,
              group = sub(" (SST)", "", WB_Group_Name, fixed = TRUE),
              type = "other", iso3c = WB_Country_Code)

  members <- bind_rows(regions, income, not_high, ida_ibrd, listed)
  stopifnot(setequal(listed$code, class_codes),
            !anyDuplicated(select(members, code, iso3c)),
            !any(members$code %in% economies$iso3c))
  members
}

#' Inputs of the average country in each group.
#'
#' @param members Output of region_members(), limited to countries with data.
#' @param countries Country inputs, one row per country (LTGM gaps filled).
#' @param weights Tibble of iso3c and population.
#' @return Tibble in the layout of country_inputs.csv (code in iso3c, name in
#'   country), plus type and n_countries.
average_country <- function(members, countries, weights) {
  current <- c("hlo_2025", "eys_total", "labor_share", "depreciation",
               "capital_output", "investment_rate")
  past <- c("hlo_2010", "hlo_2015", "hlo_2020")
  past_mean <- function(x, w) {
    seen <- !is.na(x)
    if (sum(w[seen]) / sum(w) < min_history_coverage) return(NA_real_)
    weighted.mean(x[seen], w[seen])
  }
  members |>
    inner_join(select(countries, -country), by = "iso3c") |>
    inner_join(weights, by = "iso3c") |>
    group_by(iso3c = code, country = group, type) |>
    summarise(across(all_of(past), \(x) past_mean(x, population)),
              across(all_of(current), \(x) weighted.mean(x, population)),
              oecd = FALSE,
              ltgm_imputed = any(ltgm_imputed),
              n_countries = n(), .groups = "drop")
}

#' Country inputs followed by the regions, for the scripts that run the model.
#'
#' @param input_dir Folder of model inputs.
#' @return country_inputs.csv and region_inputs.csv in one tibble; type is
#'   "country", "region", "income" or "other".
read_economies <- function(input_dir) {
  bind_rows(
    read_csv(file.path(input_dir, "country_inputs.csv"),
             show_col_types = FALSE) |>
      mutate(type = "country"),
    read_csv(file.path(input_dir, "region_inputs.csv"),
             show_col_types = FALSE)
  )
}

#' Working-age population of countries and regions.
#'
#' @param input_dir Folder of model inputs.
#' @return Tibble of iso3c, year and one column per age.
read_working_age_population <- function(input_dir) {
  bind_rows(
    read_csv(file.path(input_dir, "working_age_population.csv"),
             show_col_types = FALSE),
    read_csv(file.path(input_dir, "region_working_age_population.csv"),
             show_col_types = FALSE)
  )
}
