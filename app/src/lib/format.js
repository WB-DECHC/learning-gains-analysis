// Number formatting for text and labels.

const missing = (x) => x === null || x === undefined || Number.isNaN(x);

/** Share as a percentage, e.g. 0.026 -> "2.6%". */
export const pct = (x, digits = 0) => (missing(x) ? 'n/a' : `${(100 * x).toFixed(digits)}%`);

/** Rounded number. */
export const num = (x, digits = 0) => (missing(x) ? 'n/a' : x.toFixed(digits));
