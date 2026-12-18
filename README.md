# Learning gains: how fast could learning improve, and what would it be worth?

**Website:** <https://wb-dechc.github.io/learning-gains-analysis/>

## Overview

This package traces how a country's test scores could rise if it improved at
a given pace for its level of learning, and what that would add to wages and
GDP per capita. It covers every country with HCI+ data (171 countries) and
exports the inputs and results as JSON for an interactive tool. The same
results are computed for the seven World Bank regions, income groups and other
country groups, each treated as one average country (see "Regions").

There are three steps.

1. **Growth curves.** Following Mahler, Serajuddin, Wadhwa and Yonzan (2026,
   "The World Is Developing at Its Slowest Pace in 75 Years", PRWP 11350):
   - The data are 480 periods of sustained change in 110 countries. Each
     period covers three consecutive rounds of the same international or
     regional assessment (PISA, TIMSS, PIRLS, LLECE, PASEC, SACMEQ, PILNA),
     spans at least six years and ends by 2019.
   - Gain is the OLS slope of HLO on year. Level is the fitted HLO at the
     start of the period. Declines are kept.
   - Quantile regressions of the gain on a quadratic in the level give the
     50th, 75th and 95th percentile paces, plus the mean. The quadratic
     replaced a B-spline (4 degrees of freedom), which spiked at the ends of
     the support where data are thin (`compare_curve_forms.R`).
   - The curves are used only over levels observed in at least 10 countries
     (HLO 330 to 552).
2. **Learning paths.** L[t+1] = L[t] + g(L[t]), starting from the 2025 HLO in
   the HCI+. Growth slows as the level rises. It is held at the lower-bound
   value below 330 and stops at 550 (`hlo_ceiling`), a round number just
   below the upper bound of 552.
3. **Wages and GDP.**
   - The cohort aged 15 in year c scores L[c] - L[2025] higher and starts
     work at 20.
   - Its earnings rise by exp(0.12 × EYS × ΔHLO / 625) - 1, the HCI+ return
     to learning-adjusted years of school. Expected years of school (EYS,
     including pre-primary) are held at their 2025 value.
   - Workers are ages 20-64 (UN WPP 2024).
   - GDP per capita follows the World Bank Long-Term Growth Model (LTGM-HC).
     The package reports GDP with no capital response, with gradual capital
     accumulation (main), and with capital adjusting after three years
     (benchmark).

Run `code/00_master.R` to reproduce everything (about 30 seconds).

**Schooling extension (AFW, December 2026).** Scripts 06-08 add a second
dimension for Western and Central Africa: expected years of school (EYS)
rise along with test scores, at the same pace.

- Schooling paces come from the annual HCI+ EYS panel (1999-2019): eight-year
  windows estimated with one method (with or without the repetition
  adjustment), OLS slope, and the same quadratic quantile regressions. They
  apply to EYS with pre-primary, as in the HCI+ (gaps in pre-primary are
  interpolated within each country), and stop at 12.5 years.
- A cohort's EYS gain is the mean path gain over the years it is aged 5-17.
  Earnings rise by exp(0.12 × (EYS1·HLO1 − EYS0·HLO0) / 625) − 1, so raising
  both gives an interaction gain.
- Each country and pace has three scenarios (learning only, schooling only,
  both). The learning-only scenario reproduces `wage_gdp_gains.csv` exactly
  (checked in `07_schooling_scenarios.R`), and the app data are unchanged.
- `reports/afw_learning_schooling.qmd` renders the AFW note (docx); the
  workbook `output/afw_learning_schooling_data.xlsx` is a copy for sharing of
  the AFW tables.


### Regions

As in the HCI+ app, a region is treated as if it were one "average country",
and the model runs on it unchanged.

- **Inputs.** HLO, expected years of school and the LTGM parameters are means
  over the group's countries with HCI+ data, weighted by total population in
  2023. The working-age population is the sum over the same countries.
- **Reading the results.** They describe the average country. They are not the
  sum of the countries' gains, which would need GDP weights.
