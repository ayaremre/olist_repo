select
    o.order_id,
    o.order_purchase_timestamp,
    o.order_status,
    o.customer_id,
    c.customer_city,
    c.customer_state,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    oi.price,
    oi.freight_value,
    case
        when c.customer_state = s.seller_state then 'same_state'
        else 'different_state'
    end as state_match_type
from {{ ref('stg_olist__orders') }} as o
inner join {{ ref('stg_olist__order_items') }} as oi
    on o.order_id = oi.order_id
inner join {{ ref('stg_olist__customers') }} as c
    on o.customer_id = c.customer_id
inner join {{ ref('stg_olist__sellers') }} as s
    on oi.seller_id = s.seller_id