-- stg_objects: title/content metadata, movies and shows only (no seasons/episodes)
-- Genres and production countries are kept as arrays — flatten in downstream models as needed

select
    object_id,
    object_type,
    title_id,
    title,
    original_title,
    short_description,
    release_year,
    release_date,
    runtime,
    original_language,
    imdb_score,
    scoring:score_imdb_votes::number    as imdb_votes,
    studios:name::text                  as studio_name,

    -- arrays — use LATERAL FLATTEN downstream
    genre_tmdb,
    production_countries,
    talent_cast,
    talent_director,

    -- cost proxy for licensing model:
    -- recent US studio releases = expensive; older non-US indie = cheap
    case
        when release_year >= 2024 then 3
        when release_year >= 2022 then 2
        else 1
    end                                 as recency_score,

    case
        when array_contains('US'::variant, production_countries) then 2.0
        else 1.0
    end                                 as origin_cost_factor

from {{ ref('base_objects') }}

-- top-level titles only — avoids fan-out when joining to events
where object_type in ('movie', 'show')
