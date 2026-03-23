-- stg_events: bot-filtered, deduplicated events with JSON fields unpacked
-- Prototype on T1 (Germany, Dec 2025). Swap to T2/T3 when scaling.
-- T2: ref('base_events_t2')  T3: ref('base_events_t3')

select
    rid,
    collector_tstamp,
    date_trunc('day',  collector_tstamp)  as event_date,
    date_trunc('week', collector_tstamp)  as event_week,

    -- user identity
    user_id,
    login_id,
    session_id,

    -- event classification
    event,
    se_category,
    se_action,
    se_label,
    se_property,
    se_value,

    -- geography
    geo_country,
    cc_page_type:appLocale::text         as app_locale,   -- user's chosen market (≠ geo_country)

    -- content
    cc_title:jwEntityId::text            as title_id,     -- joins to objects.object_id
    cc_title:objectType::text            as object_type,

    -- device
    cc_yauaa:deviceClass::text           as device_class,
    app_id,
    platform

from {{ ref('base_events_t1') }}

-- bot filter — always apply before any analysis
where cc_yauaa:deviceClass::text not in ('Robot', 'Spy', 'Hacker')

-- deduplication via rid
qualify row_number() over (partition by rid order by collector_tstamp) = 1
