<script>
  import Scroller from '../Scroller.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import GainsChart from '../charts/GainsChart.svelte';
  import { story5 } from '../copy.js';

  let { ctx } = $props();
  let step = $state(0);
  let text = $derived(story5(ctx));

  let visible = $derived(
    step === 0 ? ['entrant_wage_gain', 'gdp_no_capital'] : ['entrant_wage_gain', 'gdp_no_capital', 'gdp_capital']
  );
  let markers = $derived(
    step === 0
      ? [{ key: 'gdp_no_capital', year: 2050, digits: 1 }]
      : step >= 2
        ? [
            { key: 'gdp_capital', year: 2050, digits: 1 },
            { key: 'gdp_capital', year: 2060, digits: 1 }
          ]
        : []
  );
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title} />
<Scroller steps={text.steps} bind:step>
  {#snippet graphic()}
    <GainsChart
      rows={ctx.pace.results}
      {visible}
      faded={['entrant_wage_gain']}
      {markers}
      longRun={step >= 2 ? ctx.pace.long_run_gain : null}
    />
  {/snippet}
</Scroller>
