# Slide Helper — The Streaming Paradox

One line per slide: what to say, what the data is, what question it answers.

---

## Slide 1 — Title

**Say:** "We looked at JustWatch behavioral data — 45 million users across 100 markets. We built three analyses. Each one answers a different question about where the streaming market is heading."

No data on this slide. It's orientation.

---

## Slide 2 — The Market Is Breaking Down

**Say:** "Before we get into our data, here's the macro context. Churn has nearly doubled since 2019. The average subscriber now lasts 19 months, down from 33. This isn't a blip — it's a structural shift."

**Source:** Matthew Ball, *The Streaming Book* (2023). These are US numbers — set that expectation.

**Why it's here:** grounds the rest of the presentation. Act 1 (market share) and Act 2 (fragmentation) are the EU-level evidence of the same dynamic.

---

## Slide 3 — Three Acts. One Story.

**Say:** "We structured this as three questions. Who's winning? What's the cost of fragmentation? And where should JustWatch place its first licensing bets?"

Navigation slide. Don't linger. It tells the audience what's coming.

---

## Slide 4 — Act 1: The Streaming Wars (Germany)

**Say:** "This is Germany in December 2025. Amazon's free tier leads by a wide margin. Netflix has 4.6% market share and is dropping 17% week-on-week. Disney+ is the only growing subscription service."

**Data source:** T2/T3 clickout events, mart_streaming_wars. Week-over-week growth is pre-computed in the mart.

**Key point to land:** Amazon wins via the Prime bundle, not content. That's a different competitive dynamic than Netflix.

---

## Slide 5 — Act 1: EU Market Comparison

**Say:** "Across all 8 EU markets, Amazon's free tier wins every market except one — Italy, where JustWatch TV itself is number one. That's worth noting."

**Data source:** T2 data, grouped by app_locale.

**Key point:** The pattern is consistent. Amazon free, then Apple TV rent, then local players. Netflix is absent from the FR and GB top 5.

---

## Slide 6 — Act 1: The Structural Shift

**Say:** "The takeaway from Act 1 is that the subscription model alone isn't enough. Amazon wins because streaming is bundled with delivery. Netflix wins where it has must-watch content — and loses where it doesn't."

Synthesis slide. No new data. Connect it to Act 2: if providers are losing share, where does that demand go?

---

## Query — Act 2 Fragmentation by User Segment

```sql
WITH deduped AS (
    SELECT
        user_id,
        login_id,
        session_id,
        cc_clickout:providerId::NUMBER AS provider_id
    FROM DB_JW_SHARED.CHALLENGE.T3
    WHERE cc_page_type:appLocale::TEXT = 'DE'
      AND se_category = 'clickout'
      AND se_action IN ('flatrate', 'free', 'rent', 'buy', 'ads')
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rid ORDER BY collector_tstamp) = 1
),
base AS (
    SELECT
        user_id,
        login_id,
        COUNT(DISTINCT session_id) AS sessions,
        COUNT(DISTINCT provider_id) AS providers_used
    FROM deduped
    GROUP BY user_id, login_id
),
segments AS (
    SELECT
        CASE
            WHEN providers_used = 1 THEN '1 provider'
            WHEN providers_used = 2 THEN '2 providers'
            ELSE '3+ providers'
        END AS segment,
        COUNT(*) AS all_users,
        COUNT(CASE WHEN login_id IS NOT NULL THEN 1 END) AS logged_in_users,
        COUNT(CASE WHEN sessions > 1 THEN 1 END) AS returning_users
    FROM base
    GROUP BY segment
)
SELECT
    segment,
    all_users,
    ROUND(all_users * 100.0 / SUM(all_users) OVER (), 1) AS pct_all,
    logged_in_users,
    ROUND(logged_in_users * 100.0 / SUM(logged_in_users) OVER (), 1) AS pct_logged_in,
    returning_users,
    ROUND(returning_users * 100.0 / SUM(returning_users) OVER (), 1) AS pct_returning
FROM segments
ORDER BY segment;
```

**Results (DE, T3):**

