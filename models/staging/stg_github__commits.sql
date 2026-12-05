{{ config(materialized='view') }}

with source as (

    select * from {{ source('github', 'commits') }}

),

renamed as (

    select
        -- identificadores
        sha                         as commit_sha,
        node_id                     as commit_node_id,

        -- contexto del repositorio
        repository                  as repository_name,
        branch                      as branch_name,

        -- fecha registrada por Airbyte
        created_at                  as commit_created_at,

        -- enlace al commit en GitHub
        html_url                    as commit_url,

        -- estructuras JSON que se procesan en la capa intermediate
        "commit"                    as commit_info,
        author                      as author_user,
        committer                   as committer_user,
        parents                     as parent_commits,

        -- metadatos de carga de Airbyte
        _airbyte_extracted_at       as loaded_at

    from source

)

select * from renamed
