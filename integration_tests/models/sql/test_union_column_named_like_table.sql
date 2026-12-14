-- BigQuery resolves an unqualified column that shares its name with the table
-- to the whole table row (a STRUCT), which breaks `cast(<column> as <type>)`.
-- https://github.com/dbt-labs/dbt-utils/issues/173
select
    id,
    data_union_column_named_like_table

from (
    {{ dbt_utils.union_relations([ref('data_union_column_named_like_table')]) }}
) as unioned
