<!--
  Why GDP per capita lags behind the wages of new workers. Steps 1-5: workers
  by age, 2040-2080, with the cohorts exposed to improved learning coloured.
  Steps 6-9: wages of new workers, average wages of all workers and GDP per
  capita, with the lag between them.
-->
<script>
  import { fade } from 'svelte/transition';
  import Scroller from '../Scroller.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import GainsChart from '../charts/GainsChart.svelte';
  import PyramidChart from '../charts/PyramidChart.svelte';
  import { story5 } from '../copy.js';

  let { country, ctx } = $props();
  let step = $state(0);
  let text = $derived(story5(ctx));

  const pyramidYears = [2040, 2050, 2060, 2070, 2080];
  let lineStep = $derived(step - pyramidYears.length);

  let wage2050 = $derived(ctx.pace.at(2050, 'entrant_wage_gain'));
  let lagYear = $derived(ctx.lagYear(wage2050));

  let visible = $derived(
    lineStep <= 0
      ? ['entrant_wage_gain', 'workforce_gain']
      : ['entrant_wage_gain', 'workforce_gain', 'gdp_capital']
  );
  let markers = $derived(
    ctx.frontier
      ? []
      : lineStep <= 0
      ? [
          { key: 'entrant_wage_gain', year: 2050 },
          { key: 'workforce_gain', year: 2050, digits: 1 }
        ]
      : lineStep === 1
        ? [
            { key: 'entrant_wage_gain', year: 2050 },
            { key: 'gdp_capital', year: 2050, digits: 1 }
          ]
        : lineStep === 2 && lagYear
          ? [{ key: 'entrant_wage_gain', year: 2050 }]
          : []
  );
  let lag = $derived(
    lineStep >= 2 && lagYear
      ? { from: 2050, to: lagYear, value: wage2050, label: `about ${Math.round((lagYear - 2050) / 5) * 5} years` }
      : null
  );
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title} />
<Scroller steps={text.steps} bind:step>
  {#snippet graphic()}
    {#if lineStep < 0}
      <div class="layer" transition:fade={{ duration: 300 }}>
        <PyramidChart
          population={country.population}
          results={ctx.pace.results}
          year={pyramidYears[step]}
          showGain={step >= 1}
        />
      </div>
    {:else}
      <div class="layer" transition:fade={{ duration: 300 }}>
        <GainsChart
          rows={ctx.pace.results}
          {visible}
          {markers}
          {lag}
          labels={{ gdp_capital: 'GDP per capita' }}
          longRun={lineStep >= 3 ? ctx.pace.long_run_gain : null}
        />
      </div>
    {/if}
  {/snippet}
</Scroller>

<style>
  .layer {
    position: absolute;
    inset: 0;
  }
</style>
