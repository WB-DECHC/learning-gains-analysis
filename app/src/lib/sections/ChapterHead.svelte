<!-- Title block that opens each part of the story. -->
<script>
  let { eyebrow, title, children = null } = $props();
</script>

<header class="chapter">
  <span class="eyebrow">{eyebrow}</span>
  <h2>{title}</h2>
  {#if children}{@render children()}{/if}
</header>

<style>
  .chapter {
    max-width: 760px;
    margin: 0 auto;
    padding: 18vh 2rem 4vh;
    text-align: center;
  }
  .eyebrow {
    display: inline-block;
    font-size: 0.85rem;
    font-weight: 700;
    letter-spacing: 0.12em;
    text-transform: uppercase;
    color: var(--accent);
    margin-bottom: 0.8rem;
  }
  h2 {
    font-size: clamp(1.8rem, 3.6vw, 2.8rem);
    font-weight: 700;
    line-height: 1.2;
    margin: 0;
  }
</style>
