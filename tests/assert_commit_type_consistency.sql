select
    commit_sha,
    parent_count,
    commit_type,
    is_merge_commit
from {{ ref('obt_commits') }}
where
    parent_count is null
    or parent_count < 0
    or commit_type is distinct from
        case
            when parent_count = 0 then 'initial'
            when parent_count = 1 then 'regular'
            when parent_count > 1 then 'merge'
        end
    or is_merge_commit is distinct from
        (parent_count > 1)
