# Hackathon Plan — Streaming Fragmentation & JustWatch Licensing Intelligence

**The narrative:**
> The streaming market is fragmented by design — studios and providers use exclusivity to force multi-subscriptions.
> We'll show who's winning the streaming wars, who's responsible for fragmentation, and where JustWatch
> should place its first licensing bets as a new streaming platform.

Three acts. One story. Clear business punchline.

---

## Industry Context
*Key stats from Matthew Ball's streaming research — use these as opening slide ammunition.*

**The market is breaking down:**
- Industry churn hit **5.15%/month** in 2022 — nearly **double** the 2019 rate of 3.04%
- Average subscriber tenure dropped from **33 months → 19.3 months**
- US households cancelled **100M subscriptions in 2022** (+27M YoY) — the great streaming correction

**Fragmentation is the cause:**
- **~20% of subscribers** churned 3+ services in the last 2 years — and the share was rising every month with no reversals
- The gross adds-to-cancels ratio collapsed to **1.55** (from 3.0+ in earlier years)
- Streaming is still only **30% of US video time** after 30 years — fragmentation is happening in a still-maturing market

**Lock-in works when you have it:**
- Netflix holds **21% of US streaming time** — yet has only **1/3 the industry average churn** → owning must-watch content = pricing power
- Netflix + Amazon once held **76% of global streaming demand** (2017 peak); Netflix has lost **~0.9% share per quarter** since the fragmentation wars began

**TVOD is an underused lever:**
- Amazon's digital TVOD share grew from ~17% (2012) to **40%** by 2020 — in a market that grew 5x
- Peacock lost **$144 for every $100 in revenue** (Q4 2022) — SVOD without differentiated content is a cash incinerator