| Segment | All users | Logged-in | Returning |
|---|---|---|---|
| 1 provider | 81% | 50% | 22% |
| 2 providers | 13% | 21% | 38% |
| 3+ providers | 6% | 29% | 40% |

---

## Slide 7 — Act 2: The Fragmentation Tax

**Say:** "835,000 users in Germany over three months. The headline says 81% used a single provider. But that number includes every anonymous visitor who landed on one title page and left. When you look at logged-in users — people with a JustWatch account — 1 in 3 manages three or more subscriptions. Among users who came back more than once, it's 2 in 5."

**Data source:** T3 clickout events, DE only, segmented by login_id IS NOT NULL and sessions > 1.

**Key point:** The 81% is a measurement artifact. The fragmentation problem is real and concentrated in JustWatch's most engaged users — the ones worth building for.

---

## Slide 8 — Act 2: What does fragmentation cost users?

**Say:** "Among logged-in users — JustWatch's core audience — 29% maintain three or more subscriptions. That's the segment paying the real cost: multiple monthly fees, multiple interfaces, to access a catalog no single provider has assembled."

**Key point:** The cost isn't just financial. It's the ongoing management overhead. And this segment is growing — Germany's 3+ rate rose 35% from October to January.

---

## Slide 9 — Act 2: What does it hide?

**Say:** "Even among logged-in users, 50% are on a single provider. That's not consolidation — that's half of JustWatch's engaged base on one platform, not finding everything they search for. The 200+ providers in Germany are all competing for users who are, by definition, already looking beyond what they have."

**Key point:** The fragmentation story isn't just about the 29% who multi-subscribe. It's also about the 50% who don't — and what they're not finding.

---

## Query — Act 2 EU Fragmentation by User Segment

```sql
WITH deduped AS (
    SELECT
        user_id,
        login_id,
        session_id,
        cc_page_type:appLocale::TEXT AS app_locale,
        cc_clickout:providerId::NUMBER AS provider_id
    FROM DB_JW_SHARED.CHALLENGE.T3
    WHERE cc_page_type:appLocale::TEXT IN ('DE','FR','GB','IT','ES','NL','PL','AT')
      AND se_category = 'clickout'
      AND se_action IN ('flatrate', 'free', 'rent', 'buy', 'ads')
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rid ORDER BY collector_tstamp) = 1
),
base AS (
    SELECT
        app_locale,
        user_id,
        login_id,
        COUNT(DISTINCT session_id) AS sessions,
        COUNT(DISTINCT provider_id) AS providers_used
    FROM deduped
    GROUP BY app_locale, user_id, login_id
)
SELECT
    app_locale,
    COUNT(*) AS total_users,
    ROUND(COUNT(CASE WHEN providers_used >= 3 THEN 1 END) * 100.0 / COUNT(*), 1) AS pct_3plus_all,
    ROUND(COUNT(CASE WHEN providers_used >= 3 AND login_id IS NOT NULL THEN 1 END) * 100.0
        / NULLIF(COUNT(CASE WHEN login_id IS NOT NULL THEN 1 END), 0), 1) AS pct_3plus_logged_in,
    ROUND(COUNT(CASE WHEN providers_used >= 3 AND sessions > 1 THEN 1 END) * 100.0
        / NULLIF(COUNT(CASE WHEN sessions > 1 THEN 1 END), 0), 1) AS pct_3plus_returning
FROM base
GROUP BY app_locale
ORDER BY pct_3plus_logged_in DESC;
```

**Results (T3, Nov–Jan 2026):**

| Market | All users | Logged-in | Returning |
|---|---|---|---|
| DE | 5.6% | 28.7% | 39.8% |
| AT | 4.4% | 25.0% | 38.7% |
| NL | 10.4% | 22.5% | 46.5% |
| GB | 4.2% | 21.3% | 34.8% |
| ES | 4.5% | 19.1% | 31.0% |
| IT | 3.6% | 17.7% | 27.6% |
| FR | 3.0% | 16.5% | 23.6% |
| PL | 3.7% | 8.9% | 20.3% |

