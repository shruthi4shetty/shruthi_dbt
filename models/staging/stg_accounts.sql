with holders as (
    select account_id, count(*) as holder_count
    from {{ source('core_banking', 'account_holder') }}
    group by account_id
)
 
select
    a.account_id,
    a.primary_customer_id as customer_id,
    {{ clean_code('a.product_code') }}   as product_code,
    {{ clean_code('a.branch_code') }}    as branch_code,
    {{ clean_code('a.account_status') }} as account_status,
    a.open_date,
    a.close_date,
    cast(a.opening_balance_2025 as numeric(18,2)) as opening_balance,
    h.holder_count
from {{ source('core_banking', 'account') }} a
left join holders h on a.account_id = h.account_id