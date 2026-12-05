{{ config(materialized='view') }}

with source as (

    select * from {{ source('github', 'branches') }}

),

renamed as (

    select
        -- identificadores
        name                        as branch_name,
        repository                  as repository_name,

        -- atributos
        protected                   as is_protected,

        -- último commit de la rama (JSON, se procesa en la capa intermediate)
        "commit"                    as head_commit,

        -- metadatos de carga de Airbyte
        _airbyte_extracted_at       as loaded_at

    from source

)

select * from renamed
