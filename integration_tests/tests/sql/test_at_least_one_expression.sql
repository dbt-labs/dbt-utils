{# A nested field or an expression can only be selected from the model itself, not from a later CTE #}
{% set column = "coalesce(value, 0)" %}

select ungrouped.filler_column
from (
    {{ dbt_utils.test_at_least_one(ref('data_test_at_least_one'), column) }}
) as ungrouped

union all

select grouped.filler_column
from (
    {{ dbt_utils.test_at_least_one(ref('data_test_at_least_one'), column, group_by_columns=['field']) }}
) as grouped
