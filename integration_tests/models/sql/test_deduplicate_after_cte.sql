-- `deduplicate` used as the final select after an existing `with` clause,
-- rather than inside a CTE (see test_deduplicate.sql).
-- https://github.com/dbt-labs/dbt-utils/issues/642

with

source as (
    select *
    from {{ ref('data_deduplicate') }}
    where user_id = 1
)

{{
    dbt_utils.deduplicate(
        'source',
        partition_by='user_id',
        order_by='version desc',
    )
}}
