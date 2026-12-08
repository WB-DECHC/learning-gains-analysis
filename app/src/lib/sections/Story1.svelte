<!-- Point 1 of the note, as text only: the payoff depends on years of school. -->
<script>
  import ChapterHead from './ChapterHead.svelte';
  import { story1 } from '../copy.js';

  let { ctx } = $props();
  let text = $derived(story1(ctx));
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title} />
<div class="prose">
  {#each text.paragraphs as p}<p>{@html p}</p>{/each}
</div>

<style>
  .prose {
    max-width: 680px;
    margin: 0 auto;
    padding: 0 2rem 8vh;
  }
  p {
    font-size: 1.2rem;
    line-height: 1.7;
  }
</style>
