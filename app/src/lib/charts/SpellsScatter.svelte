<!--
  Annual change in test scores against the starting level, one dot per
  period of sustained change, with the pace curves.
-->
<script>
  import { scaleLinear, line, curveMonotoneX, Delaunay } from 'd3';
  import { fade, draw } from 'svelte/transition';
  import Axis from './Axis.svelte';
  import { PACES, NAVY, COPPER, dodge } from '../theme.js';
  import { wrapText } from '../format.js';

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

  // Hover: nearest dot within 24px of the pointer
  let hovered = $state(null);
  let delaunay = $derived(Delaunay.from(spells, (s) => x(s.level), (s) => y(s.gain)));
  function onMove(event) {
    if (!showDots) return;
    const rect = event.currentTarget.getBoundingClientRect();
    const px = event.clientX - rect.left - m.left;
    const py = event.clientY - rect.top - m.top;
    const i = delaunay.find(px, py);
    const s = spells[i];
    hovered = s && Math.hypot(x(s.level) - px, y(s.gain) - py) < 24 ? s : null;
  }
  const fmtGain = (g) => (g >= 0 ? '+' : '−') + Math.abs(g).toFixed(1);
  // Names of regions can be long: wrap the label, and place it left of the
  // line when it would run past the right edge (about 8.5px a character).
  let markerLines = $derived(wrapText(markerLabel, 38));
  let markerLeft = $derived(
    marker !== null &&
      8 + 8.5 * Math.max(...markerLines.map((l) => l.length)) > iw + m.right - x(marker)
  );
  let last = $derived(curve[curve.length - 1]);
  let paceLabelY = $derived(
    Object.fromEntries(
      dodge(PACES.map((p) => ({ id: p.id, y: y(last[p.id]) })), 20).map((l) => [l.id, l.y])
    )
  );
</script>

<div class="chart" bind:clientWidth={w} bind:clientHeight={h}>
  <svg
    width={w}
    height={h}
    role="img"
    aria-label="Annual change in test scores by starting level"
    onpointermove={onMove}
    onpointerleave={() => (hovered = null)}
  >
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

      {#if hovered && showDots}
        <circle
          class="hover-dot"
          cx={x(hovered.level)}
          cy={y(hovered.gain)}
          r="6"
        />
      {/if}

      {#if marker !== null}
        <g transition:fade transform="translate({x(marker)},0)">
          <line class="marker" y1="0" y2={ih} />
          <text class="halo marker-label" y="16" text-anchor={markerLeft ? 'end' : 'start'} fill={COPPER}>
            {#each markerLines as l, i}<tspan x={markerLeft ? -8 : 8} dy={i === 0 ? 0 : '1.2em'}>{l}</tspan>{/each}
          </text>
        </g>
      {/if}
    </g>
  </svg>
  {#if hovered && showDots}
    {@const left = m.left + x(hovered.level)}
    {@const top = m.top + y(hovered.gain)}
    <div
      class="tip"
      style:left="{left}px"
      style:top="{top}px"
      class:flip={left > w * 0.6}
      class:below={top < 110}
    >
      <strong>{hovered.country}</strong>
      <span class="tip-test">{hovered.test}, {hovered.start_year}-{hovered.end_year}</span>
      <span>Starting score: {Math.round(hovered.level)}</span>
      <span>Change: {fmtGain(hovered.gain)} points a year</span>
    </div>
  {/if}
</div>

<style>
  .chart {
    position: relative;
    width: 100%;
    height: 100%;
  }
  .hover-dot {
    fill: var(--navy);
    stroke: white;
    stroke-width: 2;
    pointer-events: none;
  }
  .tip {
    position: absolute;
    transform: translate(12px, calc(-100% - 10px));
    display: flex;
    flex-direction: column;
    gap: 1px;
    padding: 0.45rem 0.65rem;
    background: white;
    border: 1px solid #d9dee6;
    border-radius: 6px;
    box-shadow: 0 4px 14px rgba(0, 32, 64, 0.12);
    font-size: 0.8rem;
    line-height: 1.35;
    color: var(--ink, #1a2433);
    white-space: nowrap;
    pointer-events: none;
    z-index: 2;
  }
  .tip.flip {
    transform: translate(calc(-100% - 12px), calc(-100% - 10px));
  }
  .tip.below {
    transform: translate(12px, 10px);
  }
  .tip.flip.below {
    transform: translate(calc(-100% - 12px), 10px);
  }
  .tip strong {
    font-size: 0.9rem;
    color: var(--navy);
  }
  .tip-test {
    color: #6b7686;
  }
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
