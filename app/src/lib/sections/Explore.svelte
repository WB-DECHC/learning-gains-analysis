<script>
  import CountrySelect from '../CountrySelect.svelte';
  import PaceToggle from '../PaceToggle.svelte';
  import PathChart from '../charts/PathChart.svelte';
  import GainsChart from '../charts/GainsChart.svelte';
  import { downloadScoresCsv, downloadGainsCsv, downloadChartPng } from '../download.js';
  import { explore, assumptions, Subject, groupLabel, groupNote } from '../copy.js';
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
    { label: 'Long-run gain', value: pct(ctx.pace.long_run_gain), sub: 'at every pace, once scores reach 550 and all workers and capital have adjusted' }
  ]);

  let pathFrame = $state();
  let gainsFrame = $state();
  let gainsTitle = $derived(`Wages and GDP per capita at the ${ctx.paceInfo.name.toLowerCase()} pace`);
  const savePng = (frame, name, title) =>
    downloadChartPng(
      frame.querySelector('svg'),
      `${name}_${ctx.iso}.png`,
      `${ctx.name}: ${title}`,
      ctx.isGroup ? groupLabel(ctx) : null
    );
</script>

<section class="explore">
  <header class="head">
    <span class="eyebrow">{explore.eyebrow}</span>
    <h2>{explore.title}</h2>
    <p class="intro">{explore.intro}</p>
  </header>

  <div class="panel">
    <div class="controls">
      <CountrySelect countries={core.countries} bind:value={iso} />
      <PaceToggle bind:value={pace} />
    </div>

    {#if ctx.isGroup}
      <div class="group">
        <p>{groupNote(ctx)}</p>
        <details>
          <summary>Countries included ({ctx.members.length})</summary>
          <p>{ctx.members.join('; ')}</p>
        </details>
      </div>
    {/if}

    {#if ctx.frontier}
      <p class="frontier">
        {Subject(ctx)} already scores {num(ctx.hlo)}, at the edge of what fast improvers have been observed to
        achieve, so the paths here show no further gain.
      </p>
    {/if}

    <div class="cards">
      {#each cards as card}
        <div class="card">
          <span class="card-label">{card.label}</span>
          <span class="card-value" class:words={/[a-z]/i.test(card.value)}>{card.value}</span>
          <span class="card-sub">{card.sub}</span>
        </div>
      {/each}
    </div>

    <div class="charts">
      <figure>
        <div class="fighead">
          <figcaption>Test scores along each pace</figcaption>
          <button class="dl" onclick={() => savePng(pathFrame, 'test_scores', 'Test scores along each pace')}>PNG</button>
        </div>
        <div class="frame" bind:this={pathFrame}>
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
        <div class="fighead">
          <figcaption>{gainsTitle}</figcaption>
          <button class="dl" onclick={() => savePng(gainsFrame, 'wages_gdp', gainsTitle)}>PNG</button>
        </div>
        <div class="frame" bind:this={gainsFrame}>
          <GainsChart
            rows={ctx.pace.results}
            visible={['entrant_wage_gain', 'workforce_gain', 'gdp_capital']}
            labels={{ gdp_capital: 'GDP per capita' }}
            longRun={ctx.pace.long_run_gain}
          />
        </div>
      </figure>
    </div>

    <div class="downloads">
      <span class="dl-label">Download data for {ctx.name}, all three paces (CSV)</span>
      <button class="dl" onclick={() => downloadScoresCsv(country, ctx)}>Test scores, 2010-2100</button>
      <button class="dl" onclick={() => downloadGainsCsv(country, ctx)}>Wages and GDP per capita, 2026-2100</button>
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
    min-height: calc(100vh - var(--bar));
  }
  .head {
    max-width: 1280px;
    margin: 0 auto;
    padding: 2.5rem 2rem 1.5rem;
  }
  .eyebrow {
    font-size: 0.85rem;
    font-weight: 700;
    letter-spacing: 0.12em;
    text-transform: uppercase;
    color: var(--copper);
  }
  .head h2 {
    font-size: clamp(1.6rem, 3vw, 2.2rem);
    margin: 0.3rem 0 0.4rem;
    color: var(--navy);
  }
  .intro {
    font-size: 1.05rem;
    line-height: 1.6;
    margin: 0;
    max-width: 760px;
    color: #3c3a55;
  }
  .fighead {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 1rem;
  }
  .dl {
    font: inherit;
    font-size: 0.85rem;
    font-weight: 600;
    color: var(--navy);
    background: white;
    border: 1px solid var(--grey-light);
    border-radius: 6px;
    padding: 0.35rem 0.8rem;
    cursor: pointer;
  }
  .dl::before {
    content: '↓ ';
  }
  .dl:hover {
    border-color: var(--navy);
  }
  .downloads {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 0.75rem;
    margin-top: 1rem;
  }
  .dl-label {
    font-size: 0.9rem;
    color: #3c3a55;
    margin-right: 0.5rem;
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
  .group {
    margin-bottom: 1.5rem;
    max-width: 860px;
    font-size: 0.95rem;
    line-height: 1.55;
    color: #3c3a55;
  }
  .group p {
    margin: 0 0 0.4rem;
  }
  .group summary {
    font-weight: 600;
    color: var(--navy);
    cursor: pointer;
  }
  .group details p {
    margin-top: 0.4rem;
  }
  .frontier {
    background: white;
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
    background: linear-gradient(160deg, #ffffff 0%, #f7efe7 100%);
    border: 1px solid #efe1d3;
    border-radius: 10px;
    padding: 1.2rem 1.4rem;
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
    color: var(--copper);
  }
  .card-value {
    font-size: 2.4rem;
    font-weight: 700;
    color: var(--navy);
  }
  .card-value.words {
    font-size: 1.7rem;
    line-height: 1.35;
  }
  .card-sub {
    font-size: 0.85rem;
    color: var(--grey);
  }
  .charts {
    display: grid;
    grid-template-columns: 1fr;
    gap: 1.25rem;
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
    height: 460px;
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
