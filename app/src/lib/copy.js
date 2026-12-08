// All page text, in one place so it can be edited without touching the
// charts. Adapted from the note "By how much will increasing education
// quality increase GDP?" (Brian Stacy and Norbert Schady, December 2026).
// Each function takes the context of the selected country (context.js) and
// returns plain strings or simple HTML (<b>, <em>).

import { pct, num } from './format.js';

const b = (x) => `<b>${x}</b>`;

// Hero -----------------------------------------------------------------------

export const hero = {
  eyebrow: 'Human Capital Project',
  title: 'By how much will better learning raise GDP?',
  lede:
    'The Human Capital Index Plus (HCI+) quantifies by how much GDP per capita ' +
    'will increase if human capital increases. For modest changes, a 10-point ' +
    'increase in the HCI+ maps onto an increase in future earnings of about 10 ' +
    'percent and, in the long term, a similar increase in GDP per capita. But ' +
    'the gains take time to arrive. This page shows how long, for any country ' +
    'with HCI+ data.'
};

export function heroFinding(ctx) {
  if (ctx.frontier) {
    return `Students in ${b(ctx.name)} already score ${num(ctx.hlo)}, at the edge of what fast improvers have been observed to achieve, so the paths here show no further gain.`;
  }
  const p = ctx.paces.q75;
  const reach = ctx.aboveOecd
    ? `its students already score above the current OECD average`
    : p.milestones.year_oecd_average
      ? `its students would reach the current OECD average around ${b(p.milestones.year_oecd_average)}`
      : `its students would approach, but not reach, the current OECD average`;
  return `If ${b(ctx.name)} improved learning at a rapid pace, ${reach}, and GDP per capita would be ${b(pct(p.at(2060, 'gdp_capital'), 1))} higher in 2060.`;
}

// Story 1: the payoff depends on years of school (point 1), text only --------

export function story1(ctx) {
  return {
    eyebrow: 'First',
    title: 'The payoff from better learning depends on how long children stay in school',
    paragraphs: [
      `What matters here is the effect of changing one component of the HCI+, learning, or, if you prefer, the cost of poor learning outcomes: the learning crisis. Raising harmonized test scores by 10 points (close to raising a country's PISA scores by 10 points) increases future earnings, but by how much depends on ${b('expected years of schooling')}. If very few people go to school, or go for only a few years, the increase in earnings of the average person will be a lot lower than if everyone attends school for 12 years. The effect of increasing school quality by 10 points will be a lot larger in, say, Brazil or China than in Afghanistan. In ${b(ctx.name)}, with ${num(ctx.eys, 1)} expected years of school, a 10-point increase in test scores raises earnings by ${b(pct(ctx.gain10, 1))}.`
    ]
  };
}

// Story 2: a realistic pace of improvement (point 2) ---------------------------

