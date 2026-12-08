<!--
  Earnings gain from a 10-point rise in test scores against expected years
  of school, one dot per country.
-->
<script>
  import { scaleLinear } from 'd3';
  import { fade } from 'svelte/transition';
  import Axis from './Axis.svelte';
  import { NAVY, COPPER } from '../theme.js';

  let { countries, showDots = true, highlight = [], selected = null } = $props();

  let w = $state(600);
  let h = $state(400);
  const m = { top: 56, right: 30, bottom: 64, left: 56 };
  let iw = $derived(Math.max(w - m.left - m.right, 120));
  let ih = $derived(Math.max(h - m.top - m.bottom, 120));

  let x = $derived(scaleLinear().domain([0, 16]).range([0, iw]));
  let y = $derived(scaleLinear().domain([0, 0.032]).range([ih, 0]));

  let labelled = $derived(
    countries.filter((c) => highlight.includes(c.iso3c) || c.iso3c === selected)
  );
</script>

<div class="chart" bind:clientWidth={w} bind:clientHeight={h}>
  <svg width={w} height={h} role="img" aria-label="Earnings gain from 10 more test score points, by expected years of school">
    <g transform="translate({m.left},{m.top})">
      <g transform="translate(0,{ih})">
        <Axis scale={x} grid={ih} ticks={8} label="Expected years of school" />
      </g>
      <Axis
        scale={y}
        orient="left"
        grid={iw}
        ticks={4}
        format={(d) => `${(d * 100).toFixed(0)}%`}
        label="Earnings gain from 10 more test score points"
      />
      {#if showDots}
        <g transition:fade>
          {#each countries as c (c.iso3c)}
            <circle
              cx={x(c.eys_total)}
              cy={y(c.earnings_gain_10)}
              r={labelled.includes(c) ? 7 : 5}
              fill={c.iso3c === selected ? COPPER : labelled.includes(c) ? NAVY : '#b9c2cf'}
              fill-opacity={labelled.length && !labelled.includes(c) ? 0.45 : 0.85}
              class="dot"
            />
          {/each}
        </g>
      {/if}
      {#each labelled as c (c.iso3c)}
        <g transition:fade transform="translate({x(c.eys_total)},{y(c.earnings_gain_10)})">
          <text class="halo label" x="-12" y="-12" text-anchor="end" fill={c.iso3c === selected ? COPPER : NAVY}>
            {c.country}: {(c.earnings_gain_10 * 100).toFixed(1)}%
          </text>
        </g>
      {/each}
    </g>
  </svg>
</div>

<style>
  .dot {
    transition: r 0.4s, fill 0.4s, fill-opacity 0.4s;
  }
  .label {
    font-size: 15px;
    font-weight: 600;
  }
</style>
