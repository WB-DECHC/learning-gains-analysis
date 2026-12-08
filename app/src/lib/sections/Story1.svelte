<script>
  import Scroller from '../Scroller.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import ReturnStrip from '../charts/ReturnStrip.svelte';
  import { story1 } from '../copy.js';

  let { core, ctx } = $props();
  let step = $state(0);
  let text = $derived(story1(ctx));
  const highlights = [[], [], ['AFG'], ['AFG', 'BRA', 'CHN'], []];
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title} />
<Scroller steps={text.steps} bind:step>
  {#snippet graphic()}
    <ReturnStrip
      countries={core.countries}
      showDots={step >= 1}
      highlight={highlights[step] ?? []}
      selected={step >= 4 ? ctx.iso : null}
    />
  {/snippet}
</Scroller>
