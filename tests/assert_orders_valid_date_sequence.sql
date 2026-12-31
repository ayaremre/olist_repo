select
    order_id,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_customer_date,
    order_estimated_delivery_date
from {{ ref('stg_olist__orders') }}
where order_approved_at < order_purchase_timestamp
   or order_delivered_customer_date < order_purchase_timestamp
   or order_estimated_delivery_date < order_purchase_timestamp