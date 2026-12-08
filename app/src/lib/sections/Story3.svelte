<script>
  import Scroller from '../Scroller.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import PathChart from '../charts/PathChart.svelte';
  import { story3 } from '../copy.js';

  let { country, ctx } = $props();
  let step = $state(0);
  let text = $derived(story3(ctx));
  const visibleAt = [[], ['q50'], ['q50', 'q75'], ['q50', 'q75', 'q95'], ['q50', 'q75', 'q95']];
  let visible = $derived(ctx.frontier ? [] : (visibleAt[step] ?? []));
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title} />
<Scroller steps={text.steps} bind:step>
  {#snippet graphic()}
    <PathChart
      years={country.path_years}
      paces={country.paces}
      start={ctx.hlo}
      history={ctx.history}
      {visible}
      oecd={step >= 2 || ctx.frontier ? ctx.oecd : null}
      ceiling={step >= 4 || (ctx.frontier && step >= 1) ? ctx.ceiling : null}
    />
  {/snippet}
</Scroller>
