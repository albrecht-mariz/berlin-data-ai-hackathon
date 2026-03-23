-- int_title_demand_signals: aggregate all engagement signals per title
-- Powers the licensing candidate scoring in Act 3

select
    e.title_id,
    o.title,
    o.object_type,
    o.release_year,
    o.imdb_score,
    o.imdb_votes,
    o.studio_name,
    o.original_language,
    o.recency_score,
    o.origin_cost_factor,
    o.genre_tmdb,
    o.production_countries,

    -- engagement signals
    count(case when e.se_category = 'userinteraction'
               and e.se_action = 'title_clicked'  then 1 end)  as title_clicks,

    count(case when e.se_category = 'watchlist_add'            then 1 end)  as watchlist_adds,
    count(case when e.se_category = 'watchlist_remove'         then 1 end)  as watchlist_removes,
    count(case when e.se_category = 'youtube_started'          then 1 end)  as trailer_plays,
    count(case when e.se_category = 'seenlist_add'             then 1 end)  as seenlist_adds,

    -- clickout intent by monetization type
    count(case when e.se_category = 'clickout'
               and e.se_action = 'flatrate'       then 1 end)  as svod_clickouts,
    count(case when e.se_category = 'clickout'
               and e.se_action in ('free', 'ads') then 1 end)  as avod_clickouts,
    count(case when e.se_category = 'clickout'
               and e.se_action = 'rent'           then 1 end)  as rent_clickouts,
    count(case when e.se_category = 'clickout'
               and e.se_action = 'buy'            then 1 end)  as buy_clickouts,

    -- reach
    count(distinct e.user_id)                                   as unique_users,
    count(distinct e.app_locale)                                as markets_with_engagement

from {{ ref('stg_events') }} e
left join {{ ref('stg_objects') }} o
    on e.title_id = o.object_id

where e.title_id is not null

group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
