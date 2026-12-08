<script>
  import Scroller from '../Scroller.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import PaceToggle from '../PaceToggle.svelte';
  import GainsChart from '../charts/GainsChart.svelte';
  import { story4 } from '../copy.js';

  let { ctx, pace = $bindable() } = $props();
  let step = $state(0);
  let text = $derived(story4(ctx));

  let visible = $derived(step >= 2 ? ['entrant_wage_gain', 'treated_share'] : ['entrant_wage_gain']);
  let markers = $derived(
    step === 1
      ? [{ key: 'entrant_wage_gain', year: 2050 }, { key: 'entrant_wage_gain', year: 2060 }]
      : step >= 3
        ? [{ key: 'treated_share', year: 2050 }]
        : []
  );
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title}>
  <div class="control"><PaceToggle bind:value={pace} label="Pace used in this part" /></div>
</ChapterHead>
<Scroller steps={text.steps} bind:step>
  {#snippet graphic()}
    <GainsChart
      rows={ctx.pace.results}
      {visible}
      faded={step >= 3 ? ['entrant_wage_gain'] : []}
      yLabel={step >= 2 ? 'Wage increase, or share of workers aged 20-64' : undefined}
      {markers}
      firstWork={step === 0 ? 2031 : null}
    />
  {/snippet}
</Scroller>

<style>
  .control {
    margin-top: 1.6rem;
  }
</style>
