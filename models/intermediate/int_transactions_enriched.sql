-- adds account, channel and INR value
with txns as (select * from {{ ref('stg_transactions') }}),
 
-- latest published rate on or before each value date (covers weekends)
fx as (
    select d.value_date, d.currency, r.fx_rate
    from (select distinct value_date, currency from txns where currency <> 'INR') d
    inner join {{ source('reference', 'fx_rate') }} r
        on r.from_currency = d.currency
       and r.to_currency = 'INR'
       and r.rate_date <= d.value_date
    qualify row_number() over (
        partition by d.value_date, d.currency order by r.rate_date desc
    ) = 1
)
 
select
    t.*,
    a.customer_id,
    a.product_code,
    a.branch_code,
    c.channel_group,
    c.is_digital,
    c.is_card_activity,
    cast(t.amount * case when t.currency = 'INR' then 1 else fx.fx_rate end as numeric(18,2)) as amount_inr,
    coalesce(t.value_date < a.open_date or t.value_date > a.close_date, false) as is_outside_account_dates
from txns t
left join {{ ref('stg_accounts') }} a on t.account_id = a.account_id
left join {{ ref('channels') }} c on t.channel = c.channel
left join fx on t.value_date = fx.value_date and t.currency = fx.currency