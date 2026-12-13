<script>
  import { loadCore, loadCountry } from './lib/data.js';
  import { makeContext } from './lib/context.js';
  import Hero from './lib/sections/Hero.svelte';
  import Story2 from './lib/sections/Story2.svelte';
  import Story3 from './lib/sections/Story3.svelte';
  import Story4 from './lib/sections/Story4.svelte';
  import Story5 from './lib/sections/Story5.svelte';
  import Explore from './lib/sections/Explore.svelte';
  import Closing from './lib/sections/Closing.svelte';
  import Methodology from './lib/sections/Methodology.svelte';
  import TabBar from './lib/TabBar.svelte';
  import { track } from './lib/analytics.js';
  import { paceById } from './lib/theme.js';

  // Three views of the page; the view can be set in the link, e.g. ?tab=explore.
  const tabs = [
    { id: 'story', label: 'The story' },
    { id: 'explore', label: 'Dashboard' },
    { id: 'methodology', label: 'Methodology' }
  ];
  const params = new URLSearchParams(location.search);
  let tab = $state(tabs.some((t) => t.id === params.get('tab')) ? params.get('tab') : 'story');
  const goTo = (id) => (tab = id);

  // Selected country (or region) and pace, shared by every section. It can be
  // set in the link, e.g. ?country=BRA, or ?country=SSF for a region.
  let iso = $state(params.get('country')?.toUpperCase() ?? 'IND');
  let pace = $state('q75');

  let core = $state(null);
  let country = $state(null);
  let error = $state(null);

  loadCore()
    .then((d) => {
      core = d;
      if (!d.countries.some((c) => c.iso3c === iso)) iso = 'IND';
    })
    .catch((e) => (error = e.message));

  $effect(() => {
    const wanted = iso;
    loadCountry(wanted)
      .then((d) => {
        if (wanted === iso) country = d;
      })
      .catch((e) => (error = e.message));
    const url = new URL(location.href);
    url.searchParams.set('country', wanted);
    history.replaceState(null, '', url);
  });

  // Each view opens at the top, and the link records it.
  $effect(() => {
    const url = new URL(location.href);
    url.searchParams.set('tab', tab);
    history.replaceState(null, '', url);
    window.scrollTo(0, 0);
    track('tab_view', { tab });
  });

  // Analytics: country and pace choices after the page has loaded (the
  // first run of each effect is the starting value, not a choice).
  let firstCountry = true;
  $effect(() => {
    const chosen = iso;
    if (firstCountry) firstCountry = false;
    else track('country_select', { country: chosen });
  });
  let firstPace = true;
  $effect(() => {
    const chosen = paceById[pace].name.toLowerCase();
    if (firstPace) firstPace = false;
    else track('pace_select', { pace: chosen });
  });

  let ctx = $derived(core && country ? makeContext(country, core, pace) : null);
</script>

{#if error}
  <p class="status">Could not load the data: {error}</p>
{:else if !core || !ctx}
  <p class="status">Loading…</p>
{:else}
  <TabBar {tabs} bind:value={tab} />
  <main>
    {#if tab === 'story'}
      <Hero countries={core.countries} {ctx} bind:iso {goTo} />
      <Story2 {core} {ctx} />
      <Story3 {country} {ctx} />
      <Story4 {ctx} bind:pace />
      <Story5 {country} {ctx} />
      <Closing {goTo} />
    {:else if tab === 'explore'}
      <Explore {core} {country} {ctx} bind:iso bind:pace />
    {:else}
      <Methodology />
    {/if}
  </main>
{/if}

<style>
  .status {
    padding: 4rem;
    text-align: center;
    color: var(--grey);
  }
</style>
