-- `deduplicate` must keep rows that contain NULLs: a NULL in another
-- column of the row to keep, and a NULL `partition_by` value, which
-- forms its own group. NULLs are kept out of the `order_by` column,
-- because databases sort NULLs differently.
-- https://github.com/dbt-labs/dbt-utils/issues/621

{{
    dbt_utils.deduplicate(
        ref('data_deduplicate_nulls'),
        partition_by='user_id',
        order_by='version desc',
    )
}}
