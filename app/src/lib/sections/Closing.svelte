<script>
  import { closing, about } from '../copy.js';
</script>

<section class="closing">
  <div class="inner">
    <h2>{closing.title}</h2>
    {#each closing.paragraphs as p}<p class="big">{p}</p>{/each}
  </div>
</section>

<section class="about">
  <div class="inner">
    <h3>{about.title}</h3>
    {#each about.paragraphs as p}<p>{p}</p>{/each}
    <p class="note">{about.note}</p>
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
  .about {
    padding: 4rem 2rem 6rem;
  }
  h3 {
    font-size: 1.3rem;
  }
  .about p {
    line-height: 1.65;
    color: #3c3a55;
  }
  .note {
    margin-top: 2rem;
    font-size: 0.85rem;
    color: var(--grey);
  }
</style>
