// Colours, paces and chart series shared across the app.

export const NAVY = '#002244';
export const COPPER = '#C46A2B';
export const TEXT = '#100e2b';
export const GREY = '#8a969f';
export const GREY_LIGHT = '#ced4de';

// Paces of improvement: quantiles of the annual change in test scores at
// each level of learning (see code/02_growth_curve.R).
export const PACES = [
  { id: 'q50', name: 'Typical', percentile: '50th percentile', color: '#8FA9C4' },
  { id: 'q75', name: 'Rapid', percentile: '75th percentile', color: '#3E6590' },
  { id: 'q95', name: 'Among the fastest', percentile: '95th percentile', color: NAVY }
];
export const paceById = Object.fromEntries(PACES.map((p) => [p.id, p]));

// Series of the wage and GDP chart (columns of the country results).
export const SERIES = {
  entrant_wage_gain: { label: 'Wages of new workers', color: COPPER, dash: null },
  workforce_gain: { label: 'Average wages, all workers', color: '#E3A97E', dash: null },
  treated_share: { label: 'Workers educated under the path', color: GREY, dash: '2 5' },
  gdp_no_capital: { label: 'GDP per capita, no capital response', color: NAVY, dash: '7 5' },
  gdp_capital: { label: 'GDP per capita, capital adjusts', color: NAVY, dash: null }
};

/**
 * Push apart labels that are too close vertically.
 * @param {{y: number}[]} items Labels with a pixel position.
 * @param {number} gap Minimum distance between labels.
 * @returns Items with adjusted y, sorted top to bottom.
 */
export function dodge(items, gap) {
  const sorted = [...items].sort((a, b) => a.y - b.y);
  for (let i = 1; i < sorted.length; i++) {
    if (sorted[i].y - sorted[i - 1].y < gap) sorted[i].y = sorted[i - 1].y + gap;
  }
  return sorted;
}
