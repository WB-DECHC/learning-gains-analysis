// Loads the JSON written by code/05_export_app_data.R (copied to
// public/data by scripts/copy-data.mjs).

const base = `${import.meta.env.BASE_URL}data/`;

async function getJSON(path) {
  const response = await fetch(base + path);
  if (!response.ok) throw new Error(`Could not load ${path}`);
  return response.json();
}

/** Files shared by all countries. */
export async function loadCore() {
  const [parameters, growth, spells, countries] = await Promise.all([
    getJSON('parameters.json'),
    getJSON('growth_curve.json'),
    getJSON('growth_spells.json'),
    getJSON('countries.json')
  ]);
  countries.sort((a, b) => a.country.localeCompare(b.country));
  return { parameters, curve: growth.curve, support: growth.support, spells, countries };
}

const cache = new Map();

/** One country's or region's inputs and results, cached after the first request. */
export function loadCountry(iso) {
  if (!cache.has(iso)) cache.set(iso, getJSON(`countries/${iso}.json`));
  return cache.get(iso);
}
