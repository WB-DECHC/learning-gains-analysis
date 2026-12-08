<!--
  Sticky graphic with text steps that scroll past it. The active step is the
  one crossing the middle of the screen. A simpler version of the Atlas
  DynamicScroller (sdga2025).
-->
<script>
  import { onMount } from 'svelte';

  let { steps, step = $bindable(0), graphic } = $props();
  let stepEls = $state([]);
  let stepsEl = $state();
  // The graphic shows only while this scroller's steps cross the middle of
  // the screen, so the next section's chart does not peek in.
  let active = $state(false);

  onMount(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.target === stepsEl) active = entry.isIntersecting;
          else if (entry.isIntersecting) step = Number(entry.target.dataset.index);
        }
      },
      { rootMargin: '-50% 0px -50% 0px' }
    );
    stepEls.forEach((el) => el && observer.observe(el));
    observer.observe(stepsEl);
    return () => observer.disconnect();
  });
</script>

<section class="scroller">
  <div class="graphic" class:active><div class="frame">{@render graphic()}</div></div>
  <div class="steps" bind:this={stepsEl}>
    {#each steps as text, i}
      <div class="step" class:active={i === step} data-index={i} bind:this={stepEls[i]}>
        <div class="card">{@html text}</div>
      </div>
    {/each}
  </div>
</section>

<style>
  .scroller {
    display: grid;
    grid-template-columns: minmax(260px, 340px) 1fr;
    grid-template-areas: 'steps graphic';
    gap: 2.5rem;
    max-width: 1480px;
    margin: 0 auto;
    padding: 0 2rem;
  }
  .graphic {
    grid-area: graphic;
    position: sticky;
    top: calc(var(--bar) + 3vh);
    height: calc(94vh - var(--bar));
    opacity: 0;
    transition: opacity 0.5s;
    display: flex;
    align-items: center;
  }
  /* Landscape chart, centred in the sticky area. */
  .frame {
    position: relative;
    width: 100%;
    aspect-ratio: 16 / 10;
    max-height: 100%;
  }
  .graphic.active {
    opacity: 1;
  }
  .steps {
    grid-area: steps;
    padding: 30vh 0 40vh;
  }
  .step {
    min-height: 80vh;
    display: flex;
    align-items: center;
  }
  .step:first-child {
    min-height: 50vh;
  }
  .card {
    background: white;
    border-left: 4px solid var(--grey-light);
    border-radius: 6px;
    padding: 1.4rem 1.5rem;
    font-size: 1.12rem;
    line-height: 1.6;
    box-shadow: 0 6px 24px rgba(16, 14, 43, 0.08);
    opacity: 0.35;
    transition: opacity 0.4s, border-color 0.4s;
  }
  .active .card {
    opacity: 1;
    border-left-color: var(--accent);
  }

  @media (max-width: 900px) {
    .scroller {
      display: block;
      padding: 0 1rem;
    }
    .graphic {
      top: var(--bar);
      height: 58vh;
    }
    .frame {
      aspect-ratio: auto;
      height: 100%;
      background: white;
      z-index: 0;
    }
    .steps {
      position: relative;
      z-index: 1;
      padding: 10vh 0 30vh;
      margin-top: -20vh;
    }
    .step {
      min-height: 70vh;
      align-items: flex-end;
    }
    .card {
      opacity: 0.9;
      font-size: 1rem;
    }
  }
</style>
