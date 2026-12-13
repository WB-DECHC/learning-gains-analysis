<!-- End of the story, with links to the dashboard and the methodology. -->
<script>
  import { closing } from '../copy.js';

  let { goTo } = $props();
</script>

<section class="closing">
  <div class="inner">
    <h2>{closing.title}</h2>
    {#each closing.paragraphs as p}<p class="big">{p}</p>{/each}
    <div class="next">
      <button class="primary" onclick={() => goTo('explore')}>Explore your country or region →</button>
      <button class="secondary" onclick={() => goTo('methodology')}>Read the methodology</button>
    </div>
  </div>
</section>

<style>
  .closing {
    background: var(--navy);
    color: white;
    padding: 12vh 2rem;
  }
  .inner {
    max-width: 760px;
    margin: 0 auto;
  }
  h2 {
    font-size: clamp(1.8rem, 3.6vw, 2.6rem);
    margin: 0 0 1.5rem;
  }
  .big {
    font-size: 1.25rem;
    line-height: 1.65;
    font-weight: 300;
  }
  .next {
    display: flex;
    flex-wrap: wrap;
    gap: 1rem;
    margin-top: 2.5rem;
  }
  button {
    font: inherit;
    font-weight: 700;
    font-size: 1.05rem;
    padding: 0.8rem 1.4rem;
    border-radius: 8px;
    cursor: pointer;
  }
  .primary {
    background: var(--copper);
    color: white;
    border: 2px solid var(--copper);
  }
  .secondary {
    background: none;
    color: white;
    border: 2px solid rgba(255, 255, 255, 0.5);
  }
</style>
