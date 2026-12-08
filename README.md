# Learning gains: how fast could learning improve, and what would it be worth?

## Overview

This package traces how a country's test scores could rise if it improved at
a given pace for its level of learning, and what that would add to wages and
GDP per capita. It covers every country with HCI+ data (171 countries) and
exports the inputs and results as JSON for an interactive tool.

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

## Background: why this approach

This package grew out of estimates of the cost of low learning in Latin
America and the Caribbean (LAC), prepared in November 2026. Those estimates
raised test scores at Peru's pace (3.9 HLO points a year on PISA,
2009-2018) until a country reached the 80th percentile of scores for its
income, and then stopped. The approach had two weaknesses. First, the pace
came from a single country. Second, the hard stop is unrealistic:
countries that improve quickly do not stop once they cross a threshold.
This package replaces both with a pace that depends on where a country
starts, and applies it to every country with HCI+ data.

Translating better learning into higher GDP involves four steps, each with
its own delay.

1. **Learning raises earnings, by more where children spend longer in
   school.**
   - The HCI+ links test scores to future earnings through
     learning-adjusted years of school.
   - A 10-point rise in HLO (close to 10 PISA points) raises earnings by
     about 2 percent with 11 expected years of school, and by less where
     fewer children attend or they leave early.
   - The same improvement in school quality is therefore worth more in
     Brazil or China than in Afghanistan or Yemen.
2. **A realistic pace of improvement depends on the starting level.**
   - The data are every period of sustained change: three rounds of the
     same assessment over at least six years, up to 2019 to avoid
     COVID-19 disruptions. That gives 480 periods in 110 countries,
     including declines (Cameroon and Malaysia fell sharply).
   - Countries with lower scores improve faster (Figure 1). The 75th and
     95th percentile curves trace "improving rapidly" and "among the
     fastest observed" at each level, and the median traces typical
     experience.
   - A few cases stand out. Qatar gained 17 points a year on TIMSS
     (2007-2015), starting far below what its income would predict. South
     Africa gained 9.6 (2003-2015), partly because it changed the grade
     tested. Peru's 3.9 points a year is close to the 75th percentile at
     its starting level (3.7).
   - A path is built one year at a time. Each year the score rises by the
     curve's gain for the score reached the year before, so gains start
     fast and slow as learning improves.
   - Above 550 (about the level of Hong Kong SAR, below Korea) too few
     countries have been observed to say what fast progress looks
     like, and the path stops there.
3. **Wages respond only as better-educated cohorts reach the workforce.**
   - In the model, the first improved cohort is 15 in 2026 and starts
     work five years later. Cohorts educated early in the path gain least,
     because scores have risen little by the time they reach 15.
   - Workers already in the labor force are unaffected (general
     equilibrium effects are ignored, as in the HCI+).
   - With working ages 20-64, it takes about 45 years before every worker
     has been educated under the path. In India, improved cohorts are 12
     percent of workers after five cohorts and 44 percent by 2050.
4. **GDP needs physical capital to catch up.**
   - In the long run a 1 percent rise in human capital raises GDP per
     capita by 1 percent, but only once physical capital (a complement in
     production) has adjusted.
   - Capital accumulates gradually, at a speed set mainly by the
     investment rate. The package links the HCI+ to the World Bank
     Long-Term Growth Model (LTGM) to trace this adjustment.

**A worked example: India at the 80th percentile pace** (December 2026
note)

India starts at an HLO of 399 (2017 National Achievement Survey). At the
80th percentile pace its scores would rise by about 100 points over three
decades, reaching the current OECD average (503) around 2056.

| Year | Test score (age 15) | Wages of new workers | GDP per capita |
|---|---|---|---|
| 2035 | 438 | 4% | 0.2% |
| 2040 | 456 | 9% | 0.7% |
| 2050 | 488 | 17% | 2.6% |
| 2060 | 511 | 24% | 5.8% |
| 2080 | 539 | 33% | 15.8% |
| 2100 | 552 | 38% | 25.8% |

