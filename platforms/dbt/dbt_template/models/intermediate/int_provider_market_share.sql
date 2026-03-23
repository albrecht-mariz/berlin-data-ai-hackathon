-- int_provider_market_share: clickout volume per provider, market, week, monetization type
-- Foundation for Act 1 (Streaming Wars) and provider momentum analysis

select
    event_week,
    app_locale,
    geo_country,
    provider_id,
    provider_name,
    provider_slug,
    monetization_type,

    -- volume
    count(*)                                                    as clickout_count,
    count(distinct user_id)                                     as unique_users,
    count(distinct title_id)                                    as unique_titles,

    -- monetization split helpers
    count(case when monetization_type = 'flatrate' then 1 end)  as svod_clickouts,
    count(case when monetization_type in ('free', 'ads')
                    then 1 end)                                 as avod_clickouts,
    count(case when monetization_type in ('rent', 'buy')
                    then 1 end)                                 as tvod_clickouts,

    -- share within market/week (calculated in mart layer)
    sum(count(*)) over (
        partition by event_week, app_locale
    )                                                           as total_market_clickouts_week

from {{ ref('stg_clickouts') }}
where provider_id is not null

group by 1, 2, 3, 4, 5, 6, 7