**Note:** NL leads on all-users but DE leads on logged-in. NL's all-user rate likely reflects anonymous comparison shopping.

---

## Slide 10 — Act 2: EU Fragmentation

**Say:** "Across the 8 EU markets, the Netherlands is the most fragmented at 11%. Germany is second. France is the least fragmented at 3.2%. Germany grew 35% over the period — fragmentation is increasing."

**Data source:** mart_ld_fragmentation, all markets.

**Note:** Higher fragmentation = more users actively seeking content across providers. NL may have stronger multi-sub culture or less dominant single provider.

---

## Query — Act 3 Title Ranking by User Segment

```sql
WITH deduped AS (
    SELECT
        user_id,
        login_id,
        COUNT(DISTINCT session_id) OVER (PARTITION BY user_id) AS user_sessions,
        cc_title:jwEntityId::TEXT AS title_id,
        se_action AS monetization_type
    FROM DB_JW_SHARED.CHALLENGE.T3
    WHERE se_category = 'clickout'
      AND se_action IN ('flatrate', 'free', 'rent', 'buy', 'ads')
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rid ORDER BY collector_tstamp) = 1
),
signals AS (
    SELECT
        d.title_id,
        o.title,
        COUNT(DISTINCT d.user_id) AS all_users,
        COUNT(DISTINCT CASE WHEN d.login_id IS NOT NULL THEN d.user_id END) AS logged_in_users,
        COUNT(DISTINCT CASE WHEN d.user_sessions > 1 THEN d.user_id END) AS returning_users,
        ROUND(COUNT(DISTINCT CASE WHEN d.login_id IS NOT NULL THEN d.user_id END) * 100.0
            / NULLIF(COUNT(DISTINCT d.user_id), 0), 1) AS pct_logged_in
    FROM deduped d
    JOIN DB_JW_SHARED.CHALLENGE.OBJECTS o ON d.title_id = o.object_id
    WHERE o.object_type IN ('movie', 'show')
    GROUP BY d.title_id, o.title
),
ranked AS (
    SELECT
        title,
        all_users,
        logged_in_users,
        returning_users,
        pct_logged_in,
        DENSE_RANK() OVER (ORDER BY all_users DESC) AS rank_all,
        DENSE_RANK() OVER (ORDER BY logged_in_users DESC) AS rank_logged_in
    FROM signals
    WHERE all_users >= 500
)
SELECT *
FROM ranked
WHERE rank_all <= 20 OR rank_logged_in <= 20
ORDER BY rank_logged_in;
```

**Key finding:** The logged-in filter changes the ranking significantly. Titles with high all-user counts but very low logged-in rates are SEO artifacts:
- The 90s Club: #1 all-users (88k), only 1.5% logged-in → #21. Pure SEO.
- Sex Weather: #15 all-users, 0.2% logged-in → #459. Nearly zero genuine intent.

Titles that rise with logged-in filter (high intent, lower SEO noise):
- Pluribus: #10 → #1 (29% logged-in)
- War of the Kingdoms: #200 → #15 (44% logged-in — most intentional audience)
- The Night Manager: #127 → #12 (39% logged-in)

**Conclusion: use logged-in users for licensing candidates.** All-user ranking conflates SEO traffic with genuine demand.

---

## Query — Act 3 TVOD Ranking by Logged-in Users

