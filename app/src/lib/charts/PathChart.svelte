<!--
  A country's test scores: the past in the HCI+ (solid) and the paths to
  2100 along each pace (dashed, over the shaded projection area).
-->
<script>
  import { scaleLinear, line } from 'd3';
  import { fade, draw } from 'svelte/transition';
  import Axis from './Axis.svelte';
  import { PACES, COPPER, dodge } from '../theme.js';

  let {
    years,
    paces,
    start,
    history = [],
    visible = ['q50', 'q75', 'q95'],
    emphasize = null,
    oecd = null,
    ceiling = null,
    lastYear = 2100
  } = $props();

  let w = $state(600);
  let h = $state(400);
  let m = $derived({ top: 56, right: Math.min(150, w * 0.25), bottom: 48, left: 56 });
  let iw = $derived(Math.max(w - m.left - m.right, 120));
  let ih = $derived(Math.max(h - m.top - m.bottom, 120));

  let n = $derived(years.indexOf(lastYear) + 1);
  let past = $derived(history.filter((d) => d.year < years[0]));
  let firstYear = $derived(past.length ? past[0].year : years[0]);
  let low = $derived(Math.min(start, oecd ?? start, ...past.map((d) => d.hlo)));
  let yMin = $derived(Math.floor(low / 25) * 25 - 10);
  let x = $derived(scaleLinear().domain([firstYear, lastYear]).range([0, iw]));
  let ticks = $derived([2010, 2025, 2050, 2075, 2100].filter((t) => t >= firstYear));
  let pastPath = $derived(
    line()
      .x((d) => x(d.year))
      .y((d) => y(d.hlo))([...past, { year: years[0], hlo: start }])
  );
  let y = $derived(scaleLinear().domain([yMin, 575]).range([ih, 0]));

  let shown = $derived(PACES.filter((p) => visible.includes(p.id)));
  const pathFor = (values, xs, ys) =>
    line()
      .x((d, i) => xs(years[i]))
      .y((d) => ys(d))(values.slice(0, n));

  let endLabels = $derived(
    dodge(
      shown.map((p) => ({ ...p, value: paces[p.id].hlo[n - 1], y: y(paces[p.id].hlo[n - 1]) })),
      34
    )
  );
  let opacity = (id) => (emphasize && emphasize !== id ? 0.3 : 1);
</script>

<div class="chart" bind:clientWidth={w} bind:clientHeight={h}>
  <svg width={w} height={h} role="img" aria-label="Test score paths to 2100">
    <g transform="translate({m.left},{m.top})">
      <g transform="translate(0,{ih})">
        <Axis scale={x} tickValues={ticks} format={(d) => String(d)} />
      </g>
      <rect class="future" x={x(years[0])} y="0" width={iw - x(years[0])} height={ih} />
      <text class="future-label" x={x(years[0]) + 8} y="16">Projections</text>
      <Axis scale={y} orient="left" grid={iw} ticks={6} label="Harmonized test score (15-year-olds)" />

      {#if oecd !== null}
        <g transition:fade>
          <line class="ref" x1="0" x2={iw} y1={y(oecd)} y2={y(oecd)} />
          <text class="halo ref-label" x="6" y={y(oecd) + 18}>Current OECD average: {Math.round(oecd)}</text>
        </g>
      {/if}
      {#if ceiling !== null}
        <g transition:fade>
          <line class="ref ceiling" x1="0" x2={iw} y1={y(ceiling)} y2={y(ceiling)} />
          <text class="halo ref-label" x="6" y={y(ceiling) + 18}>Level of top performers globally: {Math.round(ceiling)}</text>
        </g>
      {/if}

      {#each shown as pace (pace.id)}
        <path
          in:draw={{ duration: 1400 }}
          d={pathFor(paces[pace.id].hlo, x, y)}
          fill="none"
          stroke={pace.color}
          stroke-width={emphasize === pace.id ? 4 : 3}
          stroke-dasharray="7 5"
          stroke-opacity={opacity(pace.id)}
          stroke-linecap="round"
          class="path"
        />
      {/each}
      {#each endLabels as l (l.id)}
        <text
          in:fade={{ delay: 1100 }}
          class="halo end-label"
          x={iw + 10}
          y={l.y}
          fill={l.color}
          fill-opacity={opacity(l.id)}
        >
          <tspan x={iw + 10} dy="-0.2em" class="end-name">{l.name}</tspan>
          <tspan x={iw + 10} dy="1.15em" class="end-value">{Math.round(l.value)} in {lastYear}</tspan>
        </text>
      {/each}

      {#if past.length}
        <path d={pastPath} fill="none" stroke={COPPER} stroke-width="3.5" stroke-linejoin="round" />
        <text class="halo start-label" x={x(past[0].year)} y={y(past[0].hlo) + (past[0].hlo > start ? -12 : 24)} fill={COPPER}>
          {Math.round(past[0].hlo)} in {past[0].year}
        </text>
      {/if}
      <g transform="translate({x(years[0])},{y(start)})">
        <rect x="-7" y="-7" width="14" height="14" fill={COPPER} stroke="white" stroke-width="2" />
        <text class="halo start-label" x="12" y="24" fill={COPPER}>{Math.round(start)} in {years[0]}</text>
      </g>
    </g>
  </svg>
</div>

<style>
  .path {
    transition: stroke-opacity 0.3s, stroke-width 0.3s;
  }
  .future {
    fill: var(--grey-lightest);
  }
  .future-label {
    font-size: 13px;
    font-weight: 600;
    fill: var(--grey);
  }
  .ref {
    stroke: var(--grey);
    stroke-width: 1.5;
    stroke-dasharray: 2 4;
  }
  .ceiling {
    stroke: var(--text);
  }
  .ref-label {
    font-size: 13px;
    fill: var(--grey);
    font-weight: 600;
  }
  .end-name {
    font-size: 14px;
    font-weight: 700;
  }
  .end-value {
    font-size: 13px;
  }
  .start-label {
    font-size: 14px;
    font-weight: 700;
  }
</style>
