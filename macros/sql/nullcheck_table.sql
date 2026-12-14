{% macro nullcheck_table(relation, quote_identifiers=false) %}
    {%- set impl = adapter.dispatch('nullcheck_table', 'dbt_utils') -%}
    {%- if quote_identifiers -%}
        {{ return(impl(relation, quote_identifiers=true)) }}
    {%- endif -%}
    {{ return(impl(relation)) }}
{% endmacro %}

{% macro default__nullcheck_table(relation, quote_identifiers=false) %}

  {%- do dbt_utils._is_relation(relation, 'nullcheck_table') -%}
  {%- do dbt_utils._is_ephemeral(relation, 'nullcheck_table') -%}
  {% set cols = adapter.get_columns_in_relation(relation) %}

  select {{ dbt_utils.nullcheck(cols, quote_identifiers=true) if quote_identifiers else dbt_utils.nullcheck(cols) }}
  from {{relation}}

{% endmacro %}
