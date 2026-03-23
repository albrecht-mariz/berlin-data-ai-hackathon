-- int_user_fragmentation: how many distinct providers does each user need?
-- Core metric for the Fragmentation Index (Act 2)

select
    user_id,
    app_locale,
    geo_country,

    -- provider diversity
    count(distinct provider_id)                                 as providers_needed,
    count(distinct case when monetization_type = 'flatrate'
                        then provider_id end)                   as svod_providers_needed,

    -- engagement breadth
    count(distinct title_id)                                    as unique_titles_clicked_out,
    count(*)                                                    as total_clickouts,

    -- dominant provider — the one they use most
    mode(provider_name)                                         as top_provider

from {{ ref('stg_clickouts') }}
where provider_id is not null

group by 1, 2, 3
