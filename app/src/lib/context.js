// Values about the selected country that the text and charts need.

import { paceById } from './theme.js';

/**
 * @param {object} country Country file (inputs, path_years, paces).
 * @param {object} core Shared data (parameters, curve, support).
 * @param {string} pace Selected pace id.
 */
export function makeContext(country, core, pace) {
  const inputs = country.inputs;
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

  return {
    iso: inputs.iso3c,
    name: inputs.country,
    hlo: inputs.hlo_2025,
    eys: inputs.eys_total,
    history: country.history ?? [],
    gain10: core.countries.find((c) => c.iso3c === inputs.iso3c)?.earnings_gain_10,
    oecd: core.parameters.oecd_average,
    ceiling: upper,
    frontier: inputs.hlo_2025 >= upper,
    aboveOecd: inputs.hlo_2025 >= core.parameters.oecd_average,
    paceId: pace,
    paceInfo: paceById[pace],
    pace: paceData(pace),
    paces: { q50: paceData('q50'), q75: paceData('q75'), q95: paceData('q95') },
    gainAtStart: { q50: curveRow.q50, q75: curveRow.q75, q95: curveRow.q95 }
  };
}
