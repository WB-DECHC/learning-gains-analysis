// All page text, in one place so it can be edited without touching the
// charts. Adapted from the note "By how much will increasing education
// quality increase GDP?" (Brian Stacy and Norbert Schady, December 2026).
// Each function takes the context of the selected country (context.js) and
// returns plain strings or simple HTML (<b>, <em>).

import { pct, num } from './format.js';

const b = (x) => `<b>${x}</b>`;

// How sentences refer to the selection: a country by its name, a region or
// group as its average country. Groups not listed here read "the average
// country in <name>".
const GROUP_TEXT = {
  MEA: 'the average country in the Middle East, North Africa, Afghanistan & Pakistan',
  MNA: 'the average country in the Middle East, North Africa, Afghanistan & Pakistan (excluding high income)',
  TMN: 'the average country in the Middle East, North Africa, Afghanistan & Pakistan (IDA & IBRD)',
  HIC: 'the average high-income country',
  UMC: 'the average upper-middle-income country',
  LMC: 'the average lower-middle-income country',
  LIC: 'the average low-income country',
  MIC: 'the average middle-income country',
  LMY: 'the average low- or middle-income country',
  ARB: 'the average country in the Arab World',
  CSS: 'the average Caribbean small state',
  PSS: 'the average Pacific island small state',
  OSS: 'the average country among other small states',
  SST: 'the average small state',
  EMU: 'the average country in the euro area',
  EUU: 'the average country in the European Union',
  FCS: 'the average country in a fragile or conflict-affected situation',
  HPC: 'the average heavily indebted poor country',
  IBD: 'the average IBRD-only country',
  IBT: 'the average IDA or IBRD country',
  IDA: 'the average IDA country',
  IDB: 'the average IDA blend country',
  IDX: 'the average IDA-only country',
  LDC: 'the average least developed country',
  WLD: 'the average country in the world'
};
export const subject = (ctx) =>
  ctx.isGroup ? (GROUP_TEXT[ctx.iso] ?? `the average country in ${ctx.name}`) : ctx.name;
/** The same, to start a sentence. */
export const Subject = (ctx) => {
  const s = subject(ctx);
  return s[0].toUpperCase() + s.slice(1);
};
// Later in a passage, once the region or group has been named.
const again = (ctx) => (ctx.isGroup ? 'the average country' : ctx.name);

// Shown next to the results of a region or group.
export const groupLabel = (ctx) =>
  `Population-weighted average of ${ctx.members.length} countries with HCI+ data.`;
export const groupNote = (ctx) =>
  `Results describe the average country in this group. Test scores, years of school and the other inputs are averaged over the ${ctx.members.length} countries with HCI+ data, weighted by population. The gains are not the sum of each country's gains.`;

// Hero -----------------------------------------------------------------------

export const hero = {
  eyebrow: 'People Chief Economist Office',
  title: 'How much will improving learning increase earnings & GDP?',
  lede:
    'Many countries have learning outcomes that lag behind comparable countries. ' +
    'These learning deficits imply significant losses in future income. The Human ' +
    'Capital Index Plus (HCI+) quantifies by how much GDP per capita will increase ' +
    'if human capital increases. For modest changes, a 10-point increase in the ' +
    'HCI+ maps onto an increase in future earnings of about 10 percent. Using the ' +
    'HCI+, this page shows how improvements in learning outcomes translate into ' +
    'higher wages and GDP per capita.'
};

export function heroFinding(ctx) {
  if (ctx.frontier) {
    return `Students in ${b(subject(ctx))} already score ${num(ctx.hlo)}, at the edge of what fast improvers have been observed to achieve, so the paths here show no further gain.`;
  }
  const p = ctx.paces.q75;
  const gdp = b(pct(p.at(2060, 'gdp_capital'), 1));
  if (ctx.aboveOecd) {
    return `${b(Subject(ctx))} already sits above the current OECD average. With further improvements, GDP per capita would be ${gdp} higher in 2060.`;
  }
  const reach = p.milestones.year_oecd_average
    ? `its students would reach the current OECD average around ${b(p.milestones.year_oecd_average)}`
    : `its students would approach, but not reach, the current OECD average`;
  return `If ${b(subject(ctx))} improved learning at the pace seen for the top improving countries, ${reach}, and GDP per capita would be ${gdp} higher in 2060.`;
}

// Story 2: a realistic pace of improvement (point 2) ---------------------------