export function story2(ctx) {
  const g = ctx.gainAtStart;
  const last = ctx.frontier
    ? `${b(ctx.name)} starts at ${num(ctx.hlo)}, beyond the range where enough countries have been observed to say what fast progress looks like.`
    : `${b(ctx.name)} starts at ${b(num(ctx.hlo))}. At that level, typical improvement is ${num(g.q50, 1)} points a year, rapid improvement ${b(num(g.q75, 1))} and the fastest ${num(g.q95, 1)}.`;
  return {
    eyebrow: 'Second',
    title: 'How fast can learning realistically improve?',
    steps: [
      'To come up with numbers, you have to assume how quickly a country can improve its education system. The Democratic Republic of Congo will not match learning levels in Japan overnight. So what is a realistic rate of improvement from one year to the next?',
      `Each dot is a ${b('sustained change in learning')} in one country: three rounds of the same international or regional test (such as PISA or TIMSS) over at least six years, up to 2019. There are 480 such periods in 110 countries.`,
      `Earlier estimates for Latin America took the country in the region that improved most quickly over a sustained period, ${b('Peru')}, at about 4 points a year, as the maximum achievable. (The state of Ceará in Northeast Brazil improved learning even faster over a decade, through performance-based financing and technical assistance to schools.)`,
      `Not every country improved. ${b('Cameroon')} and ${b('Malaysia')} saw very large declines. A few improved much faster than Peru: ${b('Qatar')}, starting far below what its income would predict, and ${b('South Africa')}, where the grade tested also changed.`,
      `Improvements are a lot easier at low levels of learning than when a country is trying to excel and move to the frontier. The lines show the pace at each level: ${b('typical')} (the median), ${b('rapid')} (75th percentile) and ${b('among the fastest')} (95th percentile) of the changes observed.`,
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
    return `${b(ctx.name)} starts at a harmonized test score of ${now}, from the HCI+.`;
  }
  const rate = (ctx.hlo - first.hlo) / (2025 - first.year);
  const change = Math.abs(rate) < 0.1
    ? 'little change'
    : `${rate > 0 ? 'a gain' : 'a fall'} of about ${num(Math.abs(rate), 1)} points a year`;
  return `The solid line is the past. In the HCI+, ${b(ctx.name)} scored ${num(first.hlo)} in ${first.year} and ${now}, ${change}. Past scores come from whichever tests the country took, so part of a change can reflect a change of test.`;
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
      title: `A learning path for ${ctx.name}`,
      steps: [
        `${b(ctx.name)} scores ${num(ctx.hlo)} in 2025, among the highest in the world.`,
        `Beyond a score of ${num(ctx.ceiling)}, too few countries have been observed to say what fast progress looks like, so the paths here stay flat. Choose another country to see a path.`
      ]
    };
  }
  return {
    eyebrow: 'A path',
    title: `A learning path for ${ctx.name}`,
    steps: [
      pastText(ctx),
      `The path is built one year at a time: each year, the score rises by the gain observed at the score reached the year before. Gains start fast and slow as learning improves. At the ${b('typical')} pace, ${ctx.name} would score ${num(p.q50.milestones.hlo_2050)} in 2050.`,
      `At a ${b('rapid')} pace, ${ctx.name} would score ${b(num(p.q75.milestones.hlo_2050))} in 2050, ${oecdText('q75')}.`,
      `${b('Among the fastest')}, it would score ${num(p.q95.milestones.hlo_2050)} in 2050, ${oecdText('q95')}. This is a very ambitious path: only one in twenty of the changes observed was faster.`,
      `Beyond a score of ${b(num(ctx.ceiling))}, about the level of Hong Kong SAR today, too few countries have been observed to say what fast progress looks like, so the paths stop there.`
    ]
  };
}

// Story 4: wages respond slowly (point 3) ---------------------------------------

export function story4(ctx) {
  const p = ctx.pace;
  const pace = `${ctx.paceInfo.name.toLowerCase()} pace`;
  return {
    eyebrow: 'Third',
    title: 'Wages rise only as better-educated cohorts start work',
    steps: [
      `The effects on wages will not materialize instantaneously. Students who learn more start work years later: in this model, the first improved cohort is 15 in 2026 and starts work about ${b('five years after the reform')}.`,
      `At the ${pace}, workers starting work in 2050 would earn ${b(pct(p.at(2050, 'entrant_wage_gain')))} more than without the improvement, and those starting in 2060, ${b(pct(p.at(2060, 'entrant_wage_gain')))} more.`,
      'Workers already in the labor force are not affected (ignoring general equilibrium effects, as the HCI+ does). With working lives from 20 to 64, it takes about 45 years before all current workers are replaced by more highly skilled workers.',
      `Improved cohorts make up ${b(pct(p.at(2050, 'treated_share')))} of workers aged 20-64 in 2050, and the earliest of them gained least, because learning had improved only a little by the time they finished school.`
    ]
  };
}

// Story 5: capital adjusts gradually (point 4) ----------------------------------

