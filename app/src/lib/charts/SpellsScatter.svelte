<!--
  Annual change in test scores against the starting level, one dot per
  period of sustained change, with the pace curves.
-->
<script>
  import { scaleLinear, line, curveMonotoneX } from 'd3';
  import { fade, draw } from 'svelte/transition';
  import Axis from './Axis.svelte';
  import { PACES, NAVY, COPPER, dodge } from '../theme.js';

  let {
    spells,
    curve,
    showDots = true,
    highlights = [],
    showPaces = false,
    marker = null,
    markerLabel = ''
  } = $props();

  let w = $state(600);
  let h = $state(400);
  const m = { top: 56, right: 110, bottom: 64, left: 56 };
  let iw = $derived(Math.max(w - m.left - m.right, 120));
  let ih = $derived(Math.max(h - m.top - m.bottom, 120));

  let x = $derived(scaleLinear().domain([240, 610]).range([0, iw]));
  let y = $derived(scaleLinear().domain([-12, 18]).range([ih, 0]));

  const pathFor = (key, xs, ys) =>
    line()
      .x((d) => xs(d.level))
      .y((d) => ys(d[key]))
      .curve(curveMonotoneX)(curve);

  let found = $derived(
    highlights
      .map((hl) => ({
        ...hl,
        d: spells.find(
          (s) => s.iso3c === hl.iso3c && s.test === hl.test && s.start_year === hl.start_year
        )
      }))
      .filter((hl) => hl.d)
  );
  let isHighlighted = (s) => found.some((hl) => hl.d === s);
  let last = $derived(curve[curve.length - 1]);
  let paceLabelY = $derived(
    Object.fromEntries(
      dodge(PACES.map((p) => ({ id: p.id, y: y(last[p.id]) })), 20).map((l) => [l.id, l.y])
    )
  );
</script>

<div class="chart" bind:clientWidth={w} bind:clientHeight={h}>
  <svg width={w} height={h} role="img" aria-label="Annual change in test scores by starting level">
    <g transform="translate({m.left},{m.top})">
      <g transform="translate(0,{ih})">
        <Axis scale={x} grid={ih} ticks={6} label="Test score at the start of the period" />
      </g>
      <Axis scale={y} orient="left" grid={iw} ticks={6} label="Change in test score (points a year)" />
      <line class="zero" x1="0" x2={iw} y1={y(0)} y2={y(0)} />

      {#if showDots}
        <g transition:fade={{ duration: 600 }}>
          {#each spells as s, i (i)}
            <circle
              cx={x(s.level)}
              cy={y(s.gain)}
              r="3.6"
              class="dot"
              fill-opacity={found.length && !isHighlighted(s) ? 0.25 : 0.6}
            />
          {/each}
        </g>
      {/if}

      {#if showPaces}
        {#each PACES as pace, i (pace.id)}
          <path
            in:draw={{ duration: 1200, delay: i * 400 }}
            d={pathFor(pace.id, x, y)}
            fill="none"
            stroke={pace.color}
            stroke-width="3.5"
            stroke-linecap="round"
          />
          <text
            in:fade={{ delay: 1200 + i * 400 }}
            class="halo pace-label"
            x={x(last.level) + 8}
            y={paceLabelY[pace.id]}
            dy="0.32em"
            fill={pace.color}>{pace.name}</text
          >
        {/each}
      {/if}

      {#each found as hl (hl.iso3c + hl.test + hl.start_year)}
        <g transition:fade transform="translate({x(hl.d.level)},{y(hl.d.gain)})">
          <circle r="6" fill={hl.color ?? NAVY} stroke="white" stroke-width="2" />
          <text
            class="halo label"
            x={hl.dx ?? 10}
            y={hl.dy ?? -10}
            text-anchor={hl.anchor ?? 'start'}
            fill={hl.color ?? NAVY}>{hl.label}</text
          >
        </g>
      {/each}

      {#if marker !== null}
        <g transition:fade transform="translate({x(marker)},0)">
          <line class="marker" y1="0" y2={ih} />
          <text class="halo marker-label" x="8" y="16" fill={COPPER}>{markerLabel}</text>
        </g>
      {/if}
    </g>
  </svg>
</div>

<style>
  .dot {
    fill: #9aa6b5;
    transition: fill-opacity 0.4s;
  }
  .zero {
    stroke: var(--grey);
    stroke-width: 1;
  }
  .label {
    font-size: 14px;
    font-weight: 600;
  }
  .pace-label {
    font-size: 14px;
    font-weight: 700;
  }
  .marker {
    stroke: var(--copper);
    stroke-width: 2;
    stroke-dasharray: 4 4;
  }
  .marker-label {
    font-size: 15px;
    font-weight: 700;
  }
</style>
