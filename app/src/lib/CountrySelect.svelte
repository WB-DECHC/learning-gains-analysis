<!--
  Searchable picker of a country or a region (pattern from the Atlas
  CountrySearch). As in the HCI+ app, countries and groups scroll separately,
  so the regions stay in view below the long country list.
-->
<script>
  let { countries, value = $bindable(), label = 'Country or region' } = $props();

  // Entries by type (countries.json), in the order shown: one box of
  // countries, one of regions and other groups.
  const BOXES = [
    [{ type: 'country', heading: 'Countries' }],
    [
      { type: 'region', heading: 'Regions' },
      { type: 'income', heading: 'Income groups' },
      { type: 'other', heading: 'Other country groups' }
    ]
  ];

  let input = $state();
  let list = $state();

  let query = $state('');
  let open = $state(false);
  let active = $state(0);

  let current = $derived(countries.find((c) => c.iso3c === value));
  let found = $derived(
    countries.filter((c) => c.country.toLowerCase().includes(query.trim().toLowerCase()))
  );
  let boxes = $derived(
    BOXES.map((sections) =>
      sections
        .map((s) => ({ ...s, items: found.filter((c) => c.type === s.type) }))
        .filter((s) => s.items.length)
    ).filter((sections) => sections.length)
  );
  // Same order as on screen, so the arrow keys step through it.
  let matches = $derived(boxes.flat().flatMap((s) => s.items));
  let activeCode = $derived(matches[active]?.iso3c);

  // Keep the entry reached with the arrow keys in view.
  function move(step) {
    active = Math.max(0, Math.min(active + step, matches.length - 1));
    list?.querySelector(`[data-code="${matches[active]?.iso3c}"]`)?.scrollIntoView({ block: 'nearest' });
  }

  function pick(country) {
    value = country.iso3c;
    query = '';
    open = false;
    input.blur();
  }

  function onkeydown(event) {
    if (event.key === 'ArrowDown') {
      move(1);
      event.preventDefault();
    } else if (event.key === 'ArrowUp') {
      move(-1);
      event.preventDefault();
    } else if (event.key === 'Enter' && matches[active]) {
      pick(matches[active]);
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
      bind:this={input}
      type="text"
      placeholder={current?.country ?? 'Choose a country or region'}
      aria-label="Choose a country or region"
      bind:value={query}
      onfocus={() => ((open = true), (active = 0))}
      oninput={() => ((open = true), (active = 0))}
      onblur={() => setTimeout(() => (open = false), 150)}
      {onkeydown}
    />
    <svg class="caret" viewBox="0 0 12 8" aria-hidden="true"><path d="M1 1l5 5 5-5" /></svg>
    {#if open}
      <!-- Pressing the mouse on a heading or a scrollbar must not take the
           focus from the input, which would close the list. -->
      <div
        class="list"
        role="listbox"
        tabindex="-1"
        aria-label="Countries and regions"
        bind:this={list}
        onmousedown={(event) => event.preventDefault()}
      >
        {#each boxes as sections (sections[0].type)}
          <div class="box" class:only={boxes.length === 1}>
            {#each sections as section (section.type)}
              <div class="heading" id="heading-{section.type}">{section.heading}</div>
              <ul role="group" aria-labelledby="heading-{section.type}">
                {#each section.items as country (country.iso3c)}
                  <li
                    role="option"
                    aria-selected={country.iso3c === value}
                    class:active={country.iso3c === activeCode}
                    data-code={country.iso3c}
                    onmousedown={() => pick(country)}
                  >
                    {country.country}
                  </li>
                {/each}
              </ul>
            {/each}
          </div>
        {:else}
          <div class="empty">No match</div>
        {/each}
      </div>
    {/if}
  </div>
</div>

<style>
  .select {
    display: inline-flex;
    flex-direction: column;
    gap: 0.35rem;
    width: min(440px, 100%);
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
  input:placeholder-shown {
    text-overflow: ellipsis;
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
  .list {
    position: absolute;
    z-index: 10;
    left: 0;
    right: 0;
    margin: 0.3rem 0 0;
    background: white;
    border-radius: 8px;
    box-shadow: 0 10px 30px rgba(16, 14, 43, 0.15);
    overflow: hidden;
  }
  .box {
    max-height: 200px;
    overflow-y: auto;
    padding-bottom: 0.3rem;
  }
  .box.only {
    max-height: 340px;
  }
  .box + .box {
    border-top: 1px solid var(--grey-light);
  }
  .heading {
    position: sticky;
    top: 0;
    padding: 0.5rem 1rem 0.3rem;
    background: white;
    font-size: 0.75rem;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    color: var(--grey);
  }
  ul {
    margin: 0;
    padding: 0;
    list-style: none;
  }
  li,
  .empty {
    padding: 0.45rem 1rem;
    cursor: pointer;
  }
  li {
    /* Room for the sticky heading when an entry scrolls into view. */
    scroll-margin-top: 2rem;
  }
  li.active,
  li:hover {
    background: var(--grey-lightest);
  }
  li[aria-selected='true'] {
    font-weight: 600;
  }
  .empty {
    color: var(--grey);
    cursor: default;
  }
</style>
