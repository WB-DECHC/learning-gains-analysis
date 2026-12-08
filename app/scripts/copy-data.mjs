// Copies the model outputs written by code/05_export_app_data.R into
// public/data, where the app fetches them.
import { cpSync, existsSync, rmSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const source = resolve(here, '../../output/app_data');
const target = resolve(here, '../public/data');

if (!existsSync(source)) {
  console.error(`No app data at ${source}. Run code/00_master.R first.`);
  process.exit(1);
}
rmSync(target, { recursive: true, force: true });
cpSync(source, target, { recursive: true });
console.log(`Copied app data to ${target}`);