export function story2(ctx) {
  const g = ctx.gainAtStart;
  const last = ctx.frontier
    ? `${b(Subject(ctx))} starts at ${num(ctx.hlo)}, beyond the range where enough countries have been observed to say what fast progress looks like.`
    : `${b(Subject(ctx))} starts at ${b(num(ctx.hlo))}. At that level, typical improvement is ${num(g.q50, 1)} points a year, rapid improvement ${b(num(g.q75, 1))} and the fastest ${num(g.q95, 1)}.`;
  return {
    eyebrow: 'Second',
    title: 'How fast can learning realistically improve?',
    steps: [
      'Learning cannot improve overnight. For example, the Democratic Republic of Congo will not match learning levels in Japan over a short period. So what is a realistic rate of improvement from one year to the next?',
      `Each dot is a ${b('sustained change in learning')} in one country. To be included, a country must have three rounds of the same international or regional test (such as PISA or TIMSS) over at least six years. There are 480 such periods in 110 countries.`,
      `For example, ${b('Peru')} improved learning at a rate of about 4 points a year. The state of Ceará in Northeast Brazil improved learning even faster over a decade (approximately 10 points per year), through performance-based financing and technical assistance to schools.`,
      `Countries have seen a range of outcomes, and not every country improved. ${b('Cameroon')} and ${b('Malaysia')} saw large declines. A few improved much faster than Peru: ${b('Qatar')}, starting far below what its income would predict, and ${b('South Africa')}, although the grade tested also changed.`,
      `Improvements may be faster at low levels of learning compared to a country already close to the frontier. The lines show the pace at each level: ${b('typical')} (the median), ${b('rapid')} (75th percentile) and ${b('among the fastest')} (95th percentile) of the changes observed.`,
      last
    ]
  };
}

// Story 3: the learning path (India illustration in the note) -------------------

// Opening step: where the country has come from, using the HCI+ series.
function pastText(ctx) {
  const first = ctx.history[0];
  const now = `${b(num(ctx.hlo))} in 2025`;
  if (!first || first.year >= 2025) {
    return `${b(Subject(ctx))} starts at a harmonized test score of ${now}, from the HCI+.`;
  }
  const rate = (ctx.hlo - first.hlo) / (2025 - first.year);
  const change = Math.abs(rate) < 0.1
    ? 'little change'
    : `${rate > 0 ? 'a gain' : 'a fall'} of about ${num(Math.abs(rate), 1)} points a year`;
  return `The solid line is the historic trajectory for ${subject(ctx)}. On the harmonized international test scale used by the HCI+, ${ctx.isGroup ? 'it' : b(ctx.name)} scored ${num(first.hlo)} in ${first.year} and ${now}, ${change}. Note that score changes in some cases can reflect a change of test program.`;
}

export function story3(ctx) {
  const p = ctx.paces;
  const oecdText = (id) => {
    const y = p[id].milestones.year_oecd_average;
    if (ctx.aboveOecd) return 'already above the current OECD average';
    return y ? `reaching the current OECD average (${num(ctx.oecd)}) around ${b(y)}` : 'still short of the current OECD average in 2200';
  };
  if (ctx.frontier) {
    return {
      eyebrow: 'A path',
      title: `A learning path for ${subject(ctx)}`,
      steps: [
        `${b(Subject(ctx))} scores ${num(ctx.hlo)} in 2025, among the highest in the world.`,
        `Beyond a score of ${num(ctx.ceiling)}, too few countries have been observed to say what fast progress looks like, so the paths here stay flat. Choose another country to see a path.`
      ]
    };
  }
  return {
    eyebrow: 'A path',
    title: `A learning path for ${subject(ctx)}`,
    steps: [
      pastText(ctx),
      `The path is built one year at a time: each year, the score rises by the gain observed at the score reached the year before. Gains start fast and slow as learning improves. At the ${b('typical')} pace, ${again(ctx)} would score ${num(p.q50.milestones.hlo_2050)} in 2050.`,
      `At a ${b('rapid')} pace, ${again(ctx)} would score ${b(num(p.q75.milestones.hlo_2050))} in 2050, ${oecdText('q75')}.`,
      `${b('Among the fastest')}, it would score ${num(p.q95.milestones.hlo_2050)} in 2050, ${oecdText('q95')}. This is a very ambitious path: only one in twenty of the changes observed was faster.`,
      `Beyond a score of ${b(num(ctx.ceiling))}, about the level of Hong Kong SAR today, too few countries have been observed to say what fast progress looks like, so the paths stop there. The Methodology tab explains this limit.`
    ]
  };
}

// Story 4: wages respond slowly (point 3) ---------------------------------------