export function story5(ctx) {
  const p = ctx.pace;
  return {
    eyebrow: 'Fourth',
    title: 'GDP needs physical capital to catch up',
    steps: [
      `For higher earnings to become higher GDP per capita, physical capital also has to adjust. Without that response, GDP per capita in ${ctx.name} would be only ${b(pct(p.at(2050, 'gdp_no_capital'), 1))} higher in 2050.`,
      `Physical and human capital are complements in production, but capital adjusts gradually, at a pace that depends mainly on the investment rate. Here the HCI+ is married to the World Bank's ${b('Long-Term Growth Model')} (LTGM).`,
      `GDP per capita would be ${b(pct(p.at(2050, 'gdp_capital'), 1))} higher in 2050 and ${b(pct(p.at(2060, 'gdp_capital'), 1))} higher in 2060. The full gain of about ${b(pct(p.long_run_gain))} arrives only in the next century, once every worker has been educated under the path and capital has adjusted.`
    ]
  };
}

// Explore, assumptions, closing and data ------------------------------------------

export const explore = {
  eyebrow: 'Explore',
  title: 'Choose a country and a pace',
  intro:
    'The paths and gains are computed for every country with HCI+ data. Change the country or the pace of improvement to see how the results move.'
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
  title: 'Be realistic, and start early',
  paragraphs: [
    'The upshot is that we need to be realistic in the assumptions we make about how reforms increase achievement, how higher achievement increases wages, and how the increase in wages raises GDP per capita.',
    'This is not to say that countries should not embark on the reforms needed. It is hard to see how any country will be able to compete and raise aggregate income without gradually increasing the skills of its workforce. And for the young people who are the focus of much of the attention of policymakers, the benefits will materialize much more quickly.'
  ]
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
      'How fast learning improves',
      'A change in learning is measured within the same assessment (PISA, TIMSS, PIRLS, LLECE, PASEC, SACMEQ or PILNA) over three consecutive rounds spanning at least six years, up to 2019 to avoid the disruption of COVID-19 school closures. This gives 480 periods in 110 countries, with starting scores from about 330 to 550.',
      'The paces are quantile regressions of the annual change in scores on the starting score, at the 50th (typical), 75th (rapid) and 95th (among the fastest) percentiles, following Mahler and others (2026). The starting score enters as a quadratic, so the pace can slow smoothly as learning improves, without spikes at the ends of the data.'
    ],
    [
      'Learning paths',
      'Each path starts from the 2025 score. Each year, the score rises by the gain observed at the score reached the year before. Below the lowest starting score observed, the gain is held at its value there. Scores stop rising at 550, close to the highest level observed in enough countries to say what fast progress looks like. Past scores are shown for context and do not enter the projections.'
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
      'GDP follows the World Bank Long-Term Growth Model with human capital (LTGM-HC, v5.74). Relative to no improvement, output is <em>k</em><sup>1−β</sup>(1 + <em>w</em>)<sup>β</sup>, where <em>w</em> is the workforce earnings gain, β the labor share (bounded between 0.45 and 0.70) and <em>k</em> physical capital relative to no improvement. Without a capital response, <em>k</em> stays at 1. With it, capital grows with investment, a share of GDP that converges from its recent level toward 22 percent, net of depreciation. Gaps in the LTGM parameters (21 countries) are filled with the income-group average.',
      'The long-run gain is the level GDP per capita approaches once every worker has been educated under the path and capital has adjusted; it arrives only in the next century.'
    ],
    [
      'What the results do and do not show',
      'The paths describe what countries at the same level of learning have achieved, not what a specific policy would deliver. Long-run gains depend on the ceiling of 550; results for 2050 and 2060 are less sensitive to it. Countries already above the ceiling show no gain.'
    ]
  ],
  note: 'Prototype. Human Capital Project, World Bank. Figures are preliminary. Code and data: learning-gains-analysis repository.'
};