- **Groups.** 43 groups: 7 regions, 6 income groups and 30 other World Bank
  groups, close to the list in the HCI+ app. Regions and income groups follow
  the classification in `hci_plus_index.csv`, where Afghanistan and Pakistan
  are in the Middle East group. This matched the World Bank API
  (`wbstats::wb_countries()`) for every country in December 2026.
- **`CLASS.xlsx` is an older edition** (2023 GNI per capita), from before that
  move. It is used only for the groups it alone defines (IDA and IBRD lending,
  fragile situations, small states, and so on). Groups that combine a region or
  income group with another criterion are rebuilt from the current
  classification.
- **Differences from the HCI+ app's own averages.** Its "excluding high
  income", middle-income and small-state groups use older lists (Russia still
  counts as middle income there, for example), so those few differ.
- **Left out.** "Ideal society" (a benchmark), the older "Middle East & North
  Africa" definition, and OECD members, whose weighted average would sit next
  to the app's OECD reference line, a simple average of countries.
- **Past scores.** A past year is kept only if countries with a score hold at
  least 95 percent of the group's population (`min_history_coverage`). Many
  countries, China among them, have no score before 2020.

Regions are kept in their own input files, so `country_inputs.csv` holds
countries only. In `output/`, region rows follow the country rows, with the
World Bank group code in `iso3c`. Leave them out of any average over
countries.

## Data availability