export function story4(ctx) {
  const p = ctx.pace;
  const pace = `${ctx.paceInfo.name.toLowerCase()} pace`;
  return {
    eyebrow: 'Wages',
    title: 'Wages rise as better-educated cohorts start work',
    lede: 'As test scores improve, so will earnings for new workers.',
    finding:
      'The wage gains that come from improved learning in school also depend on the number of years children spend in school. Each additional learning-adjusted year of school is assumed to raise earnings by 12 percent.',
    steps: [
      `The effects on wages will not materialize instantaneously. Students who learn more start work years later: in this model, the first improved cohort is 15 in 2026 and starts work about ${b('five years after the reform')}.`,
      `At the ${pace}, workers starting work in 2050 would earn ${b(pct(p.at(2050, 'entrant_wage_gain')))} more than without the improvement, and those starting in 2060, ${b(pct(p.at(2060, 'entrant_wage_gain')))} more.`
    ]
  };
}

// Story 5: GDP per capita lags behind the wages of new workers ------------------

export function story5(ctx) {
  const p = ctx.pace;
  const share = (year) => b(pct(ctx.exposedShare(year)));
  const exposure = [
    `GDP per capita depends on the earnings of all workers, not only new ones. Workers already in the labor force are not affected (ignoring general equilibrium effects, as the HCI+ does). With working lives from 20 to 64, it takes about 45 years before all current workers are replaced by more highly skilled workers.`,
    `Improved cohorts make up ${share(2050)} of workers aged 20-64 in 2050, and the earliest of them gained least, because learning had improved only a little by the time they finished school.`,
    `By 2060, improved cohorts make up ${share(2060)} of workers.`,
    `By 2070, the share reaches ${share(2070)}. Only workers aged 60 and over finished school before the reform began.`,
    `From 2075, ${b('every worker')} aged 20-64 has been educated under the path, nearly 50 years after the reform began.`
  ];
  const base = { eyebrow: 'GDP per capita', title: 'GDP per capita lags behind the wages of new workers' };
  if (ctx.frontier) {
    return {
      ...base,
      steps: [
        ...exposure,
        `${b(Subject(ctx))} already scores at the level of top performers globally, so the paths here show no gain in wages or GDP per capita.`
      ]
    };
  }
  const wage = p.at(2050, 'entrant_wage_gain');
  const lag = ctx.lagYear(wage);
  return {
    ...base,
    steps: [
      ...exposure,
      `So in 2050, while new workers earn ${b(pct(wage))} more, average earnings across all workers aged 20-64 rise by only ${b(pct(p.at(2050, 'workforce_gain'), 1))}.`,
      `GDP per capita rises by less still, ${b(pct(p.at(2050, 'gdp_capital'), 1))} in 2050. Earnings are about ${pct(ctx.laborShare)} of national income in ${again(ctx)}, and physical capital adjusts only gradually to a more skilled workforce.`,
      lag
        ? `GDP per capita reaches the ${pct(wage)} gain of 2050's new workers only around ${b(lag)}, a lag of about ${b(`${Math.round((lag - 2050) / 5) * 5} years`)}.`
        : `GDP per capita does not reach the ${pct(wage)} gain of 2050's new workers before 2100.`,
      `The gap closes only once scores reach 550, every worker has been exposed and capital has adjusted. The full gain is about ${b(pct(p.long_run_gain))}, the same at every pace: a faster pace brings it sooner.`
    ]
  };
}

// Explore, assumptions, closing and data ------------------------------------------

export const explore = {
  eyebrow: 'Explore',
  title: 'Choose a country or region, and a pace',
  intro:
    'The paths and gains are computed for every country with HCI+ data, and for regions, income groups and other country groups. Change the selection or the pace of improvement to see how the results move.'
};

export const assumptions = {
  title: 'The simulation choices',
  items: [
    ['Pace of improvement', 'Each year, test scores rise by the typical, rapid or fastest change observed among countries at the same level of learning.'],
    ['Starting point', 'Harmonized test scores in the HCI+ (2025). The first cohort to benefit is aged 15 in 2026.'],
    ['Ceiling', 'Scores stop rising at 550, close to the highest level observed in enough countries to say what fast progress looks like.'],
    ['Return to learning', 'Earnings rise by 12 percent for each additional learning-adjusted year of school, as in the HCI+.'],
    ['Years of school', 'Held at their 2025 level, so all gains come from learning.'],
    ['Workers', 'Ages 20 to 64, from the UN World Population Prospects 2024.'],
    ['Capital', 'Physical capital accumulates gradually, following the World Bank Long-Term Growth Model.']
  ]
};

export const closing = {
  title: 'Explore the data and methodology',
  paragraphs: []
};

