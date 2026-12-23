select
    customer_id,
    trim(city) as city,
    {{ clean_code('segment') }}     as segment,
    coalesce({{ clean_code('kyc_status') }}, 'UNKNOWN') as kyc_status,
    {{ clean_code('risk_rating') }} as risk_rating,
    customer_since,
    _source_ts as changed_at
from {{ source('core_banking', 'customer') }}
qualify row_number() over (partition by customer_id order by _source_ts desc, _loaded_at desc) = 1