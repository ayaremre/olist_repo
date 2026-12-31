{{ config(severity = 'warn') }}

select
    order_id,
    order_approved_at,
    order_delivered_customer_date
from {{ ref('stg_olist__orders') }}
where order_delivered_customer_date < order_approved_at