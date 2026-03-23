---
marp: true
theme: default
paginate: true
style: |
  section {
    font-family: 'Segoe UI', sans-serif;
    background: #0f1117;
    color: #f0f0f0;
  }
  h1 { color: #e63946; font-size: 2.2em; }
  h2 { color: #e63946; font-size: 1.6em; border-bottom: 2px solid #e63946; padding-bottom: 0.2em; }
  h3 { color: #a8dadc; }
  strong { color: #e63946; }
  em { color: #a8dadc; }
  table { width: 100%; border-collapse: collapse; font-size: 0.85em; }
  th { background: #e63946; color: white; padding: 6px 10px; }
  td { border-bottom: 1px solid #444; padding: 5px 10px; color: #f0f0f0; }
  tr:nth-child(even) td { background: #1e2130; }
  tr:nth-child(odd) td { background: #0f1117; }
  blockquote { border-left: 4px solid #e63946; padding-left: 1em; color: #a8dadc; font-style: italic; }
  .columns { display: grid; grid-template-columns: 1fr 1fr; gap: 2em; }
---

# The Streaming Paradox
## Fragmentation, Market Power & Licensing Intelligence

*JustWatch behavioral data · 8 EU markets · Nov 2025–Jan 2026*

**Team 5 — Berlin Data & AI Hackathon, March 2026**

---

## The Market Is Breaking Down

*Industry context — Matthew Ball, The Streaming Book (2023)*

| Signal | 2019 | 2022 |
|---|---|---|
| Monthly churn rate | 3.04% | **5.15%** |
| Avg. subscriber tenure | 33 months | **19.3 months** |
| US subscription cancellations/year | 73M | **100M** (+27M YoY) |

- **~20% of subscribers** churned 3+ services in 2 years — and rising every month
- Gross adds-to-cancels ratio collapsed: **3.0 → 1.55** — deceleration is structural
- Streaming is still only **30% of US video time** after 30 years — this is happening in a still-maturing market

> The streaming wars aren't over. They're entering the attrition phase.

---

## Three Acts. One Story.

```
Act 1 — The Streaming Wars
  Who's winning in Europe? Who's bleeding?

Act 2 — The Fragmentation Tax
  What does fragmentation cost users — and what does it hide?

Act 3 — JustWatch Licensing Intelligence
  Where should JustWatch place its first licensing bets?
```

*Data: JustWatch clickout events · dbt models on Snowflake · Cortex AI enrichment*

---

## Act 1 — The Streaming Wars

### Germany, December 2025

| Provider | Type | Clickouts | Market Share | WoW Growth |
|---|---|---|---|---|
| Amazon Prime Video | free | 163,459 | 17.0% | **+7.6%** |
| Amazon Prime Video | flatrate | 39,519 | 4.1% | -7.8% |
| Plex Player | free | 27,821 | 5.8% | -7.7% |
| Netflix | flatrate | 22,302 | 4.6% | **-17.1%** |
| Apple TV Store | rent | 19,226 | 4.0% | -1.5% |
| Disney+ | flatrate | 11,473 | 2.4% | **+1.3%** |

- **17 of 20 providers** show negative week-over-week growth
- Netflix: steepest decline among major flatrate providers (-17.1%)
- Disney+ is the **only growing subscription service**

---

## Act 1 — EU Market Comparison

*T2 data · 8 EU markets · top provider per market*

| Market | #1 Provider | Clickouts | #2 Provider | Notable |
|---|---|---|---|---|
| FR | Amazon free | 239,186 | Plex free | Netflix not in top 5 |
| DE | Amazon free | 178,663 | Amazon flatrate | Plex #3 |
| ES | Amazon free | 178,623 | Amazon flatrate | Movistar+ #4 |
| GB | Amazon free | 156,705 | Apple TV rent | Tubi TV #4 |
| IT | **JustWatch TV** | 207,763 | Amazon free | Only market Amazon loses |
| NL | Amazon free | 6,331 | Netflix | KPN #4 |
| PL | Amazon free | 7,837 | CANAL+ | Local players matter |

> Amazon's free tier wins every EU market except Italy — where JustWatch TV is #1.

---

## Act 1 — The Structural Shift

**What the data tells us:**

- Amazon wins via **bundle** (Prime membership = free streaming) — not content quality
- Netflix is losing the **volume war** even in markets it built — absent from FR and GB top 5
- TVOD: **Apple TV Store** leads rent and buy in every major EU market
- **Local champions** persist: Movistar+ (ES), KPN (NL), CANAL+/Player (PL)

**The lock-in paradox:**
Netflix holds 1/3 the industry average churn globally — but only where it has must-watch content.
In markets without that content, it's bleeding.

> The winner of the streaming wars isn't the best platform. It's the one bundled with something you already pay for.

---

## Act 2 — The Fragmentation Tax

*Germany · Nov–Jan 2026 · clickout events only*

| Segment | All users | Logged-in | Returning |
|---|---|---|---|
| 1 provider | 81% | 50% | 22% |
| 2 providers | 13% | 21% | 38% |
| **3+ providers** | **6%** | **29%** | **40%** |

- The 81% single-provider rate includes anonymous one-time visitors
- Among logged-in users: **1 in 3** manages 3+ subscriptions
- Among returning users: **2 in 5**

---

## Act 2 — What does fragmentation cost users?

- Users with 3+ subscriptions pay for access to a catalog no single provider has assembled
- The cost isn't only financial — it's the overhead of managing multiple subscriptions to find content
- Among logged-in users, **29% maintain 3+ subscriptions** — this is the segment absorbing that cost

---

## Act 2 — What does it hide?

- The 81% all-user rate masks the behaviour of engaged users: **50% of logged-in users use only 1 provider**
- That's still fragmentation pressure — half of JustWatch's core users are on a single provider and not finding everything they search for
- **200+ providers** in Germany compete for users who are, by definition, already looking beyond their current subscription

---

## Act 2 — EU Fragmentation

*% users with 3+ providers · T3 · Nov–Jan 2026*

| Market | All users | Logged-in |
|---|---|---|
| **DE** | 5.6% | **28.7%** |
| AT | 4.4% | 25.0% |
| NL | 10.4% | 22.5% |
| GB | 4.2% | 21.3% |
| ES | 4.5% | 19.1% |
| IT | 3.6% | 17.7% |
| FR | 3.0% | 16.5% |
| PL | 3.7% | 8.9% |

- NL leads on all-users — DE leads among logged-in users
- NL's high all-user rate likely reflects anonymous comparison shopping, not committed multi-subscribers

---

## Act 3 — How We Built the Signal

*Three steps, one output: a ranked list of titles worth licensing*

**Step 1 — Filter users**
Not all JustWatch traffic is equal. Anonymous one-time visitors (often from search engines) inflate demand counts. We filter to **logged-in users** — people with an account, returning to JustWatch intentionally.

**Step 2 — Score titles**
For each title, we combine:
- Unique logged-in users who clicked out to a provider
- Watchlist adds (intent without a provider yet)
- Cross-market reach (how many markets show demand)

**Step 3 — Separate monetization type**
- **AVOD** — passive demand, low purchase intent → ad-supported model
- **TVOD** — active rent/buy clicks → transactional model
- **UNDERSERVED** — demand exists, no streaming offer does

---

## Act 3 — Licensing Intelligence

*Where should JustWatch place its first bets as a new streaming platform?*

- **21,847 titles scored** on user demand, market reach, and monetization signal
- Scored across 4 categories: AVOD, TVOD, BOTH, UNDERSERVED
- Priority score combines: unique users, watchlist adds, cross-market reach, IMDb
- Demand signal filtered to **logged-in users** — removes SEO landing traffic, keeps genuine intent

---

## Act 3 — The Signal and Its Limit

*What the data can and cannot tell us*

- Logged-in user clickouts identify titles with genuine, intentional demand
- The data does not know which titles are available for licensing
- Platform originals (Netflix, Amazon, HBO) appear in the demand signal — they are not acquirable
- High-demand titles tied to a single platform are invisible to competitors — but visible to JustWatch

**What this means for a licensing product:**
- Step 1: rank titles by logged-in demand signal
- Step 2: cross-reference with rights availability — which titles have no streaming home?
- JustWatch already has step 2: the UNDERSERVED list is exactly that cross-reference

---

## Act 3 — TVOD Candidates

*Rent/buy intent · filtered to logged-in users*

| Title | All users | Logged-in | % Logged-in |
|---|---|---|---|
| One Battle After Another | 5.4k | 1,522 | 28% |
| Wicked | 5.9k | 745 | 13% |
| Parks and Recreation | 1.5k | 461 | 32% |
| The Naked Gun | 1.2k | 410 | 33% |
| MobLand | 0.7k | 322 | **44%** |

- MobLand: #116 on all-users, #18 on logged-in — smallest audience, most intentional
- Chainsaw Man (#8 all-users) drops to #36 on logged-in — lower genuine purchase intent than it appeared

---

## Act 3 — Underserved Titles

*User demand exists. No streaming offer does.*

| Title | Markets |
|---|---|
| Supergirl | 10 |
| Stranger Things: Tales from '85 | 8 |
| Sharper | 7 |
| Agatha Christie's Seven Dials | 5 |
| Untitled Batman Sequel | 5 |
| Dune: Part Three | 4 |

- 19 titles total with measurable demand and no current licensing deal
- Several titles have no IMDb score — demand signal precedes release

---

## The Business Case

- JustWatch observes demand across **100+ markets** before licensing deals are made
- Underserved titles represent content gaps that are visible in user behavior but not in any provider's catalog
- A new platform can use this signal to acquire rights where competitors are not yet looking

**Why this is unique:**
- Every other platform sees demand *after* content is licensed
- JustWatch sees intent signals *before* the deal — across 45M users in 100+ markets
- The UNDERSERVED list is a **pre-licensing intelligence product** nobody else can offer

**Licensing score formula:**
```
priority = (avod_signal × 0.35 + tvod_signal × 0.35 + cross_market_reach × 10)
           / cost_proxy
```
Transparent · explainable · built on real user behavior

---

## Summary

| Act | Finding | Implication |
|---|---|---|
| Streaming Wars | Amazon wins via bundle. Netflix bleeding. Disney+ only grower. | Subscription model alone is not enough |
| Fragmentation | 82% use 1 provider — because they churn, not because they're satisfied | Fragmentation drives cancellations, not multi-subs |
| Licensing | 19 titles with demand and no streaming home | First-mover advantage, pre-deal intelligence |

**Stack:** JustWatch events → Snowflake → dbt → Lightdash · Cortex AI rationale generation

*Data: T1 (Germany, 9.2M events) + T2 (8 EU markets, 40M events) · Dec 2025*

---

## Thank You

**Team 5**

*Berlin Data & AI Hackathon · March 23, 2026*
*Snowflake Office Berlin*

Data: JustWatch · Compute: Snowflake · BI: Lightdash · AI: Snowflake Cortex
