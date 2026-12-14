{% macro nullcheck(cols, quote_identifiers=false) %}
    {%- set impl = adapter.dispatch('nullcheck', 'dbt_utils') -%}
    {%- if quote_identifiers -%}
        {{ return(impl(cols, quote_identifiers=true)) }}
    {%- endif -%}
    {{ return(impl(cols)) }}
{% endmacro %}

{% macro default__nullcheck(cols, quote_identifiers=false) %}
{%- for col in cols %}
    {%- set identifier = adapter.quote(col.name) if quote_identifiers else col.name %}

    {% if col.is_string() -%}

    nullif({{ identifier }},'') as {{ identifier }}

    {%- else -%}

    {{ identifier }}

    {%- endif -%}

{%- if not loop.last -%} , {%- endif -%}

{%- endfor -%}
{% endmacro %}
