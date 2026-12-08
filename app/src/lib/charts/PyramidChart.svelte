<!--
  Workers aged 20-64 in one year, one centred bar per age (width shows
  population; total population, not split by sex). Cohorts educated under
  the learning path are coloured; with showGain, darker means a larger
  earnings gain (later cohorts gain more, as learning keeps improving).
-->
<script>
  import { scaleBand, scaleLinear } from 'd3';
  import { Tween } from 'svelte/motion';
  import { cubicOut } from 'svelte/easing';
  import { COPPER } from '../theme.js';
  import { pct } from '../format.js';

  let { population, results, year, firstCohort = 2026, showGain = false } = $props();

  let w = $state(600);
  let h = $state(400);
  // Narrow screens: no side panel; the share goes in a line at the top.
  let narrow = $derived(w < 560);
  let m = $derived({ top: narrow ? 60 : 40, right: narrow ? 8 : Math.min(220, w * 0.3), bottom: 24, left: 40 });
  let iw = $derived(Math.max(w - m.left - m.right, 120));
  let ih = $derived(Math.max(h - m.top - m.bottom, 120));

  const ageAtTest = 15;
  const entryAge = population.ages[0];

  // One fixed width scale across years, so the shape changes are real.
  let maxPop = $derived(Math.max(...population.values.flat()));
  let x = $derived(scaleLinear().domain([0, maxPop]).range([0, iw]));
  let y = $derived(
    scaleBand()
      .domain([...population.ages].reverse())
      .range([0, ih])
      .paddingInner(0.15)
  );

  let row = $derived(population.values[population.years.indexOf(year)]);
  const widths = new Tween(population.ages.map(() => 0), { duration: 800, easing: cubicOut });
  $effect(() => {
    widths.target = row.map((v) => x(v));
  });

  // Earnings gain of the cohort aged `age` in `year`: the gain of the cohort
  // that started work at entryAge in year - age + entryAge.
  let gainOf = $derived((age) =>
    results.find((r) => r.year === year - age + entryAge)?.entrant_wage_gain ?? 0
  );
  let treated = (age) => year - age + ageAtTest >= firstCohort;
  // Shading is relative to the largest gain among workers in this year.
  let maxGain = $derived(Math.max(...population.ages.map((a) => (treated(a) ? gainOf(a) : 0))));
  let fillOpacity = (age) =>
    !treated(age) ? 1 : showGain ? 0.25 + 0.75 * (gainOf(age) / (maxGain || 1)) : 1;

  let share = $derived(
    row.reduce((s, v, i) => s + (treated(population.ages[i]) ? v : 0), 0) / row.reduce((s, v) => s + v, 0)
  );
  let youngestUntreated = $derived(population.ages.find((a) => !treated(a)));
</script>

<div class="chart" bind:clientWidth={w} bind:clientHeight={h}>
  <svg width={w} height={h} role="img" aria-label="Workers aged 20 to 64 by age in {year}">
    <g transform="translate({m.left},{m.top})">
      <text class="year" x={iw} y="-12" text-anchor="end">{year}</text>
      <text class="axis-title" x="-10" y="-12">Age</text>

      {#each population.ages as age, i (age)}
        <rect
          x={iw / 2 - (widths.current[i] ?? 0) / 2}
          y={y(age)}
          width={widths.current[i] ?? 0}
          height={y.bandwidth()}
          fill={treated(age) ? COPPER : 'var(--grey-light)'}
          fill-opacity={fillOpacity(age)}
          class="bar"
        />
        {#if age % 10 === 0}
          <text class="tick" x="-10" y={y(age) + y.bandwidth() / 2} dy="0.32em" text-anchor="end">{age}</text>
        {/if}
      {/each}

      {#if youngestUntreated !== undefined && youngestUntreated > entryAge}
        <line class="divider" x1="0" x2={iw} y1={y(youngestUntreated) + y.bandwidth() + 1} y2={y(youngestUntreated) + y.bandwidth() + 1} />
      {/if}

      {#if narrow}
        <text class="share-line" x="0" y="-36">{pct(share)} exposed to improved learning</text>
      {:else}
      <g transform="translate({iw + 16},0)">
        <text class="halo share" y={ih * 0.72}>
          <tspan x="0" class="share-value">{pct(share)}</tspan>
          <tspan x="0" dy="1.4em">of workers aged 20-64</tspan>
          <tspan x="0" dy="1.25em">exposed to improved learning</tspan>
        </text>
        <g transform="translate(0,{ih * 0.08})">
          <rect width="14" height="14" fill={COPPER} />
          <text class="key" x="22" y="11">Exposed to improved learning</text>
          <rect y="24" width="14" height="14" fill="var(--grey-light)" />
          <text class="key" x="22" y="35">Not exposed<tspan class="note" x="22" dy="1.2em">(older than 15 in 2026)</tspan></text>
          {#if showGain}
            <text class="key note" y="78">Darker: larger earnings gain</text>
          {/if}
        </g>
      </g>
      {/if}
    </g>
  </svg>
</div>

<style>
  .bar {
    transition: fill 0.4s, fill-opacity 0.4s;
  }
  .year {
    font-size: 28px;
    font-weight: 700;
    fill: var(--navy);
  }
  .axis-title {
    font-size: 13px;
    font-weight: 600;
    fill: var(--text);
    text-anchor: end;
  }
  .tick {
    font-size: 12px;
    fill: var(--grey);
  }
  .divider {
    stroke: var(--text);
    stroke-width: 1;
    stroke-dasharray: 3 3;
  }
  .share {
    font-size: 13px;
    fill: var(--text);
  }
  .share-value {
    font-size: 30px;
    font-weight: 700;
    fill: var(--copper);
  }
  .share-line {
    font-size: 14px;
    font-weight: 700;
    fill: var(--copper);
  }
  .key {
    font-size: 13px;
    fill: var(--text);
  }
  .note {
    fill: var(--grey);
  }
</style>
