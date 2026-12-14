{{ config(materialized='table') }}

select
    1 as row_id,
    '' as {{ adapter.quote('Customer Name') }},
    0 as {{ adapter.quote('Order Amount') }},
    'ready' as {{ adapter.quote('order') }}
union all
select 2, 'Alex', 42, ''
