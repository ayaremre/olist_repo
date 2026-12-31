select
    order_id,
    count(*) as payment_record_count,
    round(sum(payment_value), 2) as total_payment_value
from {{ ref('stg_olist__order_payments') }}
group by order_id