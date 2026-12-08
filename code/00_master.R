# 00_master.R
# Runs the learning gains analysis from the source data to the app data.
# Set the country shown in the figures in functions/settings.R (or with the
# FOCUS_COUNTRY environment variable).

library(here)

scripts <- c("01_prepare_inputs.R", "02_growth_curve.R",
             "03_learning_paths.R", "04_wage_gdp_gains.R",
             "05_export_app_data.R")
for (script in scripts) {
  message("Running ", script)
  source(here("code", script), local = new.env())
}
