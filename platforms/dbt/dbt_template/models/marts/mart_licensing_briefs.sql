-- mart_licensing_briefs: AI-generated one-liner rationale per licensing candidate
-- Uses Snowflake Cortex to turn scoring signals into a human-readable pitch
-- Run AFTER mart_licensing_candidates — takes top 50 by overall_priority_score
-- Optional model: adds ~2–3 minutes to dbt run. Skip with: dbt run --exclude mart_licensing_briefs

with candidates as (
    select
        title_id,
        title,
        object_type,
        release_year,
        imdb_score,
        recommendation_type,
        overall_priority_score,
        avod_priority_score,
        tvod_priority_score,
        cross_market_reach,
        unique_users,
        watchlist_adds,
        rent_clickouts,
        buy_clickouts,
        is_underserved,
        genre_tmdb
    from {{ ref('mart_licensing_candidates') }}
    where rank_in_category <= 15  -- top 15 per category = ~45–60 titles total
),

with_rationale as (
    select
        *,
        snowflake.cortex.complete(
            'llama3.1-70b',
            'You are a content licensing analyst for JustWatch, a new streaming platform. '
            || 'Write ONE sentence (max 25 words) explaining why this title is a strong licensing candidate. '
            || 'Be specific, use the data, sound like a business recommendation. '
            || 'Title: ' || coalesce(title, 'Unknown')
            || '. Type: ' || object_type
            || '. Release year: ' || coalesce(release_year::text, 'unknown')
            || '. IMDb score: ' || coalesce(imdb_score::text, 'N/A')
            || '. Recommendation: ' || recommendation_type
            || '. Demanded in ' || cross_market_reach || ' markets.'
            || '. Unique users interested: ' || unique_users
            || case when is_underserved = 1 then ' Currently has NO streaming offer — gap in the market.' else '' end
            || case when rent_clickouts + buy_clickouts > 0 then ' Shows active TVOD intent (' || (rent_clickouts + buy_clickouts) || ' rent/buy clicks).' else '' end
            || case when watchlist_adds > 50 then ' High watchlist activity (' || watchlist_adds || ' adds) without a clear streaming home.' else '' end
        )                                                       as licensing_rationale
    from candidates
)

select * from with_rationale
order by overall_priority_score desc
