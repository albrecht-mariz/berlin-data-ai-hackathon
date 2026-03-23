-- mart_fragmentation_index: subscription fragmentation by country — Act 2
-- Grain: 1 row per market (app_locale)
-- Key metric: how many subscriptions does the average user need?

select
    app_locale,
    geo_country,

    -- core fragmentation metric
    round(avg(providers_needed), 2)                             as avg_providers_needed,
    round(median(providers_needed), 2)                         as median_providers_needed,
    max(providers_needed)                                       as max_providers_needed,

    -- SVOD specifically (paid subscriptions)
    round(avg(svod_providers_needed), 2)                        as avg_svod_subscriptions,

    -- scale
    count(distinct user_id)                                     as total_users,
    round(avg(unique_titles_clicked_out), 1)                   as avg_titles_per_user,

    -- fragmentation bands
    count(case when providers_needed = 1 then 1 end)            as single_provider_users,
    count(case when providers_needed = 2 then 1 end)            as two_provider_users,
    count(case when providers_needed >= 3 then 1 end)           as three_plus_provider_users,

    round(
        count(case when providers_needed >= 3 then 1 end)
        / nullif(count(distinct user_id), 0) * 100, 1
    )                                                           as pct_highly_fragmented

from {{ ref('int_user_fragmentation') }}

group by 1, 2
order by avg_providers_needed desc
