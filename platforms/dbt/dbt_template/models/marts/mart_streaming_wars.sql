-- mart_streaming_wars: provider competition dashboard — Act 1
-- Grain: 1 row per provider / market / week / monetization_type

select
    event_week,
    app_locale,
    provider_name,
    provider_slug,
    monetization_type,

    clickout_count,
    unique_users,
    unique_titles,
    svod_clickouts,
    avod_clickouts,
    tvod_clickouts,

    -- market share within week
    round(clickout_count / nullif(total_market_clickouts_week, 0) * 100, 2)
                                                                as market_share_pct,

    -- week-over-week momentum
    clickout_count - lag(clickout_count) over (
        partition by app_locale, provider_id, monetization_type
        order by event_week
    )                                                           as wow_delta,

    round(
        (clickout_count - lag(clickout_count) over (
            partition by app_locale, provider_id, monetization_type
            order by event_week
        )) / nullif(lag(clickout_count) over (
            partition by app_locale, provider_id, monetization_type
            order by event_week
        ), 0) * 100,
        1
    )                                                           as wow_growth_pct

from {{ ref('int_provider_market_share') }}
