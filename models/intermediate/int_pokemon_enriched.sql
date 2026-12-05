{{ config(materialized='view') }}

with pokemon as (

    select * from {{ ref('stg_pokeapi__pokemon') }}

),

-- un registro por estadística base (hp, attack, defense, special-attack, special-defense, speed)
stats_unnested as (

    select
        pokemon_id,
        unnest(from_json(stats, '["JSON"]'))              as stat_entry

    from pokemon

),

stats_pivoted as (

    select
        pokemon_id,
        max(case when stat_entry -> 'stat' ->> 'name' = 'hp'      then (stat_entry ->> 'base_stat')::integer end) as stat_hp,
        max(case when stat_entry -> 'stat' ->> 'name' = 'attack'  then (stat_entry ->> 'base_stat')::integer end) as stat_attack,
        max(case when stat_entry -> 'stat' ->> 'name' = 'defense' then (stat_entry ->> 'base_stat')::integer end) as stat_defense,
        max(case when stat_entry -> 'stat' ->> 'name' = 'speed'   then (stat_entry ->> 'base_stat')::integer end) as stat_speed,
        sum((stat_entry ->> 'base_stat')::integer)::integer                                                    as stat_total

    from stats_unnested
    group by pokemon_id

),

enriched as (

    select
        p.pokemon_id,
        p.pokemon_name,
        p.height_m,
        p.weight_kg,
        p.base_experience,
        p.pokedex_order,
        p.is_default,

        -- tipos: el primero es el principal; el segundo puede no existir (nulo)
        p.types -> 0 -> 'type' ->> 'name'                 as type_primary,
        p.types -> 1 -> 'type' ->> 'name'                 as type_secondary,

        -- cantidad de habilidades registradas
        json_array_length(p.abilities)                    as ability_count,

        -- estadísticas base
        s.stat_hp,
        s.stat_attack,
        s.stat_defense,
        s.stat_speed,
        s.stat_total,

        p.loaded_at

    from pokemon as p
    left join stats_pivoted as s
        on p.pokemon_id = s.pokemon_id

)

select * from enriched
