// Downloads from the dashboard: the data of the selected country or region as
// CSV and the charts as PNG images.

import { PACES } from './theme.js';
import { track } from './analytics.js';

const SOURCE = [
  'Source: Learning gains explorer (prototype), People Chief Economist Office, World Bank.',
  'Data: HCI+ (2026), Harmonized Learning Outcomes, UN WPP 2024, LTGM v5.74.'
];

function saveBlob(blob, filename) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
  track('data_download', { file_name: filename });
}

/** Rows (objects) to CSV text, with the given columns in order. */
function toCsv(rows, columns) {
  const cell = (v) => {
    if (v === null || v === undefined || Number.isNaN(v)) return '';
    const s = String(v);
    return /[",\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
  };
  return [columns.join(','), ...rows.map((r) => columns.map((c) => cell(r[c])).join(','))].join('\n');
}

const round = (x, digits) => (x === null || x === undefined ? null : +x.toFixed(digits));

/**
 * Test scores: past HCI+ values and the path for each pace, 2025-2100.
 * @param {object} country Country file.
 * @param {object} ctx Context of the selected country.
 */
export function downloadScoresCsv(country, ctx) {
  const base = { iso3c: ctx.iso, country: ctx.name };
  const past = ctx.history
    .filter((d) => d.year < country.path_years[0])
    .map((d) => ({ ...base, year: d.year, series: 'Past (HCI+)', pace_percentile: '', hlo: round(d.hlo, 2) }));
  const paths = PACES.flatMap((p) =>
    country.path_years.map((year, i) => ({
      ...base,
      year,
      series: `${p.name} pace`,
      pace_percentile: parseInt(p.percentile, 10),
      hlo: round(country.paces[p.id].hlo[i], 2)
    }))
  );
  const csv = toCsv([...past, ...paths], ['iso3c', 'country', 'year', 'series', 'pace_percentile', 'hlo']);
  saveBlob(new Blob([csv], { type: 'text/csv;charset=utf-8' }), `test_scores_${ctx.iso}.csv`);
}

/**
 * Wages and GDP per capita over no improvement, for each pace, by year.
 * @param {object} country Country file.
 * @param {object} ctx Context of the selected country.
 */
export function downloadGainsCsv(country, ctx) {
  const keys = ['entrant_wage_gain', 'workforce_gain', 'treated_share', 'gdp_no_capital', 'gdp_capital'];
  const rows = PACES.flatMap((p) => {
    const d = country.paces[p.id];
    return d.results.map((r) => ({
      iso3c: ctx.iso,
      country: ctx.name,
      pace: p.name,
      pace_percentile: parseInt(p.percentile, 10),
      year: r.year,
      ...Object.fromEntries(keys.map((k) => [k, round(r[k], 5)])),
      long_run_gdp_gain: round(d.long_run_gain, 5)
    }));
  });
  const csv = toCsv(rows, ['iso3c', 'country', 'pace', 'pace_percentile', 'year', ...keys, 'long_run_gdp_gain']);
  saveBlob(new Blob([csv], { type: 'text/csv;charset=utf-8' }), `wages_gdp_${ctx.iso}.csv`);
}

// Styles copied onto each element, since page CSS does not travel with an
// SVG drawn into an image.
const STYLE_PROPS = [
  'fill', 'fill-opacity', 'stroke', 'stroke-width', 'stroke-dasharray', 'stroke-opacity',
  'stroke-linecap', 'stroke-linejoin', 'paint-order', 'opacity', 'font-family', 'font-size',
  'font-weight', 'text-anchor', 'dominant-baseline'
];

/**
 * Save a chart as a PNG, with a title above and the source below.
 * @param {SVGSVGElement} svg Chart to save.
 * @param {string} filename File name.
 * @param {string} title Title printed above the chart.
 * @param {string|null} note Extra line below the source (regions and groups).
 */
export async function downloadChartPng(svg, filename, title, note = null) {
  const footer = note ? [...SOURCE, note] : SOURCE;
  const { width, height } = svg.getBoundingClientRect();
  const clone = svg.cloneNode(true);
  const from = [svg, ...svg.querySelectorAll('*')];
  const to = [clone, ...clone.querySelectorAll('*')];
  from.forEach((el, i) => {
    const cs = getComputedStyle(el);
    to[i].setAttribute('style', STYLE_PROPS.map((p) => `${p}:${cs.getPropertyValue(p)}`).join(';'));
  });
  clone.setAttribute('xmlns', 'http://www.w3.org/2000/svg');
  clone.setAttribute('width', width);
  clone.setAttribute('height', height);

  const url = URL.createObjectURL(
    new Blob([new XMLSerializer().serializeToString(clone)], { type: 'image/svg+xml;charset=utf-8' })
  );
  const img = new Image();
  await new Promise((resolve, reject) => {
    img.onload = resolve;
    img.onerror = reject;
    img.src = url;
  });

  const scale = 2;
  const pad = 24;
  const top = 56;
  const bottom = 28 + 16 * footer.length;
  const canvas = document.createElement('canvas');
  canvas.width = (width + 2 * pad) * scale;
  canvas.height = (height + top + bottom) * scale;
  const c = canvas.getContext('2d');
  c.scale(scale, scale);
  c.fillStyle = 'white';
  c.fillRect(0, 0, width + 2 * pad, height + top + bottom);
  c.fillStyle = '#100e2b';
  c.font = '700 18px "Open Sans", system-ui, sans-serif';
  c.fillText(title, pad, 34, width);
  c.drawImage(img, pad, top, width, height);
  c.fillStyle = '#8a969f';
  c.font = '11px "Open Sans", system-ui, sans-serif';
  footer.forEach((line, i) => c.fillText(line, pad, top + height + 24 + 16 * i, width));
  URL.revokeObjectURL(url);

  canvas.toBlob((blob) => saveBlob(blob, filename), 'image/png');
}
