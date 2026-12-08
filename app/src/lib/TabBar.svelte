<!-- Sticky bar with the page's three views: story, dashboard, methodology. -->
<script>
  let { tabs, value = $bindable() } = $props();
</script>

<nav class="bar">
  <div class="inner">
    <span class="brand">Learning gains explorer</span>
    <div class="tabs" role="tablist">
      {#each tabs as tab}
        <button
          role="tab"
          aria-selected={value === tab.id}
          class:selected={value === tab.id}
          onclick={() => (value = tab.id)}
        >
          {tab.label}
        </button>
      {/each}
    </div>
  </div>
</nav>

<style>
  .bar {
    position: sticky;
    top: 0;
    z-index: 10;
    height: var(--bar);
    background: rgba(255, 255, 255, 0.96);
    border-bottom: 1px solid var(--grey-light);
    backdrop-filter: blur(6px);
  }
  .inner {
    max-width: 1280px;
    height: 100%;
    margin: 0 auto;
    padding: 0 2rem;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1rem;
  }
  .brand {
    font-weight: 700;
    color: var(--navy);
    white-space: nowrap;
  }
  .tabs {
    display: flex;
    height: 100%;
    gap: 0.25rem;
  }
  button {
    font: inherit;
    font-size: 0.95rem;
    font-weight: 600;
    color: var(--grey);
    background: none;
    border: none;
    border-bottom: 3px solid transparent;
    padding: 0 0.9rem;
    cursor: pointer;
    white-space: nowrap;
  }
  button:hover {
    color: var(--navy);
  }
  button.selected {
    color: var(--navy);
    border-bottom-color: var(--copper);
  }
  @media (max-width: 700px) {
    .brand {
      display: none;
    }
    .inner {
      padding: 0 0.5rem;
      justify-content: center;
    }
    button {
      font-size: 0.85rem;
      padding: 0 0.6rem;
    }
  }
</style>
