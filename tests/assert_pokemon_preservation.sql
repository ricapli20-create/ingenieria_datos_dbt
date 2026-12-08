with staging as (

    select pokemon_id, count(*) as total
    from {{ ref('stg_pokeapi__pokemon') }}
    group by pokemon_id

),

marts as (

    select pokemon_id, count(*) as total
    from {{ ref('obt_pokemon') }}
    group by pokemon_id

)

select
    coalesce(s.pokemon_id, m.pokemon_id) as pokemon_id,
    coalesce(s.total, 0) as staging_count,
    coalesce(m.total, 0) as marts_count

from staging as s
full outer join marts as m
    on s.pokemon_id = m.pokemon_id

where coalesce(s.total, 0) <> coalesce(m.total, 0)
