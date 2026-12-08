<!--
  Minimal axis with optional grid lines. Place it with a transform: bottom
  axes at the bottom of the plot area, left axes at its left edge.
-->
<script>
  let {
    scale,
    orient = 'bottom',
    ticks = 5,
    tickValues = null,
    format = (d) => d,
    grid = 0,
    label = ''
  } = $props();

  let values = $derived(tickValues ?? scale.ticks(ticks));
</script>

<g class="axis">
  {#if orient === 'bottom'}
    {#each values as v}
      <g transform="translate({scale(v)},0)">
        {#if grid}<line class="grid" y1={-grid} y2="0" />{/if}
        <text y="24" text-anchor="middle">{format(v)}</text>
      </g>
    {/each}
    {#if label}
      <text class="axis-label" x={scale.range()[1]} y="48" text-anchor="end">{label}</text>
    {/if}
  {:else}
    {#each values as v}
      <g transform="translate(0,{scale(v)})">
        {#if grid}<line class="grid" x1="0" x2={grid} />{/if}
        <text x="-10" dy="0.32em" text-anchor="end">{format(v)}</text>
      </g>
    {/each}
    {#if label}
      <text class="axis-label" x="-10" y={scale.range()[1] - 18}>{label}</text>
    {/if}
  {/if}
</g>

<style>
  .axis text {
    font-size: 13px;
    fill: var(--grey);
  }
  .axis .axis-label {
    font-size: 13px;
    font-weight: 600;
    fill: var(--text);
  }
  .grid {
    stroke: var(--grey-lightest);
    stroke-width: 1;
  }
</style>
