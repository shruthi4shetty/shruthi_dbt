select
    txn_id,
    account_id,
    posting_ts,
    value_date,
    {{ clean_code('channel') }}  as channel,
    {{ clean_code('dr_cr') }}    as dr_cr,
    {{ clean_code('currency') }} as currency,
    cast(abs(amount) as numeric(18,2)) as amount,
    cast({{ signed_amount('amount', 'dr_cr') }} as numeric(18,2)) as signed_amount,
    reversal_of_txn_id,
    _loaded_at as loaded_at
from {{ source('core_banking', 'transactions') }}
qualify row_number() over (partition by txn_id order by _loaded_at desc) = 1
 