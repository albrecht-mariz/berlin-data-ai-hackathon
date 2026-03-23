-- stg_clickouts: clickout events enriched with provider metadata
-- A clickout = explicit purchase intent directed at a specific streaming provider

select
    e.rid,
    e.collector_tstamp,
    e.event_date,
    e.event_week,
    e.user_id,
    e.geo_country,
    e.app_locale,
    e.title_id,
    e.object_type,
    e.device_class,

    -- monetization type
    e.se_action                          as monetization_type,  -- flatrate/free/rent/buy/ads/sports/cinema

    -- provider
    cc_clickout:providerId::number       as provider_id,
    p.clear_name                         as provider_name,
    p.technical_name                     as provider_slug,
    p.monetization_types                 as provider_monetization_types

from {{ ref('stg_events') }} e
left join {{ ref('base_packages') }} p
    on cc_clickout:providerId::number = p.id

where e.se_category = 'clickout'
  and e.se_action in ('flatrate', 'free', 'rent', 'buy', 'ads', 'sports', 'cinema')
