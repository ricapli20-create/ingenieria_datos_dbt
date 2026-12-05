{{ config(materialized='table') }}

with commits as (

    select * from {{ ref('int_commits_enriched') }}

),

final as (

    select
        -- identificación del commit y su contexto
        commit_sha,
        left(commit_sha, 7)                               as commit_short_sha,
        repository_name,
        branch_name,
        is_branch_protected,
        is_branch_head,

        -- autoría
        author_name,
        author_email,
        author_login,
        committer_name,

        -- fechas en UTC y atributos de calendario para el análisis
        authored_at_utc,
        committed_at_utc,
        cast(authored_at_utc as date)                     as authored_date,
        year(authored_at_utc)                             as authored_year,
        month(authored_at_utc)                            as authored_month,
        dayname(authored_at_utc)                          as authored_weekday,

        -- contenido del mensaje
        split_part(commit_message, chr(10), 1)            as commit_title,
        length(commit_message)                            as commit_message_length,

        -- clasificación de negocio según la cantidad de commits padre
        parent_count,
        is_merge_commit,
        case
            when parent_count = 0 then 'initial'
            when parent_count = 1 then 'regular'
            else 'merge'
        end                                               as commit_type,

        -- enlace y metadatos
        commit_url,
        loaded_at

    from commits

)

select * from final