export const methodology = {
  title: 'Methodology',
  intro:
    'The simulations follow four steps: measure how fast learning has improved at each level, build a learning path for each country, translate the path into earnings, and translate earnings into GDP per capita as physical capital adjusts.',
  sections: [
    [
      'Test scores',
      'Test scores are Harmonized Learning Outcomes (HLO), which put international and regional assessments on a common scale (400 is the low international benchmark, 625 advanced). Scores for 2010 to 2025 come from the HCI+ (2026).'
    ],
    [
      'Regions and country groups',
      'A region is treated as one average country, as in the HCI+. Its test score, expected years of school and capital parameters are averages over its countries with HCI+ data, weighted by total population in 2023. Its workforce by age is the sum over the same countries. The model then runs on these inputs as it does for a country. The results describe the average country, not the sum of each country\'s gains, and large countries weigh heavily: India holds 88 percent of the weight in South Asia.',
      'The seven regions follow the current World Bank classification, which places Afghanistan and Pakistan with the Middle East and North Africa. Income groups follow the classification in the HCI+. Other groups, such as fragile and conflict affected situations, follow the World Bank list of country groups.',
      'Many countries have no test score before 2020, China among them. Past scores of a region are therefore shown only for years in which countries with a score hold at least 95 percent of its population.'
    ],
    [
      'How fast learning improves',
      'A change in learning is measured within the same assessment (PISA, TIMSS, PIRLS, LLECE, PASEC, SACMEQ or PILNA) over three consecutive rounds spanning at least six years, up to 2019 to avoid the disruption of COVID-19 school closures. This gives 480 periods in 110 countries, with starting scores from about 330 to 550.',
      'The paces are quantile regressions of the annual change in scores on the starting score, at the 50th (typical), 75th (rapid) and 95th (among the fastest) percentiles, following Mahler and others (2026). The starting score enters as a quadratic, so the pace can slow smoothly as learning improves, without spikes at the ends of the data.'
    ],
    [
      'Learning paths',
      'Each path starts from the 2025 score. Each year, the score rises by the gain observed at the score reached the year before. Below the lowest starting score observed, the gain is held at its value there. Scores stop rising at 550, close to the highest level observed in enough countries to say what fast progress looks like. Past scores are shown for context and do not enter the projections.'
    ],
    [
      'Why scores stop at 550',
      'The paces can only be estimated where enough countries have been observed. The growth curves use starting scores observed in at least 10 countries, which run from about 330 to 552. Above that range, too few countries have sustained test records to say how fast top performers can still improve, and extending the curves would mean extrapolating beyond the data. Paths therefore stop rising at 550, a round number at the top of that range and about the level of Hong Kong SAR today. Only a handful of education systems score higher (Japan, Korea, Macao SAR, Russia and Singapore), and the paths show no further gain for them.',
      'The limit matters mainly for the long run. Results for 2050 and 2060 depend less on it, because at the typical and rapid paces most countries are still well below 550 by then. The long-run gain, by contrast, rises with the end point: a higher limit would raise it for every country now below 550.'
    ],
    [
      'Earnings',
      'The first cohort to benefit is aged 15 in 2026; each later cohort carries the score reached in the year it turns 15. A cohort\'s earnings rise by exp(0.12 × <em>S</em> × Δ<em>HLO</em> / 625) − 1, where 0.12 is the HCI+ return to an additional learning-adjusted year of school, <em>S</em> is expected years of school (pre-primary included) and Δ<em>HLO</em> the gain in test scores. Years of school are held at their 2025 level, so all gains come from learning.'
    ],
    [
      'Workers',
      'Cohorts start work at 20 and retire at 65. The earnings gain of the workforce averages the gains of workers aged 20 to 64, weighted by population from the UN World Population Prospects 2024. Workers already in the labor force are not affected, and general equilibrium effects on wages are ignored, as in the HCI+.'
    ],
    [
      'GDP per capita',
      'GDP follows the World Bank Long-Term Growth Model with human capital (LTGM-HC, v5.74). Relative to no improvement, output is <em>k</em><sup>1−α</sup>(1 + <em>w</em>)<sup>α</sup>, where <em>w</em> is the workforce earnings gain, α the labor share (bounded between 0.45 and 0.70) and <em>k</em> physical capital relative to no improvement. Without a capital response, <em>k</em> stays at 1. With it, capital grows with investment, net of depreciation. Gaps in the LTGM parameters (21 countries) are filled with the income-group average.',
      'The long-run gain is the level GDP per capita approaches once scores reach 550, every worker has been educated at that level and capital has adjusted. It is the same at every pace, since all three paces keep rising until 550 (the typical pace very slowly at high scores). The pace determines how soon the gain arrives.'
    ]
  ],
  note: 'Prototype. People Chief Economist Office, World Bank. Figures are preliminary.'
};