*Source: [The Streaming Book](https://www.thestreamingbook.com/) by Matthew Ball, 2023*

---

## Act 1 — The Streaming Wars (challenge #3)

*Who's winning? Who's vulnerable?*

**Provider market share by country**
- Clickout volume per provider per market (T2/T3 for EU comparison)
- Split by monetization type: SVOD (`flatrate`) vs AVOD (`free`/`ads`) vs TVOD (`rent`/`buy`)
- Week-over-week momentum: is a provider gaining or losing share? (velocity matters more than snapshot)
- Which providers rely on catalog depth vs a few tent-pole titles? (concentration risk)

**The "can't cancel" provider per country**
- For each user: which single provider covers the most of their engaged titles?
- Aggregate to market level → the provider with the highest "wallet share" per user has the most pricing power
- This is a metric JustWatch could actually publish — nobody else has this data

**Studio concentration**
- Map clickouts upstream: provider → title → production company (via OBJECTS)
- Which studio's content is responsible for locking users into specific subscriptions?
- Disney/Marvel titles on Disney+, Warner on Max, etc. — show this as a dependency graph or treemap

---

## Act 2 — The Fragmentation Index (original angle)

*How broken is the experience for users?*

**Subscription fragmentation score**
- Per user: count distinct providers needed to cover all their clickout + watchlist titles
- Median fragmentation score per country → "the average German user needs N subscriptions"
- Trend: is fragmentation getting worse week over week? (T3 gives 3 months)

**The most fragmenting titles**
- Titles that are exclusively available on one provider AND have high cross-user demand
- These are the "lock-in weapons" — the titles studios use to force subscriptions
- Rank by: (unique users interested) × (provider exclusivity score)

**Genre fragmentation**
- Which genres are most spread across providers? (horror, sci-fi, anime tend to be scattered)
- Which genres are concentrated? (family/animation is mostly Disney)
- Insight: if you want to serve a genre audience, which genres have the weakest incumbent?

---

## Act 3 — JustWatch Licensing Intelligence (challenge #6)

*Where should JustWatch place its first bets as a new streaming platform?*

This is the punchline. Acts 1–2 set up the context; this answers "so what?"

**AVOD candidates — the "should-be-free" titles**
- High engagement (clicks, watchlist adds, trailer plays) + no or weak AVOD offer currently
- Proxy signals: `watchlist_add` volume without subsequent `flatrate`/`free` clickout = frustrated demand
- Filter to older titles (release_year < 2022) — cheaper to license, catalog rights more available
- These are titles users want to watch casually, won't pay for transactionally, but would watch with ads

**TVOD candidates — clear rent/buy intent**
- Titles with strong `rent`/`buy` clickout volume — direct transactional demand signal
- Cross-check: high TVOD intent + recent release (still in distribution window) = licensing opportunity
- Use IMDB score + release recency as cost proxies: high score + recent = expensive, lower score + older = value

**Cross-market licensing ROI**
- Titles with strong demand across 3+ EU markets (T2/T3) are better licensing value than single-market hits
- A title popular only in DE costs the same to license but reaches fewer potential viewers
- Build a simple score: `cross_market_demand / estimated_licensing_cost_proxy`

**The underserved demand gap**
- Titles with high user engagement (clicks, watchlist) but zero clickout offers in a given market
- = content users want that nobody is monetizing locally
- This is where a new entrant like JustWatch can move fast without competing on price

**Licensing priority model (simple scoring)**
```
score = (avod_demand_signal * 0.4)
      + (tvod_demand_signal * 0.3)
      + (cross_market_reach * 0.2)
      + (supply_gap_score * 0.1)

cost_proxy = imdb_popularity_score * recency_factor * (1 if US_studio else 0.5)

priority = score / cost_proxy
```
Not a real ML model — a transparent, explainable scoring formula. Easier to defend in a presentation.

**Deliverable: Licensing Brief (two formats)**

*Format A — Lightdash dashboard* (`mart_licensing_candidates` + `mart_licensing_briefs`):
- Big number tiles: total AVOD candidates / TVOD candidates / Underserved titles
- Filterable table: filter by `recommendation_type`, sort by `overall_priority_score`
- Bar chart: top 10 AVOD candidates by `avod_priority_score`
- Bar chart: top 10 TVOD candidates by `tvod_priority_score`
- Scatter plot: `cost_proxy` (x) vs `overall_priority_score` (y) — sweet spot = top-left
- Text tiles: Cortex-generated rationale per top title (from `mart_licensing_briefs`)

*Format B — Static HTML micro-site* (the "wow" moment for the presentation):
```bash
# after dbt run --select mart_licensing_briefs
python generate_licensing_brief.py --connection hackathon --team <N> --out brief.html
# open brief.html in browser — dark-themed card grid, filterable by AVOD/TVOD/BOTH/UNDERSERVED
```
Each card shows: title, year, IMDb score, markets demanded, priority scores, and a Cortex AI pitch.
Opens in any browser — no server needed. Share via file or screenshot during presentation.

---

## Bonus — Cortex AI enrichment (last hour, if time allows)

**Genre reclassification**
- TMDB genres are broad. Use `CORTEX.COMPLETE` to reclassify titles into streaming-native categories:
  "Comfort Rewatch", "Date Night", "Prestige Drama", "Binge Trap", "Background TV"
- Apply to AVOD/TVOD candidate lists → richer story for licensing pitch

**Auto-generated market brief**
- Feed aggregated results per country into `CORTEX.COMPLETE` to generate a one-paragraph
  "streaming market intelligence brief" per country
- Display in Lightdash as a text tile next to the charts → makes the dashboard feel like a live product

---

## dbt Model Structure

```
models/
├── base/                          # already in template — don't touch
│   ├── base_events_t1.sql
│   ├── base_objects.sql
│   └── base_packages.sql
│
├── staging/
│   ├── stg_events.sql             # bot filter + dedup + JSON unnesting
│   ├── stg_objects.sql            # flatten genres, production_countries
│   └── stg_clickouts.sql         # clickout events only, with provider join
│
├── intermediate/
│   ├── int_provider_market_share.sql     # clickouts per provider/country/week
│   ├── int_user_fragmentation.sql        # providers needed per user
│   └── int_title_demand_signals.sql      # engagement scores per title
│
└── marts/
    ├── mart_streaming_wars.sql           # Act 1 — provider competition
    ├── mart_fragmentation_index.sql      # Act 2 — fragmentation scores
    └── mart_licensing_candidates.sql     # Act 3 — AVOD/TVOD priority list
```

Build in this order: staging → intermediate → marts. Run `dbt test` after each layer.

---

## Execution Plan (8 hours)

| Time | Task |
|---|---|
| 09:00–09:30 | Setup: CLI, connection, first T1 query — verify data access |
| 09:30–10:30 | Explore T1: event breakdown, top titles, provider counts — get a feel for the data |
| 10:30–11:30 | Build staging models: bot filter, dedup, JSON flatten, clickout join |
| 11:30–13:00 | Act 1 — streaming wars queries + intermediate models |
| 13:00–13:30 | Lunch — let dbt run |
| 13:30–14:30 | Act 2 — fragmentation index, scale to T2/T3 |
| 14:30–16:00 | Act 3 — licensing candidates, scoring model |
| 16:00–16:45 | Lightdash dashboard — 4-5 charts + market brief text tiles |
| 16:45–17:00 | Cortex enrichment if time allows, otherwise narrative polish |
| 17:00 | Presentations |

---

## Key differentiators vs other teams

- **Studio-level analysis** — most teams will stop at provider. Going upstream to the studio is the industry knowledge play.
- **Fragmentation as a metric** — nobody else will frame it this way; it's JustWatch's own product thesis turned into a number
- **Scoring formula over ML** — transparent and defensible, builds in 30 minutes, tells a cleaner story
- **dbt project structure** — clean layered models while others have raw SQL soup
- **The punchline is actionable** — "license these 20 titles first, here's why" is a real business recommendation

---

## Data tables to use

| Model | Tables |
|---|---|
| Streaming wars | T1 prototype → T2 for EU comparison → T3 for trend line |
| Fragmentation index | T1 prototype → T3 for 3-month trend |
| Licensing candidates | T2/T3 for cross-market demand, OBJECTS for metadata |
| Cortex enrichment | OBJECTS only (title descriptions) |
