{{ config(materialized='table') }}
 
select
    a.*,
    p.product_name,
    p.product_family,
    p.currency as account_currency,
    b.branch_name,
    b.city as branch_city,
    b.region
from {{ ref('stg_accounts') }} a
left join {{ source('reference', 'product') }} p on a.product_code = p.product_code
left join {{ source('reference', 'branch') }} b on a.branch_code = b.branch_code
 
 