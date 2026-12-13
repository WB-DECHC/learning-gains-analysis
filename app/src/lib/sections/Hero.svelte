<script>
  import CountrySelect from '../CountrySelect.svelte';
  import { hero, heroFinding, groupLabel } from '../copy.js';

  let { countries, ctx, iso = $bindable(), goTo } = $props();
</script>

<section class="hero">
  <div class="inner">
    <span class="eyebrow">{hero.eyebrow}</span>
    <h1>{hero.title}</h1>
    <p class="lede">{hero.lede}</p>
    <div class="pick">
      <CountrySelect {countries} bind:value={iso} label="Follow a country or region" />
    </div>
    {#if ctx}
      <p class="finding">
        {@html heroFinding(ctx)}
        {#if ctx.isGroup}<span class="basis">{groupLabel(ctx)}</span>{/if}
      </p>
    {/if}
    <div class="actions">
      <div class="scroll-cue" aria-hidden="true">Scroll to see how<span>↓</span></div>
      <button class="jump" onclick={() => goTo('explore')}>Or go straight to the dashboard →</button>
    </div>
  </div>
</section>

<style>
  .hero {
    min-height: calc(100vh - var(--bar));
    display: flex;
    align-items: center;
    background:
      radial-gradient(circle at 85% 15%, rgba(196, 106, 43, 0.12), transparent 40%),
      linear-gradient(160deg, #f3f5f9 0%, #e8edf5 100%);
  }
  .inner {
    max-width: 860px;
    margin: 0 auto;
    padding: 4rem 2rem;
  }
  .eyebrow {
    font-size: 0.85rem;
    font-weight: 700;
    letter-spacing: 0.12em;
    text-transform: uppercase;
    color: var(--copper);
  }
  h1 {
    font-size: clamp(2.4rem, 6vw, 4.2rem);
    line-height: 1.08;
    font-weight: 700;
    margin: 0.6rem 0 1.4rem;
    color: var(--navy);
  }
  .lede {
    font-size: 1.25rem;
    line-height: 1.6;
    font-weight: 300;
    max-width: 720px;
  }
  .pick {
    margin: 2.2rem 0 1.2rem;
  }
  .finding {
    font-size: 1.2rem;
    line-height: 1.6;
    max-width: 720px;
    padding: 1rem 1.3rem;
    background: white;
    border-radius: 8px;
    box-shadow: 0 6px 24px rgba(16, 14, 43, 0.06);
  }
  .basis {
    display: block;
    margin-top: 0.4rem;
    font-size: 0.9rem;
    color: var(--grey);
  }
  .actions {
    margin-top: 3rem;
    display: flex;
    align-items: center;
    gap: 2.5rem;
    flex-wrap: wrap;
  }
  .jump {
    font: inherit;
    font-weight: 700;
    color: var(--navy);
    background: white;
    border: 2px solid var(--navy);
    border-radius: 8px;
    padding: 0.7rem 1.2rem;
    cursor: pointer;
  }
  .jump:hover {
    background: var(--navy);
    color: white;
  }
  .scroll-cue {
    color: var(--grey);
    font-size: 0.95rem;
    display: flex;
    flex-direction: column;
    gap: 0.3rem;
  }
  .scroll-cue span {
    font-size: 1.4rem;
    animation: bob 1.8s ease-in-out infinite;
  }
  @keyframes bob {
    50% {
      transform: translateY(6px);
    }
  }
</style>
