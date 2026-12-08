<!-- Methodology tab: how the paths and gains are computed. -->
<script>
  import { methodology } from '../copy.js';
</script>

<section class="method">
  <div class="inner">
    <h2>{methodology.title}</h2>
    <p class="intro">{methodology.intro}</p>
    {#each methodology.sections as [heading, ...paragraphs]}
      <h3>{heading}</h3>
      {#each paragraphs as p}<p>{@html p}</p>{/each}
    {/each}
    <p class="note">{methodology.note}</p>
  </div>
</section>

<style>
  .method {
    padding: 4rem 2rem 6rem;
  }
  .inner {
    max-width: 760px;
    margin: 0 auto;
  }
  h2 {
    font-size: clamp(1.8rem, 3.6vw, 2.4rem);
    margin: 0 0 0.8rem;
    color: var(--navy);
  }
  h3 {
    font-size: 1.1rem;
    margin: 2.2rem 0 0.4rem;
    color: var(--navy);
  }
  p {
    line-height: 1.7;
    color: #3c3a55;
    margin: 0 0 0.8rem;
  }
  .intro {
    font-size: 1.15rem;
  }
  .note {
    margin-top: 2.5rem;
    font-size: 0.85rem;
    color: var(--grey);
  }
</style>
