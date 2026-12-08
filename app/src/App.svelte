<script>
  import { loadCore, loadCountry } from './lib/data.js';
  import { makeContext } from './lib/context.js';
  import Hero from './lib/sections/Hero.svelte';
  import Story1 from './lib/sections/Story1.svelte';
  import Story2 from './lib/sections/Story2.svelte';
  import Story3 from './lib/sections/Story3.svelte';
  import Story4 from './lib/sections/Story4.svelte';
  import Story5 from './lib/sections/Story5.svelte';
  import Explore from './lib/sections/Explore.svelte';
  import Closing from './lib/sections/Closing.svelte';

  // Selected country and pace, shared by every section. The country can be
  // set in the link, e.g. ?country=BRA.
  let iso = $state(new URLSearchParams(location.search).get('country')?.toUpperCase() ?? 'IND');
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

  let ctx = $derived(core && country ? makeContext(country, core, pace) : null);
</script>

{#if error}
  <p class="status">Could not load the data: {error}</p>
{:else if !core || !ctx}
  <p class="status">Loading…</p>
{:else}
  <main>
    <Hero countries={core.countries} {ctx} bind:iso />
    <Story1 {core} {ctx} />
    <Story2 {core} {ctx} />
    <Story3 {country} {ctx} />
    <Story4 {ctx} bind:pace />
    <Story5 {ctx} />
    <Explore {core} {country} {ctx} bind:iso bind:pace />
    <Closing />
  </main>
{/if}

<style>
  .status {
    padding: 4rem;
    text-align: center;
    color: var(--grey);
  }
</style>
