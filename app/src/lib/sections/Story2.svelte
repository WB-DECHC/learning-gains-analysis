<script>
  import Scroller from '../Scroller.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import SpellsScatter from '../charts/SpellsScatter.svelte';
  import { story2 } from '../copy.js';
  import { COPPER } from '../theme.js';

  let { core, ctx } = $props();
  let step = $state(0);
  let text = $derived(story2(ctx));

  const peru = [
    { iso3c: 'PER', test: 'PISA', start_year: 2009, label: 'Peru, PISA 2009-15', color: COPPER, dy: 24 },
    { iso3c: 'PER', test: 'PISA', start_year: 2012, label: 'Peru, PISA 2012-18', color: COPPER, dy: -14 }
  ];
  const outliers = [
    { iso3c: 'QAT', test: 'TIMSS', start_year: 2007, label: 'Qatar, TIMSS 2007-15' },
    { iso3c: 'ZAF', test: 'TIMSS', start_year: 2003, label: 'South Africa, TIMSS 2003-15', dy: 24 },
    { iso3c: 'CMR', test: 'PASEC', start_year: 2006, label: 'Cameroon, PASEC 2006-19', anchor: 'end', dx: -10 },
    { iso3c: 'MYS', test: 'TIMSS', start_year: 2003, label: 'Malaysia, TIMSS 2003-11', dy: 24 }
  ];
  let highlights = $derived(step === 2 ? peru : step === 3 ? [...peru, ...outliers] : []);
</script>

<ChapterHead eyebrow={text.eyebrow} title={text.title} />
<Scroller steps={text.steps} bind:step>
  {#snippet graphic()}
    <SpellsScatter
      spells={core.spells}
      curve={core.curve}
      showDots={step >= 1}
      {highlights}
      showPaces={step >= 4}
      marker={step >= 5 ? ctx.hlo : null}
      markerLabel="{ctx.name}: {Math.round(ctx.hlo)}"
    />
  {/snippet}
</Scroller>
