-- one exception report across banking, cards and ledger
select 'DUPLICATE_DELIVERY' as exception_type, txn_id as reference_id
from {{ source('core_banking', 'transactions') }}
group by txn_id
having count(*) > 1
 
union all
select 'QUARANTINED', txn_id from {{ source('core_banking', 'transactions_quarantine') }}
 
union all
select 'OUTSIDE_ACCOUNT_DATES', txn_id from {{ ref('fct_transactions') }} where is_outside_account_dates
 
union all
select 'CARD_' || payment_status, auth_id
from {{ ref('stg_card_payments') }}
where payment_status in ('SETTLED_WITHOUT_AUTH', 'AMOUNT_VARIANCE')
 
union all
select 'GL_UNBALANCED_BATCH', journal_batch_id
from {{ source('ledger', 'gl_journal_line') }}
group by journal_batch_id
having sum(case when dr_cr = 'DR' then amount else -amount end) <> 0