{#
`order_by` is a free-form SQL fragment, so some users may order by the `value` alias that `get_column_values` selects.
`max_records=1` plus `value desc` makes the result depend on that ordering: it should return only the last value alphabetically.
#}

{% set column_values = dbt_utils.get_column_values(ref('data_get_column_values'), 'field', default=[], order_by='value desc', max_records=1) %}

{% for val in column_values -%}
select {{ dbt.string_literal(val) }} as field
{% if not loop.last %}union all{% endif %}
{% endfor %}
