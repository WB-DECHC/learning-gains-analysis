<script>
  import Scroller from '../Scroller.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import PaceToggle from '../PaceToggle.svelte';
  import GainsChart from '../charts/GainsChart.svelte';
  import { story4 } from '../copy.js';

  let { ctx, pace = $bindable() } = $props();
  let step = $state(0);
  let text = $derived(story4(ctx));

  let markers = $derived(
    step === 1 ? [{ key: 'entrant_wage_gain', year: 2050 }, { key: 'entrant_wage_gain', year: 2060 }] : []
  );
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title}>
  <p class="lede">{text.lede}</p>
  <p class="finding">{text.finding}</p>
  <div class="control"><PaceToggle bind:value={pace} label="Pace used in this part" /></div>
</ChapterHead>
<Scroller steps={text.steps} bind:step>
  {#snippet graphic()}
    <GainsChart
      rows={ctx.pace.results}
      visible={['entrant_wage_gain']}
      {markers}
      firstWork={step === 0 ? 2031 : null}
    />
  {/snippet}
</Scroller>

<style>
  .lede {
    font-size: 1.25rem;
    line-height: 1.6;
    font-weight: 300;
    margin: 1rem 0 0;
  }
  .finding {
    text-align: left;
    font-size: 1.05rem;
    line-height: 1.6;
    margin: 1.5rem auto 0;
    max-width: 640px;
    padding: 1rem 1.3rem;
    background: white;
    border-radius: 8px;
    border-left: 4px solid var(--copper);
    box-shadow: 0 6px 24px rgba(16, 14, 43, 0.06);
  }
  .control {
    margin-top: 1.6rem;
  }
</style>
