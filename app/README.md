# Learning gains explorer (prototype)

A scrollytelling page that walks through how better learning raises wages
and GDP per capita, for any country with HCI+ data, or for a region or other
World Bank group as one average country. The design follows the
World Bank Atlas of Sustainable Development Goals ("Measuring progress",
repository `sdga2025`). It uses Svelte 5, Vite and d3, with hand-drawn SVG
charts and no other dependencies.

The text comes from the note "By how much will increasing education quality
increase GDP?" (Stacy and Schady, December 2026). All page text is in
`src/lib/copy.js`.

## Run

Requires Node 20 or later.

```
cd app
npm install
npm run dev       # local server with live reload
npm run build     # static site in app/dist
npm run preview   # serve app/dist
```

`dev` and `build` first copy `../output/app_data` (written by
`code/05_export_app_data.R`) into `public/data`. After rerunning the R code,
rerun `npm run dev` or `npm run build` to pick up the new numbers.

To open a given country, region or tab, add it to the link, for example
`?country=BRA&tab=explore` or `?country=SSF` for Sub-Saharan Africa (tabs: `story`, `explore`, `methodology`).

## Publish to GitHub Pages

`.github/workflows/deploy-app.yml` builds the site and publishes it to
GitHub Pages whenever `app/` or `output/app_data/` change on `main`. You
can also run it by hand from the Actions tab.

One-time setup on GitHub:

1. Push the repository to GitHub.
2. Go to Settings > Pages and set **Source** to **GitHub Actions**.

The site appears at `https://<owner>.github.io/learning-gains-analysis/`.
The build uses relative paths, so it works from any subpath.

**Caution.** A Pages site is public, even when the repository is private.
The only exception is GitHub Enterprise Cloud with private Pages enabled.
The app data include HCI+ 2025 test scores and the HLO assessment panel,
which are internal until the HCI+ is released. Clear publication before
enabling Pages.

## Structure

| Path | Contents |
|---|---|
| `src/App.svelte` | Loads data, holds the selected country and pace, lays out the sections |
| `src/lib/copy.js` | All page text |
| `src/lib/sections/` | Story tab (hero, a text section on years of school, four scroll stories, closing), dashboard (`Explore`) and `Methodology` |
| `src/lib/TabBar.svelte` | Sticky bar with the three tabs |
| `src/lib/download.js` | CSV downloads of the country data and PNG export of the charts |
| `src/lib/charts/` | Spells scatter, path chart (past scores and projections), gains chart, axis |
| `src/lib/Scroller.svelte` | Sticky graphic with scrolling steps |
| `src/lib/context.js` | Values about the selected country used by text and charts |
| `src/lib/theme.js` | Colours, paces and chart series |
| `scripts/copy-data.mjs` | Copies the R outputs into `public/data` |

## Next steps

- Port the model to JavaScript (`learning_path()`, `earnings_gain()`,
  `simulate_workforce()`, `gdp_gains()` in `code/functions/cohort_model.R`)
  so users can change the return to learning or the capital assumptions.
  The country files already hold every input the model needs.
- Add a custom pace slider (any percentile) once the curves are computed in
  the browser.