| File (`data/raw/`) | Source | Access | Status |
|---|---|---|---|
| `hci_plus_index.csv` | World Bank HCI+ 2026, LHCI-Production (`03_output/hci_plus/hci_plus_index.csv`, October 2026 vintage). Used: `hlo_mf_2025`, `eys_mf_2025`, `eys_pp_mf_2025`, country names, region and income group | 2026 | Internal; public release planned |
| `hlo_test_panel.csv` | World Bank Harmonized Learning Outcomes, 2025 update, by country, assessment and round, assessments kept separate (`hlo_2025_unmerged_numeraire.dta`) | 2026 | Internal |
| `wpp_population_single_age.csv` | UN World Population Prospects 2024, medium variant, single ages 15-70, 2024-2100 (https://population.un.org/wpp/) | 2026 | Public, CC BY 3.0 IGO |
| `ltgm_country_parameters.csv` | World Bank Long-Term Growth Model v5.74, September 2026 (www.worldbank.org/LTGM), "data" sheet: depreciation and labor share (PWT 11.0), capital-output ratio (PIM 2024), investment rate (IMF WEO forecast, 2025-30 average) | 2026 | Public |
| `oecd_members.csv` | OECD member list, 38 countries (https://www.oecd.org/en/about/members-partners.html) | 2026 | Public |
| `population_2023.csv` | Total population in 2023, from the HCI+ app (`app/src/lib/data/data-additional-joins.csv`, `population_2023`); weights of the regions | 2026 | Public |
| `CLASS.xlsx` | World Bank country classification and groups, edition based on 2023 GNI per capita (https://databankfiles.worldbank.org/public/ddpext_download/site-content/CLASS.xlsx) | 2026 | Public |
| `eys_panel.csv` | World Bank Education Analytics EYS panel used for the HCI+ (`HCI-Plus/01_raw_data/hci_education/eys_data_for_HCI_Team_Dec_11_2025_v2.dta`), 1999-2024. Used: `eys_sa_mf_fill`, `eys_sa_mf_type`, `eys_pp_mf_fill` (pre-primary gaps interpolated in `01_prepare_inputs.R`). Extracted by `code/pull_eys_panel.R` | 2026 | Internal |

The raw files were extracted from the source files above by
`LAC_Learning_Gaps/code/01_pull_data.R` (OneDrive, `GGHCE/HCI/Analysis`).
They are committed here so that the package runs on its own.
`01_prepare_inputs.R` trims them to the inputs in `data/inputs/`.

Investment rates are missing for 21 countries in the LTGM. They are filled
with the income-group mean and flagged in `country_inputs.csv`
(`ltgm_imputed`). Labor shares are bounded to 0.45-0.70, as in the LTGM-HC.

**Statement of rights.** The authors have legitimate access to all data
used. Public datasets may be redistributed under their licenses. The HLO and
HCI+ files are World Bank internal production files, so this repository
must stay private until the HCI+ is released.

## Instructions for replicators

1. Clone the repository and open it in R. Paths use `here::here()` (the
   `.here` marker sits at the root), so no file path needs to be edited.
2. Install the packages listed under Requirements.
3. Run `Rscript code/00_master.R`.
4. To draw Figures 2 and 3 for another country, set `focus_country` in
   `code/functions/settings.R`, or set the environment variable
   `FOCUS_COUNTRY` (for example `FOCUS_COUNTRY=BRA`).
5. To change the paces, edit `pace_quantiles` in the same file.
6. Model constants are at the top of `code/functions/cohort_model.R`.

## List of exhibits

| Exhibit | Output file | Script | Note |
|---|---|---|---|
| Figure 1: change in HLO against level, quantile and mean curves | `output/figures/fig1_growth_curve.png` | `02_growth_curve.R` (Figure 1 block); `plot_growth_curve()` | |
| Figure 2: learning paths at each pace | `output/figures/fig2_learning_path_<iso3c>.png` | `03_learning_paths.R` (Figure 2 block); `plot_learning_path()` | `focus_country` |
| Figure 3: wages of new workers and GDP per capita | `output/figures/fig3_wage_gdp_gains_<iso3c>.png` | `04_wage_gdp_gains.R` (Figure 3 block); `plot_cohort_gains()` | `focus_country`, `figure_pace` |
| Spells | `output/tables/growth_spells.csv` | `02_growth_curve.R` | |
| Growth curves and support | `output/tables/growth_curve.csv`, `growth_curve_support.csv` | `02_growth_curve.R` | One column per pace, plus the mean |
| Learning paths, all countries and regions | `output/tables/learning_paths.csv`, `learning_path_milestones.csv` | `03_learning_paths.R` | 2025-2200 |
| Wage and GDP gains, all countries and regions | `output/tables/wage_gdp_gains.csv`, `long_run_gains.csv` | `04_wage_gdp_gains.R` | 2026-2100 |
| App data | `output/app_data/*.json`, `output/app_data/countries/<iso3c>.json` | `05_export_app_data.R` | See below |
| Figure 4: change in EYS (pre-primary included) against level, pace curves | `output/figures/fig4_schooling_curve.png` | `06_schooling_curve.R` (Figure 4 block); `plot_schooling_curve()` | |
| Schooling spells, curves and support | `output/tables/schooling_spells.csv`, `schooling_curve.csv`, `schooling_curve_support.csv` | `06_schooling_curve.R` | |
| Schooling paths and scenarios, all countries | `output/tables/schooling_paths.csv`, `schooling_scenarios.csv`, `schooling_long_run.csv` | `07_schooling_scenarios.R` | Scenarios: learning, schooling, both; 2026-2100 |
| AFW note, Figure 1 | `output/figures/fig5_afw_starting_point.png` | `08_afw_outputs.R` (Figure 5 block) | |
| AFW note, Figure 2 | `output/figures/fig6_afw_schooling_curve.png` | `08_afw_outputs.R` (Figure 6 block) | |
| AFW note, Figure 3 | `output/figures/fig7_afw_gdp_gains.png` | `08_afw_outputs.R` (Figure 7 block) | `figure_pace` |
| AFW note, Tables 1-2 | `output/tables/afw_summary.csv` | `08_afw_outputs.R`; formatted in `reports/afw_learning_schooling.qmd` | |
| AFW data for sharing | `output/afw_learning_schooling_data.xlsx`; `output/tables/afw_summary.csv`, `afw_paths.csv`, `afw_gains.csv` | `08_afw_outputs.R` | Workbook is a copy of the CSVs, with a "Read me" sheet |
| AFW note | `reports/afw_learning_schooling.docx` | `reports/afw_learning_schooling.qmd` | Render with Quarto after `00_master.R` |

## Toward an app

The export follows the World Bank Atlas pattern used in "Measuring progress"
(repository `sdga2025`). There, R prepares static JSON, and the browser steps
a path along the curve (`getPovertyPath` in
`PovertyRateChangeScroller.svelte`). The same rule drives `learning_path()`
here.

| File | Contents |
|---|---|
| `parameters.json` | Model constants and the list of paces |
| `growth_curve.json` | Support bounds and the curve grid (1-point steps) for each pace and the mean |
| `growth_spells.json` | The scatter points behind the curves |
| `countries.json` | Countries and regions with HLO and EYS, for the selector (`type`: country, region, income or other) |
| `countries/<iso3c>.json` | Country inputs (HLO, EYS, LTGM parameters), past HLO in the HCI+ (2010-2025, `history`), working-age population (years × ages 20-64), and default paths and results by pace. Regions have the same file under their World Bank code (`SSF.json`), plus the countries averaged (`members`) |

These files are enough to rerun the model in the browser when a user
changes the pace, the return to learning or the capital parameters. The
browser needs to port four short functions from `cohort_model.R`:
`learning_path()`, `earnings_gain()`, `simulate_workforce()` and
`gdp_gains()`, including `investment_path()`.

### The explorer prototype (`app/`)

`app/` holds a scrollytelling prototype built on these files: Svelte 5,
Vite and d3, in the style of the Atlas. Its text follows the December 2026
note. Three tabs organize the page:

- **The story** walks through four points: years of school, the pace of
  improvement, workforce turnover and capital adjustment.
- **Dashboard** offers a selector of countries and regions and a choice of
  pace, with downloads of the charts (PNG) and of the test score paths and
  wage and GDP gains for all three paces (CSV).
- **Methodology** describes the data and each step of the model.

- To run it: `cd app`, `npm install`, then `npm run dev`. See
  `app/README.md`.
- `.github/workflows/deploy-app.yml` publishes it to GitHub Pages.
- A Pages site is public even from a private repository, and the app data
  include internal HLO and HCI+ values. Clear publication first.

## Requirements

- Windows 11; R 4.5.1.
- R packages: here, dplyr, tidyr, readr, purrr, ggplot2, ggrepel, scales,
  quantreg, splines (sensitivity only), jsonlite, readxl, haven (EYS extract
  only), writexl, flextable, knitr; Quarto 1.5+ for the AFW note.
- No internet access needed. Runtime about 30 seconds. Storage about 35 MB.

## Code description

| Script | Purpose |
|---|---|
| `00_master.R` | Runs all steps |
| `01_prepare_inputs.R` | Builds country and region inputs, the HLO panel and working-age population from `data/raw/` |
| `02_growth_curve.R` | Three-round spells, support, quantile and mean growth curves, Figure 1 |
| `03_learning_paths.R` | Paths for every country and pace, milestones, Figure 2 |
| `04_wage_gdp_gains.R` | Cohort model for every country and pace, long-run gains, Figure 3 |
| `05_export_app_data.R` | JSON for an interactive tool |
| `06_schooling_curve.R` | Eight-year EYS spells, support, schooling pace curves, Figure 4 |
| `07_schooling_scenarios.R` | EYS paths, cohort gains and the three scenarios for every country and pace, long-run gains |
| `08_afw_outputs.R` | AFW tables, workbook and Figures 5-7 |
| `pull_eys_panel.R` | Not in the master script: extracts `data/raw/eys_panel.csv` from the HCI-Plus repository |
| `compare_curve_forms.R` | Sensitivity, not in the master script: quadratic against B-spline growth curves, with India's paths under each |
| `functions/settings.R` | Paces, focus country, figure pace |
| `functions/cohort_model.R` | Model constants, path rule, cohort and LTGM model |
| `functions/region_inputs.R` | Membership and average inputs of regions and other groups |
| `functions/plot_functions.R` | Figures 1-3 |

## Folder structure

```
learning-gains-analysis
  ├── .here
  ├── README.md
  ├── .github/workflows   GitHub Pages deployment of the app
  ├── app                 explorer prototype (Svelte + Vite)
  │   ├── src
  │   └── scripts
  ├── code
  │   ├── 00_master.R ... 08_afw_outputs.R
  │   └── functions
  ├── reports             AFW note (qmd, docx)
  ├── data
  │   ├── raw        source extracts (committed)
  │   └── inputs     trimmed model inputs
  └── output
      ├── figures
      ├── tables
      └── app_data
          └── countries
```
