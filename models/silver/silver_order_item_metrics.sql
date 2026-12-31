select
    o.order_id,
    o.order_purchase_timestamp as order_date,
    count(oi.order_item_id) as order_item_count,
    round(sum(oi.price), 2) as order_revenue,
    round(sum(oi.freight_value), 2) as order_freight,
    round(sum(oi.price + oi.freight_value), 2) as order_total_amount
from {{ ref('stg_olist__orders') }} as o
inner join {{ ref('stg_olist__order_items') }} as oi
    on o.order_id = oi.order_id
group by
    o.order_id,
    o.order_purchase_timestamp