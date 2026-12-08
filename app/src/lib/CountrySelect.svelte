<!-- Searchable country picker (pattern from the Atlas CountrySearch). -->
<script>
  let { countries, value = $bindable(), label = 'Country' } = $props();

  let query = $state('');
  let open = $state(false);
  let active = $state(0);

  let current = $derived(countries.find((c) => c.iso3c === value));
  let matches = $derived(
    countries.filter((c) => c.country.toLowerCase().includes(query.trim().toLowerCase()))
  );

  function pick(country) {
    value = country.iso3c;
    query = '';
    open = false;
  }

  function onkeydown(event) {
    if (event.key === 'ArrowDown') {
      active = Math.min(active + 1, matches.length - 1);
      event.preventDefault();
    } else if (event.key === 'ArrowUp') {
      active = Math.max(active - 1, 0);
      event.preventDefault();
    } else if (event.key === 'Enter' && matches[active]) {
      pick(matches[active]);
      event.target.blur();
    } else if (event.key === 'Escape') {
      open = false;
      event.target.blur();
    }
  }
</script>

<div class="select">
  <span class="label">{label}</span>
  <div class="field">
    <input
      type="text"
      placeholder={current?.country ?? 'Choose a country'}
      aria-label="Choose a country"
      bind:value={query}
      onfocus={() => ((open = true), (active = 0))}
      oninput={() => ((open = true), (active = 0))}
      onblur={() => setTimeout(() => (open = false), 150)}
      {onkeydown}
    />
    <svg class="caret" viewBox="0 0 12 8" aria-hidden="true"><path d="M1 1l5 5 5-5" /></svg>
    {#if open}
      <ul role="listbox">
        {#each matches as country, i (country.iso3c)}
          <li
            role="option"
            aria-selected={country.iso3c === value}
            class:active={i === active}
            onmousedown={() => pick(country)}
          >
            {country.country}
          </li>
        {:else}
          <li class="empty">No match</li>
        {/each}
      </ul>
    {/if}
  </div>
</div>

<style>
  .select {
    display: inline-flex;
    flex-direction: column;
    gap: 0.35rem;
    min-width: 280px;
  }
  .label {
    font-size: 0.8rem;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    color: var(--grey);
  }
  .field {
    position: relative;
  }
  input {
    width: 100%;
    font: inherit;
    font-size: 1.15rem;
    font-weight: 600;
    padding: 0.7rem 2.4rem 0.7rem 1rem;
    border: 2px solid var(--grey-light);
    border-radius: 8px;
    background: white;
    color: var(--text);
    outline: none;
    transition: border-color 0.2s;
  }
  input::placeholder {
    color: var(--text);
  }
  input:focus {
    border-color: var(--navy);
  }
  input:focus::placeholder {
    color: var(--grey);
  }
  .caret {
    position: absolute;
    right: 1rem;
    top: 50%;
    width: 12px;
    transform: translateY(-50%);
    fill: none;
    stroke: var(--grey);
    stroke-width: 2;
    pointer-events: none;
  }
  ul {
    position: absolute;
    z-index: 10;
    left: 0;
    right: 0;
    max-height: 300px;
    overflow-y: auto;
    margin: 0.3rem 0 0;
    padding: 0.3rem 0;
    list-style: none;
    background: white;
    border-radius: 8px;
    box-shadow: 0 10px 30px rgba(16, 14, 43, 0.15);
  }
  li {
    padding: 0.45rem 1rem;
    cursor: pointer;
  }
  li.active,
  li:hover {
    background: var(--grey-lightest);
  }
  li[aria-selected='true'] {
    font-weight: 600;
  }
  li.empty {
    color: var(--grey);
    cursor: default;
  }
</style>
