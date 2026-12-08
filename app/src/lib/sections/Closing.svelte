<script>
  import { closing, methodology } from '../copy.js';
</script>

<section class="closing">
  <div class="inner">
    <h2>{closing.title}</h2>
    {#each closing.paragraphs as p}<p class="big">{p}</p>{/each}
  </div>
</section>

<section class="method" id="methodology">
  <div class="inner">
    <h3>{methodology.title}</h3>
    <p class="intro">{methodology.intro}</p>
    {#each methodology.sections as [heading, ...paragraphs]}
      <h4>{heading}</h4>
      {#each paragraphs as p}<p>{@html p}</p>{/each}
    {/each}
    <p class="note">{methodology.note}</p>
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
  .method {
    padding: 4rem 2rem 6rem;
    background: var(--grey-lightest);
  }
  h3 {
    font-size: 1.6rem;
    margin: 0 0 0.5rem;
  }
  h4 {
    font-size: 1.05rem;
    margin: 2rem 0 0.4rem;
    color: var(--navy);
  }
  .method p {
    line-height: 1.65;
    color: #3c3a55;
    margin: 0 0 0.8rem;
  }
  .intro {
    font-size: 1.05rem;
  }
  .note {
    margin-top: 2.5rem;
    font-size: 0.85rem;
    color: var(--grey);
  }
</style>