Wages and GDP per capita are increases over a path with no improvement in
learning, with capital accumulating as in the LTGM. The full gain of about
38 percent arrives only in the next century, once every worker has been
educated under the path and capital has adjusted. To reproduce the
example, set `pace_quantiles <- c(0.50, 0.80)`, `figure_pace <- "q80"`
and `hlo_ceiling <- 552` (the note's end point) in
`code/functions/settings.R`, and use the B-spline curve of the note
(`curve_formula <- gain ~ splines::bs(level, df = 4)` in
`code/02_growth_curve.R`).

The lesson is that assumptions should be realistic at each step: how fast
reforms raise achievement, how achievement raises wages, and how wages
raise GDP. This is not an argument against reform. It is hard to see how
any country can raise incomes without raising the skills of its
workforce, and young people educated under a reform gain much sooner than
the economy as a whole. But the economy-wide return is collected largely
by the next generation.

## Main results (India, HLO 399 in 2025)

| Pace | HLO 2050 | Reaches OECD average (503) | GDP per capita 2050 | GDP per capita 2060 | Long run |
|---|---|---|---|---|---|
| 50th percentile | 434 | 2184 | 1.0% | 2.2% | 25% |
| 75th percentile | 465 | 2072 | 1.9% | 4.3% | 38% |
| 95th percentile | 523 | 2045 | 4.0% | 8.7% | 38% |

**Caveats**

- At the 50th percentile, the quadratic gain falls to about zero near 550,
  so the typical path levels off around 506 rather than at the ceiling.
- Paths stop at 550, so the long-run gain depends on that end point. Results
  for 2050 and 2060 depend much less on it.
- Countries already at or above 550 (Japan, Korea, Macao SAR, Russia,
  Singapore) show no gain, and Hong Kong SAR (549.9) almost none.
- The curves describe what past improvers achieved, not what a specific
  policy would deliver.

### Checks

- With an 80th percentile pace, `hlo_ceiling <- 552` and the B-spline curve, the code reproduces the earlier India note
  exactly: HLO 488 in 2050, the OECD average in 2056, GDP gains of 2.6%
  (2050) and 5.8% (2060), and 38% in the long run. The earlier analysis is
  in OneDrive, `GGHCE/HCI/Analysis/Learning_Gains_Analysis`.
- A separate base-R implementation that reads only `output/app_data/`
  reproduces the default paths and GDP gains. The differences come from
  JSON rounding: under 0.005 HLO points and under 1e-5 in GDP gains.

## Data availability

| File (`data/raw/`) | Source | Access | Status |
|---|---|---|---|
| `hci_plus_index.csv` | World Bank HCI+ 2026, LHCI-Production (`03_output/hci_plus/hci_plus_index.csv`, October 2026 vintage). Used: `hlo_mf_2025`, `eys_mf_2025`, `eys_pp_mf_2025`, country names, region and income group | 2026 | Internal; public release planned |
| `hlo_test_panel.csv` | World Bank Harmonized Learning Outcomes, 2025 update, by country, assessment and round, assessments kept separate (`hlo_2025_unmerged_numeraire.dta`) | 2026 | Internal |
| `wpp_population_single_age.csv` | UN World Population Prospects 2024, medium variant, single ages 15-70, 2024-2100 (https://population.un.org/wpp/) | 2026 | Public, CC BY 3.0 IGO |
| `ltgm_country_parameters.csv` | World Bank Long-Term Growth Model v5.74, September 2026 (www.worldbank.org/LTGM), "data" sheet: depreciation and labor share (PWT 11.0), capital-output ratio (PIM 2024), investment rate (IMF WEO forecast, 2025-30 average) | 2026 | Public |
| `oecd_members.csv` | OECD member list, 38 countries (https://www.oecd.org/en/about/members-partners.html) | 2026 | Public |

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
| Learning paths, all countries | `output/tables/learning_paths.csv`, `learning_path_milestones.csv` | `03_learning_paths.R` | 2025-2200 |
| Wage and GDP gains, all countries | `output/tables/wage_gdp_gains.csv`, `long_run_gains.csv` | `04_wage_gdp_gains.R` | 2026-2100 |
| App data | `output/app_data/*.json`, `output/app_data/countries/<iso3c>.json` | `05_export_app_data.R` | See below |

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
| `countries.json` | Country list with HLO and EYS, for the selector |
| `countries/<iso3c>.json` | Country inputs (HLO, EYS, LTGM parameters), past HLO in the HCI+ (2010-2025, `history`), working-age population (years × ages 20-64), and default paths and results by pace |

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
- **Country dashboard** offers a country selector and a choice of pace,
  with downloads of the charts (PNG) and of the country's test score paths
  and wage and GDP gains for all three paces (CSV).
- **Methodology** describes the data and each step of the model.

- To run it: `cd app`, `npm install`, then `npm run dev`. See
  `app/README.md`.
- `.github/workflows/deploy-app.yml` publishes it to GitHub Pages.
- A Pages site is public even from a private repository, and the app data
  include internal HLO and HCI+ values. Clear publication first.

## Requirements

- Windows 11; R 4.5.1.
- R packages: here, dplyr, tidyr, readr, purrr, ggplot2, ggrepel, scales,
  quantreg, splines (sensitivity only), jsonlite.
- No internet access needed. Runtime about 30 seconds. Storage about 35 MB.

## Code description

| Script | Purpose |
|---|---|
| `00_master.R` | Runs all steps |
| `01_prepare_inputs.R` | Builds country inputs, the HLO panel and working-age population from `data/raw/` |
| `02_growth_curve.R` | Three-round spells, support, quantile and mean growth curves, Figure 1 |
| `03_learning_paths.R` | Paths for every country and pace, milestones, Figure 2 |
| `04_wage_gdp_gains.R` | Cohort model for every country and pace, long-run gains, Figure 3 |
| `05_export_app_data.R` | JSON for an interactive tool |
| `compare_curve_forms.R` | Sensitivity, not in the master script: quadratic against B-spline growth curves, with India's paths under each |
| `functions/settings.R` | Paces, focus country, figure pace |
| `functions/cohort_model.R` | Model constants, path rule, cohort and LTGM model |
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
  │   ├── 00_master.R ... 05_export_app_data.R
  │   └── functions
  ├── data
  │   ├── raw        source extracts (committed)
  │   └── inputs     trimmed model inputs
  └── output
      ├── figures
      ├── tables
      └── app_data
          └── countries
```
