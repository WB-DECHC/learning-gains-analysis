<!-- Three-way choice of the pace of improvement. -->
<script>
  import { PACES } from './theme.js';

  let { value = $bindable('q75'), label = 'Pace of improvement' } = $props();
</script>

<div class="toggle" role="radiogroup" aria-label={label}>
  <span class="label">{label}</span>
  <div class="buttons">
    {#each PACES as pace}
      <button
        role="radio"
        aria-checked={value === pace.id}
        class:selected={value === pace.id}
        style="--pace: {pace.color}"
        onclick={() => (value = pace.id)}
      >
        <span class="swatch"></span>
        <span class="name">{pace.name}</span>
        <span class="sub">{pace.percentile}</span>
      </button>
    {/each}
  </div>
</div>

<style>
  .toggle {
    display: inline-flex;
    flex-direction: column;
    gap: 0.35rem;
  }
  .label {
    font-size: 0.8rem;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    color: var(--grey);
  }
  .buttons {
    display: flex;
    gap: 0.4rem;
    flex-wrap: wrap;
  }
  button {
    display: grid;
    grid-template-columns: auto 1fr;
    column-gap: 0.5rem;
    align-items: center;
    text-align: left;
    font: inherit;
    padding: 0.5rem 0.9rem;
    border: 2px solid var(--grey-light);
    border-radius: 8px;
    background: white;
    color: var(--text);
    cursor: pointer;
    transition: border-color 0.2s, background 0.2s;
  }
  button:hover {
    border-color: var(--pace);
  }
  button.selected {
    border-color: var(--pace);
    background: color-mix(in srgb, var(--pace) 10%, white);
  }
  .swatch {
    grid-row: span 2;
    width: 12px;
    height: 12px;
    border-radius: 50%;
    background: var(--pace);
  }
  .name {
    font-weight: 600;
  }
  .sub {
    font-size: 0.78rem;
    color: var(--grey);
  }
</style>
