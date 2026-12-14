with cleaned as (
    {{ dbt_utils.nullcheck_table(ref('data_nullcheck_quoted'), quote_identifiers=true) }}
)

select 1 as unexpected_result
from cleaned
having count(*) <> 2
    or count(case when row_id = 1
                  and {{ adapter.quote('Customer Name') }} is null
                  and {{ adapter.quote('Order Amount') }} = 0
                  and {{ adapter.quote('order') }} = 'ready' then 1 end) <> 1
    or count(case when row_id = 2
                  and {{ adapter.quote('Customer Name') }} = 'Alex'
                  and {{ adapter.quote('Order Amount') }} = 42
                  and {{ adapter.quote('order') }} is null then 1 end) <> 1
