select
    1 as {{ adapter.quote('Col_A') }},
    'x' as {{ adapter.quote('Col_B') }},
    99 as {{ adapter.quote('Col_C') }}
union all
select 2, 'y', 98
