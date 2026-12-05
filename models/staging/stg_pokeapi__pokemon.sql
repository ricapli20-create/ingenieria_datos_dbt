{{ config(materialized='view') }}

with source as (

    select * from {{ source('pokeapi', 'pokemon') }}

),

renamed as (

    select
        -- identificadores
        id                          as pokemon_id,
        name                        as pokemon_name,

        -- atributos (PokéAPI entrega altura en decímetros y peso en hectogramos)
        height / 10.0               as height_m,
        weight / 10.0               as weight_kg,
        base_experience,
        "order"                     as pokedex_order,
        is_default,

        -- estructuras JSON que se procesan en la capa intermediate
        types,
        stats,
        abilities,

        -- metadatos de carga de Airbyte
        _airbyte_extracted_at       as loaded_at

    from source

)

select * from renamed
