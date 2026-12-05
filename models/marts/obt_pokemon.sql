{{ config(materialized='table') }}

with pokemon as (

    select * from {{ ref('int_pokemon_enriched') }}

),

final as (

    select
        -- identificación
        pokemon_id,
        pokemon_name,

        -- tipos
        type_primary,
        type_secondary,
        type_secondary is not null                        as is_dual_type,

        -- atributos físicos y experiencia
        height_m,
        weight_kg,
        base_experience,

        -- clasificación de negocio vista en la clase 5
        case
            when base_experience >= 200 then 'Legendary'
            when base_experience >= 100 then 'Strong'
            else 'Normal'
        end                                               as power_tier,

        -- habilidades y estadísticas base
        ability_count,
        stat_hp,
        stat_attack,
        stat_defense,
        stat_speed,
        stat_total,

        -- otros atributos y metadatos
        pokedex_order,
        is_default,
        loaded_at

    from pokemon

)

select * from final
