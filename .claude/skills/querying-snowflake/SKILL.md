---
name: querying-snowflake
description: Run, iterate, and scale Snowflake queries against JustWatch hackathon data. Use when exploring tables, writing analytical SQL, debugging queries, or scaling from T1 to larger tables.
user-invocable: false
metadata:
  author: acmar
---

# Querying Snowflake — JustWatch Hackathon

## Setup (one-time, on-site)

```bash
# Install CLI
pip install -r requirements.txt

# Configure connection — fill in account ID, email, password, team number
mkdir -p ~/.snowflake
cp platforms/snowflake/connections.toml ~/.snowflake/connections.toml

# Test
snow sql -q "SELECT CURRENT_USER(), CURRENT_WAREHOUSE()" -c hackathon
```

`~/.snowflake/connections.toml` template:
```toml
[hackathon]
account = "<ACCOUNT_ID>"
user = "<your-email>"
password = "<your-password>"
warehouse = "WH_TEAM_<N>_XS"   # replace N with team number
database = "DB_JW_SHARED"
schema = "CHALLENGE"
```

## Running Queries

```bash
# Basic
snow sql -q "SELECT COUNT(*) FROM T1" -c hackathon

# Set warehouse + query in one shot
snow sql -q "USE WAREHOUSE WH_TEAM_1_XS; SELECT COUNT(*) FROM T1" -c hackathon

# JSON output (better for wide/semi-structured results)
snow sql -q "SELECT * FROM PACKAGES LIMIT 5" -c hackathon --format json

# From file
snow sql -f my_query.sql -c hackathon
```

Warehouse ladder: `WH_TEAM_<N>_XS` (default, T1/T2) → `_S` (T3, >30s queries) → `_M` (T3/T4, complex joins)

## Tables

| Table | Rows | Scope |
|---|---|---|
| `T1` | 9.2M | Germany only, Dec 2025 — **always prototype here** |
| `T2` | 40M | 8 EU markets, Dec 2025 |
| `T3` | 128M | 8 EU markets, Nov 25–Jan 26 |
| `T4` | 254M | 15 global markets, Nov–Dec 25 |
| `OBJECTS` | 2.3M | Title metadata (movies, shows, seasons, episodes) |
| `PACKAGES` | 1,526 | Streaming provider lookup |

Always develop on T1, then swap the table name to scale up.

## Critical SQL Patterns

```sql
-- ALWAYS filter bots
WHERE cc_yauaa:deviceClass::TEXT NOT IN ('Robot', 'Spy', 'Hacker')

-- ALWAYS deduplicate (use rid, not event_id)
QUALIFY ROW_NUMBER() OVER (PARTITION BY rid ORDER BY collector_tstamp) = 1

-- JSON context fields (VARIANT colon notation + cast)
cc_title:jwEntityId::TEXT          -- content ID (joins to OBJECTS.object_id)
cc_title:objectType::TEXT          -- movie / show / season / episode
cc_page_type:appLocale::TEXT       -- user's chosen market (≠ geo_country)
cc_yauaa:deviceClass::TEXT         -- Desktop / Phone / Robot / ...
cc_clickout:providerId::NUMBER     -- joins to PACKAGES.id

-- Join to title metadata
JOIN DB_JW_SHARED.CHALLENGE.OBJECTS o
  ON cc_title:jwEntityId::TEXT = o.object_id

-- Join clickouts to provider names
JOIN DB_JW_SHARED.CHALLENGE.PACKAGES p
  ON cc_clickout:providerId::NUMBER = p.id

-- Flatten array columns in OBJECTS (genres, cast, countries)
LATERAL FLATTEN(input => genre_tmdb) AS g  -- then: g.value::TEXT

-- Clickout events (purchase intent)
WHERE se_category = 'clickout'
  AND se_action IN ('flatrate', 'free', 'rent', 'buy', 'ads', 'sports', 'cinema')

-- Top-N per group (Snowflake QUALIFY)
QUALIFY ROW_NUMBER() OVER (PARTITION BY geo_country ORDER BY event_count DESC) <= 10
```

## First Exploration Query

```sql
-- Run this immediately after connecting — understand the event mix
SELECT se_category, se_action, COUNT(*) AS n
FROM DB_JW_SHARED.CHALLENGE.T1
WHERE cc_yauaa:deviceClass::TEXT NOT IN ('Robot', 'Spy', 'Hacker')
GROUP BY 1, 2
ORDER BY n DESC
LIMIT 20;
```

## Save Results to Team Database

```sql
USE DATABASE DB_TEAM_1;  -- replace 1 with team number
CREATE SCHEMA IF NOT EXISTS analysis;
CREATE OR REPLACE TABLE analysis.my_results AS
SELECT ... FROM DB_JW_SHARED.CHALLENGE.T1 WHERE ...;
```

## Snowflake Cortex AI

```sql
-- LLM completion (classification, enrichment)
SELECT SNOWFLAKE.CORTEX.COMPLETE('llama3.1-70b',
  'Classify genre based on title and description: ' || title || ' - ' || short_description)
FROM DB_JW_SHARED.CHALLENGE.OBJECTS LIMIT 5;

-- Sentiment
SELECT SNOWFLAKE.CORTEX.SENTIMENT(short_description)
FROM DB_JW_SHARED.CHALLENGE.OBJECTS WHERE short_description IS NOT NULL LIMIT 10;

-- Embeddings (similarity, clustering)
SELECT SNOWFLAKE.CORTEX.EMBED_TEXT_768('e5-base-v2', short_description)
FROM DB_JW_SHARED.CHALLENGE.OBJECTS WHERE short_description IS NOT NULL LIMIT 10;
```

## Key Gotchas

- `appLocale` ≠ `geo_country` — `appLocale` is the market the user chose; `geo_country` is where the request came from
- `cc_title:jwEntityId` always points to the **top-level** title (movie/show), even for episode events — use `seasonNumber`/`episodeNumber` to drill down
- Deduplicate with `rid`, not `event_id`
- Movies and shows behave differently (burst vs accumulation) — analyse separately
- `data/examples/starter_queries.sql` has 5 ready-to-run queries
- `data/examples/query_snippets.sql` has reusable join patterns
