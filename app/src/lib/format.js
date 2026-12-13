// Number formatting for text and labels.

const missing = (x) => x === null || x === undefined || Number.isNaN(x);

/** Share as a percentage, e.g. 0.026 -> "2.6%". */
export const pct = (x, digits = 0) => (missing(x) ? 'n/a' : `${(100 * x).toFixed(digits)}%`);

/** Rounded number. */
export const num = (x, digits = 0) => (missing(x) ? 'n/a' : x.toFixed(digits));

/** Text split at spaces into lines of up to `max` characters. */
export function wrapText(text, max) {
  const lines = [''];
  for (const word of text.split(' ')) {
    const line = lines[lines.length - 1];
    if (line && line.length + 1 + word.length > max) lines.push(word);
    else lines[lines.length - 1] = line ? `${line} ${word}` : word;
  }
  return lines;
}
