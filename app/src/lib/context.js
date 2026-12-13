// Values about the selected country or region that the text and charts need.
// A region or other group holds the same inputs as a country (averages over
// its countries), so everything below applies to both.

import { paceById } from './theme.js';

/**
 * @param {object} country Country file (inputs, path_years, paces).
 * @param {object} core Shared data (parameters, curve, support).
 * @param {string} pace Selected pace id.
 */
export function makeContext(country, core, pace) {
  const inputs = country.inputs;
  const { type } = core.countries.find((c) => c.iso3c === inputs.iso3c);
  const { lower } = core.support;
  // Scores stop rising at the ceiling (550 by default, code/functions/settings.R).
  const upper = core.parameters.hlo_ceiling;

  const paceData = (id) => {
    const d = country.paces[id];
    const at = (year, key) => d.results.find((r) => r.year === year)?.[key];
    const hloAt = (year) => d.hlo[country.path_years.indexOf(year)];
    return { ...d, at, hloAt };
  };

  // Annual gain on each curve at the country's starting level (held at the
  // lower bound below the curve's support, as in the model).
  const level = Math.round(Math.min(Math.max(inputs.hlo_2025, lower), upper));
  const curveRow = core.curve.reduce((best, r) =>
    Math.abs(r.level - level) < Math.abs(best.level - level) ? r : best
  );

  // Share of workers aged 20-64 who were 15 or younger in the first reform
  // year (2026), as in the age chart.
  const exposedShare = (year) => {
    const row = country.population.values[country.population.years.indexOf(year)];
    if (!row) return null;
    const total = row.reduce((s, v) => s + v, 0);
    const exposed = row.reduce(
      (s, v, i) => s + (year - country.population.ages[i] + 15 >= 2026 ? v : 0),
      0
    );
    return exposed / total;
  };

  return {
    iso: inputs.iso3c,
    laborShare: inputs.labor_share,
    exposedShare,
    name: inputs.country,
    type,
    isGroup: type !== 'country',
    // Names of the countries a region or group averages over.
    members: country.members ?? [],
    hlo: inputs.hlo_2025,
    eys: inputs.eys_total,
    history: country.history ?? [],
    oecd: core.parameters.oecd_average,
    ceiling: upper,
    frontier: inputs.hlo_2025 >= upper,
    aboveOecd: inputs.hlo_2025 >= core.parameters.oecd_average,
    paceId: pace,
    paceInfo: paceById[pace],
    pace: paceData(pace),
    // First year GDP per capita (capital adjusting) reaches a given gain.
    lagYear: (gain) => paceData(pace).results.find((r) => r.gdp_capital >= gain)?.year ?? null,
    paces: { q50: paceData('q50'), q75: paceData('q75'), q95: paceData('q95') },
    gainAtStart: { q50: curveRow.q50, q75: curveRow.q75, q95: curveRow.q95 }
  };
}
