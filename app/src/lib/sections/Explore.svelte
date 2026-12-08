<script>
  import CountrySelect from '../CountrySelect.svelte';
  import PaceToggle from '../PaceToggle.svelte';
  import PathChart from '../charts/PathChart.svelte';
  import GainsChart from '../charts/GainsChart.svelte';
  import ChapterHead from './ChapterHead.svelte';
  import { explore, assumptions } from '../copy.js';
  import { pct, num } from '../format.js';

  let { core, country, ctx, iso = $bindable(), pace = $bindable() } = $props();

  let m = $derived(ctx.pace.milestones);
  let oecdCard = $derived(
    ctx.aboveOecd ? 'Already above' : m.year_oecd_average ? String(m.year_oecd_average) : 'After 2200'
  );
  let cards = $derived([
    { label: 'Test score in 2050', value: num(m.hlo_2050), sub: `from ${num(ctx.hlo)} in 2025` },
    { label: 'Reaches the current OECD average', value: oecdCard, sub: `OECD average: ${num(ctx.oecd)}` },
    {
      label: 'GDP per capita gain',
      value: `${pct(ctx.pace.at(2050, 'gdp_capital'), 1)} / ${pct(ctx.pace.at(2060, 'gdp_capital'), 1)}`,
      sub: 'in 2050 / 2060'
    },
    { label: 'Long-run gain', value: pct(ctx.pace.long_run_gain), sub: 'once all workers and capital have adjusted' }
  ]);
</script>

<section class="explore">
  <ChapterHead eyebrow={explore.eyebrow} title={explore.title}>
    <p class="intro">{explore.intro}</p>
  </ChapterHead>

  <div class="panel">
    <div class="controls">
      <CountrySelect countries={core.countries} bind:value={iso} />
      <PaceToggle bind:value={pace} />
    </div>

    {#if ctx.frontier}
      <p class="frontier">
        {ctx.name} already scores {num(ctx.hlo)}, at the edge of what fast improvers have been observed to
        achieve, so the paths here show no further gain.
      </p>
    {/if}

    <div class="cards">
      {#each cards as card}
        <div class="card">
          <span class="card-label">{card.label}</span>
          <span class="card-value">{card.value}</span>
          <span class="card-sub">{card.sub}</span>
        </div>
      {/each}
    </div>

    <div class="charts">
      <figure>
        <figcaption>Test scores along each pace</figcaption>
        <div class="frame">
          <PathChart
            years={country.path_years}
            paces={country.paces}
            start={ctx.hlo}
            history={ctx.history}
            emphasize={pace}
            oecd={ctx.oecd}
            ceiling={ctx.ceiling}
          />
        </div>
      </figure>
      <figure>
        <figcaption>Wages and GDP per capita at the {ctx.paceInfo.name.toLowerCase()} pace</figcaption>
        <div class="frame">
          <GainsChart rows={ctx.pace.results} longRun={ctx.pace.long_run_gain} />
        </div>
      </figure>
    </div>

    <div class="assumptions">
      <h3>{assumptions.title}</h3>
      <dl>
        {#each assumptions.items as [term, detail], i}
          <div class:highlight={i === 0}>
            <dt>{term}</dt>
            <dd>
              {#if i === 0}<b>{ctx.paceInfo.name} ({ctx.paceInfo.percentile}).</b>{/if}
              {detail}
            </dd>
          </div>
        {/each}
      </dl>
    </div>
  </div>
</section>

<style>
  .explore {
    background: var(--grey-lightest);
    padding-bottom: 6rem;
  }
  .intro {
    font-size: 1.15rem;
    line-height: 1.6;
    margin-top: 1rem;
  }
  .panel {
    max-width: 1280px;
    margin: 0 auto;
    padding: 0 2rem;
  }
  .controls {
    display: flex;
    gap: 2rem;
    flex-wrap: wrap;
    align-items: flex-end;
    margin-bottom: 1.5rem;
  }
  .frontier {
    background: white;
    border-left: 4px solid var(--copper);
    padding: 0.9rem 1.2rem;
    border-radius: 6px;
  }
  .cards {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    gap: 1rem;
    margin-bottom: 1.5rem;
  }
  .card {
    background: white;
    border-radius: 10px;
    padding: 1.1rem 1.3rem;
    display: flex;
    flex-direction: column;
    gap: 0.25rem;
    box-shadow: 0 4px 16px rgba(16, 14, 43, 0.05);
  }
  .card-label {
    font-size: 0.8rem;
    font-weight: 600;
    letter-spacing: 0.05em;
    text-transform: uppercase;
    color: var(--grey);
  }
  .card-value {
    font-size: 2rem;
    font-weight: 700;
    color: var(--navy);
  }
  .card-sub {
    font-size: 0.85rem;
    color: var(--grey);
  }
  .charts {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(420px, 1fr));
    gap: 1rem;
  }
  figure {
    margin: 0;
    background: white;
    border-radius: 10px;
    padding: 1.2rem 1rem 0.5rem;
    box-shadow: 0 4px 16px rgba(16, 14, 43, 0.05);
  }
  figcaption {
    font-weight: 700;
    font-size: 1.05rem;
    padding-left: 0.5rem;
  }
  .frame {
    height: 440px;
  }
  .assumptions {
    margin-top: 2rem;
    background: white;
    border-radius: 10px;
    padding: 1.5rem 1.8rem;
  }
  h3 {
    margin: 0 0 1rem;
    font-size: 1.3rem;
  }
  dl {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
    gap: 1rem 2rem;
    margin: 0;
  }
  dl > div {
    border-top: 2px solid var(--grey-lightest);
    padding-top: 0.7rem;
  }
  dl > div.highlight {
    border-top-color: var(--accent);
  }
  dt {
    font-weight: 700;
    margin-bottom: 0.2rem;
  }
  dd {
    margin: 0;
    line-height: 1.5;
    color: #3c3a55;
  }
  @media (max-width: 600px) {
    .charts {
      grid-template-columns: 1fr;
    }
    .frame {
      height: 360px;
    }
  }
</style>
