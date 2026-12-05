{{ config(materialized='view') }}

with commits as (

    select * from {{ ref('stg_github__commits') }}

),

branches as (

    select * from {{ ref('stg_github__branches') }}

),

commits_parsed as (

    select
        commit_sha,
        repository_name,
        branch_name,
        commit_url,

        -- campos extraídos del JSON del commit
        commit_info ->> 'message'                         as commit_message,
        commit_info -> 'author' ->> 'name'                as author_name,
        commit_info -> 'author' ->> 'email'               as author_email,
        commit_info -> 'committer' ->> 'name'             as committer_name,

        -- fechas en formato ISO 8601 con zona UTC (ejemplo: 2011-01-26T19:06:08Z)
        strptime(commit_info -> 'author' ->> 'date', '%Y-%m-%dT%H:%M:%SZ')     as authored_at_utc,
        strptime(commit_info -> 'committer' ->> 'date', '%Y-%m-%dT%H:%M:%SZ')  as committed_at_utc,

        -- usuario de GitHub del autor (nulo si el correo no está vinculado a una cuenta)
        author_user ->> 'login'                           as author_login,

        -- cantidad de commits padre (más de uno indica un merge)
        json_array_length(parent_commits)                 as parent_count,

        loaded_at

    from commits

),

branches_parsed as (

    select
        repository_name,
        branch_name,
        is_protected,
        head_commit ->> 'sha'                             as head_commit_sha

    from branches

)

select
    c.*,
    c.parent_count > 1                                    as is_merge_commit,
    b.is_protected                                        as is_branch_protected,
    coalesce(c.commit_sha = b.head_commit_sha, false)     as is_branch_head

from commits_parsed as c
left join branches_parsed as b
    on  c.repository_name = b.repository_name
    and c.branch_name     = b.branch_name
