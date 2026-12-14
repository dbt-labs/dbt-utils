{#- Column names that only resolve when quoted on case-folding adapters (issue #985) -#}
select
    1 as {{ adapter.quote('Col_A') }},
    'x' as {{ adapter.quote('Col_B') }},
    10 as {{ adapter.quote('Col_C') }}
union all
select 2, 'y', 20
