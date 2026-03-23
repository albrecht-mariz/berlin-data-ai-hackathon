-- mart_licensing_candidates: title scoring for JustWatch AVOD/TVOD licensing — Act 3
-- Grain: 1 row per title (movies and shows only)
-- Higher priority_score = stronger licensing candidate

with demand as (
    select * from {{ ref('int_title_demand_signals') }}
),

scored as (
    select
        title_id,
        title,
        object_type,
        release_year,
        imdb_score,
        imdb_votes,
        studio_name,
        original_language,
        genre_tmdb,
        production_countries,
        markets_with_engagement,

        -- raw demand signals
        title_clicks,
        watchlist_adds,
        trailer_plays,
        seenlist_adds,
        svod_clickouts,
        avod_clickouts,
        rent_clickouts,
        buy_clickouts,
        unique_users,

        -- AVOD demand signal:
        -- high passive interest (watchlist, clicks) without strong transactional intent
        -- best candidates: users want it but won't pay for it → serve it with ads
        (
            (watchlist_adds * 3)
            + (title_clicks * 1)
            + (trailer_plays * 2)
            - (rent_clickouts * 2)   -- already paying TVOD = less AVOD need
            - (buy_clickouts * 3)
        )                                                       as avod_demand_signal,

        -- TVOD demand signal:
        -- active transactional intent, especially for recent titles in their window
        (
            (rent_clickouts * 4)
            + (buy_clickouts * 5)
            + (watchlist_adds * 1)
            + (recency_score * 10)   -- recent release = active TVOD window
        )                                                       as tvod_demand_signal,

        -- cross-market reach bonus
        markets_with_engagement                                 as cross_market_reach,

        -- underserved demand: high engagement, low clickout conversion
        -- = users interested but finding no good offer
        case
            when (title_clicks + watchlist_adds) > 100
             and (svod_clickouts + avod_clickouts + rent_clickouts + buy_clickouts) = 0
            then 1 else 0
        end                                                     as is_underserved,

        -- licensing cost proxy (higher = more expensive to license)
        -- US studio + recent release = expensive; older non-US = affordable
        (recency_score * origin_cost_factor)                    as cost_proxy

    from demand
    where title_id is not null
      and (title_clicks + watchlist_adds + rent_clickouts + buy_clickouts) > 10  -- min signal threshold
)

select
    *,

    -- AVOD priority: demand / cost — best cheap titles with passive audience
    round(
        (avod_demand_signal * 0.4 + cross_market_reach * 5)
        / nullif(cost_proxy, 0),
        2
    )                                                           as avod_priority_score,

    -- TVOD priority: transactional intent / cost — active window, willing to pay
    round(
        (tvod_demand_signal * 0.4 + cross_market_reach * 5)
        / nullif(cost_proxy, 0),
        2
    )                                                           as tvod_priority_score,

    -- combined priority
    round(
        (avod_demand_signal * 0.35 + tvod_demand_signal * 0.35 + cross_market_reach * 10)
        / nullif(cost_proxy, 0),
        2
    )                                                           as overall_priority_score,

    -- human-readable recommendation type — used as Lightdash filter and micro-site label
    case
        when is_underserved = 1                                         then 'UNDERSERVED'
        when avod_demand_signal > tvod_demand_signal * 1.5             then 'AVOD'
        when tvod_demand_signal > avod_demand_signal * 1.5             then 'TVOD'
        else 'BOTH'
    end                                                         as recommendation_type,

    -- rank within each recommendation type (for top-N per category dashboards)
    row_number() over (
        partition by case
            when is_underserved = 1                                     then 'UNDERSERVED'
            when avod_demand_signal > tvod_demand_signal * 1.5         then 'AVOD'
            when tvod_demand_signal > avod_demand_signal * 1.5         then 'TVOD'
            else 'BOTH'
        end
        order by
            (avod_demand_signal * 0.35 + tvod_demand_signal * 0.35 + cross_market_reach * 10)
            / nullif(cost_proxy, 0) desc
    )                                                           as rank_in_category

from scored
order by overall_priority_score desc
