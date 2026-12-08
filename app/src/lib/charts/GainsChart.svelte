<!--
  Wages of new workers, the share of workers educated under the path and
  GDP per capita, as increases over no improvement, 2026-2100.
-->
<script>
  import { scaleLinear, line } from 'd3';
  import { fade, draw } from 'svelte/transition';
  import { Tween } from 'svelte/motion';
  import { cubicOut } from 'svelte/easing';
  import Axis from './Axis.svelte';
  import { SERIES, dodge } from '../theme.js';
  import { pct } from '../format.js';

  let {
    rows,
    visible = ['entrant_wage_gain', 'gdp_no_capital', 'gdp_capital'],
    markers = [],
    labels = {},
    lag = null,
    longRun = null,
    firstWork = null,
    yLabel = "Increase over no improvement in learning"
  } = $props();

  let w = $state(600);
  let h = $state(400);
  let m = $derived({ top: 56, right: Math.min(190, w * 0.3), bottom: 48, left: 56 });
  let iw = $derived(Math.max(w - m.left - m.right, 120));
  let ih = $derived(Math.max(h - m.top - m.bottom, 120));

  // The y axis grows or shrinks smoothly with the series shown.
  let target = $derived(
    Math.max(
      0.05,
      longRun ?? 0,
      ...visible.flatMap((k) => rows.map((r) => r[k]))
    ) * 1.08
  );
  const yMax = new Tween(0.4, { duration: 700, easing: cubicOut });
  $effect(() => {
    yMax.target = target;
  });

  let x = $derived(scaleLinear().domain([rows[0].year, rows[rows.length - 1].year]).range([0, iw]));
  let y = $derived(scaleLinear().domain([0, yMax.current]).range([ih, 0]));

  const pathFor = (key, xs, ys) =>
    line()
      .x((d) => xs(d.year))
      .y((d) => ys(d[key]))(rows);

  let last = $derived(rows[rows.length - 1]);
  let endLabels = $derived(
    dodge(
      visible.map((k) => ({ key: k, ...SERIES[k], label: labels[k] ?? SERIES[k].label, y: y(last[k]) })),
      36
    )
  );
  // Lines are clipped to the plot while the y axis rescales.
  const clipId = `gains-clip-${Math.random().toString(36).slice(2, 8)}`;
  let valueAt = (year, key) => rows.find((r) => r.year === year)?.[key];
</script>

<div class="chart" bind:clientWidth={w} bind:clientHeight={h}>
  <svg width={w} height={h} role="img" aria-label="Wages and GDP per capita over no improvement">
    <g transform="translate({m.left},{m.top})">
      <g transform="translate(0,{ih})">
        <Axis scale={x} tickValues={[2030, 2040, 2050, 2060, 2070, 2080, 2090, 2100]} />
      </g>
      <Axis
        scale={y}
        orient="left"
        grid={iw}
        ticks={5}
        format={(d) => pct(d)}
        label={yLabel}
      />

      {#if firstWork !== null}
        <g transition:fade transform="translate({x(firstWork)},0)">
          <line class="ref" y1="0" y2={ih} />
          <text class="halo ref-label" x="8" y="14">First improved cohort starts work</text>
        </g>
      {/if}
      {#if longRun !== null}
        <g transition:fade>
          <line class="ref" x1="0" x2={iw} y1={y(longRun)} y2={y(longRun)} />
          <text class="halo ref-label" x="6" y={y(longRun) - 8}>Long run: {pct(longRun)}</text>
        </g>
      {/if}

      <clipPath id={clipId}><rect x="-4" y="-8" width={iw + 8} height={ih + 12} /></clipPath>
      <g clip-path="url(#{clipId})">
      {#each visible as key (key)}
        <path
          in:draw={{ duration: 1400 }}
          d={pathFor(key, x, y)}
          fill="none"
          stroke={SERIES[key].color}
          stroke-width="3.5"
          stroke-dasharray={SERIES[key].dash}
          stroke-linecap="round"
          class="series"
        />
      {/each}
      </g>
      {#each endLabels as l (l.key)}
        <text
          in:fade={{ delay: 1100 }}
          class="halo end-label"
          x={iw + 10}
          y={l.y}
          fill={l.color}
        >
          {#each l.label.split(', ') as part, i}
            <tspan x={iw + 10} dy={i === 0 ? '-0.2em' : '1.15em'}>{part}{i === 0 && l.label.includes(', ') ? ',' : ''}</tspan>
          {/each}
        </text>
      {/each}

      {#if lag !== null}
        <g transition:fade>
          <line class="lag" x1={x(lag.from)} x2={x(lag.to)} y1={y(lag.value)} y2={y(lag.value)} />
          <path class="lag-head" d="M{x(lag.to) - 9},{y(lag.value) - 5} L{x(lag.to)},{y(lag.value)} L{x(lag.to) - 9},{y(lag.value) + 5}" />
          <text class="halo lag-label" x={(x(lag.from) + x(lag.to)) / 2} y={y(lag.value) - 10} text-anchor="middle">
            {lag.label}
          </text>
        </g>
      {/if}

      {#each markers as mk (mk.key + mk.year)}
        <g transition:fade transform="translate({x(mk.year)},{y(valueAt(mk.year, mk.key))})">
          <circle r="6" fill={SERIES[mk.key].color} stroke="white" stroke-width="2" />
          <text class="halo marker-label" x="-10" y="-12" text-anchor="end" fill={SERIES[mk.key].color}>
            {mk.year}: {pct(valueAt(mk.year, mk.key), mk.digits ?? 0)}
          </text>
        </g>
      {/each}
    </g>
  </svg>
</div>

<style>
  .ref {
    stroke: var(--grey);
    stroke-width: 1.5;
    stroke-dasharray: 2 4;
  }
  .ref-label {
    font-size: 13px;
    font-weight: 600;
    fill: var(--grey);
  }
  .end-label {
    font-size: 13px;
    font-weight: 700;
  }
  .lag {
    stroke: var(--text);
    stroke-width: 1.5;
    stroke-dasharray: 3 4;
  }
  .lag-head {
    fill: none;
    stroke: var(--text);
    stroke-width: 1.5;
  }
  .lag-label {
    font-size: 14px;
    font-weight: 700;
    fill: var(--text);
  }
  .marker-label {
    font-size: 14px;
    font-weight: 700;
  }
</style>
