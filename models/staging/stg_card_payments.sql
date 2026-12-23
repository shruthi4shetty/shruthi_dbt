with auths as (select * from {{ source('cards', 'card_authorisation') }}),
settlements as (select * from {{ source('cards', 'card_settlement') }}),
 
matched as (
    select
        coalesce(a.auth_id, s.auth_id)       as auth_id,
        s.settlement_id,
        coalesce(a.account_id, s.account_id) as account_id,
        a.response_code,
        {{ clean_code('coalesce(a.auth_currency, s.settlement_currency)') }} as currency,
        cast(a.auth_amount as numeric(18,2))       as auth_amount,
        cast(s.settlement_amount as numeric(18,2)) as settlement_amount,
        case
            when a.auth_id is null then 'SETTLED_WITHOUT_AUTH'
            when a.response_code <> '00' then 'DECLINED'
            when s.settlement_id is null then 'PENDING'
            when abs(s.settlement_amount - a.auth_amount) > 0.01 then 'AMOUNT_VARIANCE'
            else 'SETTLED'
        end as payment_status
    from auths a
    full outer join settlements s on a.auth_id = s.auth_id
)
 
select
    {{ dbt_utils.generate_surrogate_key(['auth_id', 'settlement_id']) }} as card_payment_key,
    *
from matched
 