```sql
WITH deduped AS (
    SELECT
        user_id,
        login_id,
        COUNT(DISTINCT session_id) OVER (PARTITION BY user_id) AS user_sessions,
        cc_title:jwEntityId::TEXT AS title_id
    FROM DB_JW_SHARED.CHALLENGE.T3
    WHERE se_category = 'clickout'
      AND se_action IN ('rent', 'buy')
    QUALIFY ROW_NUMBER() OVER (PARTITION BY rid ORDER BY collector_tstamp) = 1
),
signals AS (
    SELECT
        d.title_id,
        o.title,
        COUNT(DISTINCT d.user_id) AS all_users,
        COUNT(DISTINCT CASE WHEN d.login_id IS NOT NULL THEN d.user_id END) AS logged_in_users,
        ROUND(COUNT(DISTINCT CASE WHEN d.login_id IS NOT NULL THEN d.user_id END) * 100.0
            / NULLIF(COUNT(DISTINCT d.user_id), 0), 1) AS pct_logged_in,
        DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT d.user_id) DESC) AS rank_all,
        DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT CASE WHEN d.login_id IS NOT NULL THEN d.user_id END) DESC) AS rank_logged_in
    FROM deduped d
    JOIN DB_JW_SHARED.CHALLENGE.OBJECTS o ON d.title_id = o.object_id
    WHERE o.object_type IN ('movie', 'show')
    GROUP BY d.title_id, o.title
)
SELECT title, all_users, logged_in_users, pct_logged_in, rank_all, rank_logged_in
FROM signals
WHERE rank_all <= 20 OR rank_logged_in <= 20
ORDER BY rank_logged_in;
```

**Key findings (T3, rent/buy only):**
- MobLand: #116 all → #18 logged-in (44.2%) — highest logged-in rate, most intentional TVOD audience
- Chainsaw Man: #8 all → #36 logged-in — lower genuine purchase intent than it appeared
- Grey's Anatomy: #9 all → #111 logged-in (2.3%) — almost entirely anonymous browsing
- Parks and Recreation, The Naked Gun rise significantly when filtered to logged-in

---

## Slide 11 — Act 3: Methodology

**Say:** "Before we show the results, here's how we built the signal. Three steps. First: filter to logged-in users — anonymous traffic inflates the numbers and we showed earlier why that matters. Second: score each title on clickouts, watchlist adds, and cross-market reach. Third: separate by monetization type — AVOD for passive demand, TVOD for active purchase intent, and a third category for titles with demand but no streaming offer at all."

This slide exists so the audience trusts the output slides. Don't rush it.

---

## Slide 12 — Act 3: Licensing Intelligence

**Say:** "We scored 21,847 titles on user demand, market reach, and monetization signal. Four categories: AVOD, TVOD, titles suited for both, and underserved titles with demand but no streaming home."

**Data source:** mart_licensing_candidates + Cortex AI enrichment for rationale.

**Priority score formula:** avod_signal × 0.35 + tvod_signal × 0.35 + cross_market_reach × 10, normalized.

---

## Slide 12 — Act 3: AVOD Candidates

**Say:** "These are titles with broad passive demand — users browse them but don't initiate a purchase. That profile suits ad-supported distribution. Stranger Things leads across 68 markets with 19,000 unique users."

**Data source:** mart_licensing_candidates where recommendation_type = 'AVOD', top 5 by priority score.

**Note:** Stranger Things is a Netflix original — its presence here suggests licensing appetite in markets where Netflix is absent or weak.

---

## Slide 13 — Act 3: TVOD Candidates

**Say:** "These titles show active purchase intent — users clicking rent or buy. Chainsaw Man leads with nearly 5,000 TVOD signal events across 32 markets. That's a niche but motivated audience."

**Data source:** mart_licensing_candidates where recommendation_type = 'TVOD', top 5.

**Note:** Anime titles (Chainsaw Man) skew toward rent/buy behavior — fans track release windows closely.

---

## Slide 14 — Act 3: Underserved Titles

**Say:** "19 titles have measurable demand — users searching, adding to watchlists — but no current streaming offer. Some have no IMDb score, meaning the demand signal precedes the release. JustWatch sees intent before the deal exists."

**Data source:** mart_licensing_candidates where recommendation_type = 'UNDERSERVED'.

**This is the most distinctive finding.** Every other analytics product shows demand after a title is licensed. This shows demand in the gap — before anyone has moved.

---

## Slide 15 — The Business Case

**Say:** "JustWatch has 45 million users searching across 100+ markets. That search behavior is a demand signal — not just for what's popular, but for what's missing. The underserved list is a pre-licensing intelligence product that no provider can build from their own data."

Closing slide. Connects all three acts: market share dynamics (Act 1) create fragmentation pressure (Act 2), which creates licensing gaps (Act 3) that are visible in JustWatch's unique data position.
