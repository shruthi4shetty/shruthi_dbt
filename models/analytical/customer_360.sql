-- Customer analytics and behavioural (ML) features
with as_of as (
    select max(value_date) as as_of_date from {{ ref('fct_transactions') }}
),
 
txns as (
    select
        t.customer_id,
        count(*) as txn_count,
        sum(case when t.value_date > {{ dbt.dateadd('day', -90, 'x.as_of_date') }} then 1 else 0 end) as txn_count_90d,
        {{ dbt.datediff('max(t.value_date)', 'max(x.as_of_date)', 'day') }} as days_since_last_txn,
        round(avg(case when t.is_digital then 1.0 else 0.0 end), 3) as digital_share,
        sum(case when t.dr_cr = 'CR' then t.amount_inr else -t.amount_inr end) as net_flow_inr,
        sum(case when t.is_card_activity and t.dr_cr = 'DR' then t.amount_inr else 0 end) as card_spend_inr
    from {{ ref('fct_transactions') }} t
    cross join as_of x
    group by t.customer_id
),
 
accounts as (
    select customer_id, count(*) as account_count
    from {{ ref('dim_accounts') }}
    group by customer_id
),
 
declines as (
    select a.customer_id, count(*) as card_declines
    from {{ ref('stg_card_payments') }} p
    inner join {{ ref('dim_accounts') }} a on p.account_id = a.account_id
    where p.payment_status = 'DECLINED'
    group by a.customer_id
)
 
select
    c.customer_id, c.city, c.segment, c.kyc_status, c.risk_rating,
    coalesce(a.account_count, 0) as account_count,
    coalesce(t.txn_count, 0) as txn_count,
    coalesce(t.txn_count_90d, 0) as txn_count_90d,
    t.days_since_last_txn,
    t.digital_share,
    coalesce(t.net_flow_inr, 0) as net_flow_inr,
    coalesce(t.card_spend_inr, 0) as card_spend_inr,
    coalesce(d.card_declines, 0) as card_declines
from {{ ref('dim_customer') }} c
left join accounts a on c.customer_id = a.customer_id
left join txns t on c.customer_id = t.customer_id
left join declines d on c.customer_id = d.customer_id