{# An aggregate over zero rows returns one row containing null, so the default should be used. #}
{% set null_query %}
    select max(int_value) from {{ ref('data_get_single_value') }} where 1 = 0
{% endset %}

{# Zero is a real value, so the default should not be used. #}
{% set zero_query = 'select 0 as id' %}

with comparisons as (
    select {{ dbt_utils.get_single_value(null_query, default=5) }} as output, 5 as expected
    union all
    select {{ dbt_utils.get_single_value(zero_query, default=5) }} as output, 0 as expected
)
select *
from comparisons
where output != expected
