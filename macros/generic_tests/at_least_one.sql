{% test at_least_one(model, column_name, group_by_columns = []) %}
  {{ return(adapter.dispatch('test_at_least_one', 'dbt_utils')(model, column_name, group_by_columns)) }}
{% endtest %}

{% macro default__test_at_least_one(model, column_name, group_by_columns) %}

{% if group_by_columns|length() > 0 %}

  {% set select_gb_cols = group_by_columns|join(' ,') + ', ' %}
  {% set groupby_gb_cols = 'group by ' + group_by_columns|join(',') %}

{% endif %}

select *
from (
    with pruned_rows as (
      select
        {# Nested fields lose their parent in this CTE, so refer to them by an alias below #}
        {{ select_gb_cols }}
        {{ column_name }} as at_least_one_column
      from {{ model }}
      {% if group_by_columns|length() == 0 %}
        where {{ column_name }} is not null
        limit 1
      {% endif %}
    )
    select
        {# In TSQL, subquery aggregate columns need aliases #}
        {# thus: a filler col name, 'filler_column' #}
      {{select_gb_cols}}
      count(at_least_one_column) as filler_column

    from pruned_rows

    {{groupby_gb_cols}}

    having count(at_least_one_column) = 0

) validation_errors

{% endmacro %}
