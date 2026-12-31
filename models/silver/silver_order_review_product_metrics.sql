select
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    oi.order_item_id,
    oi.product_id,
    p.product_category_name,
    oi.price,
    oi.freight_value,
    r.review_score,
    case
        when o.order_delivered_customer_date > o.order_estimated_delivery_date then 'delayed'
        else 'on_time'
    end as delivery_status
from {{ ref('stg_olist__orders') }} as o
inner join {{ ref('stg_olist__order_items') }} as oi
    on o.order_id = oi.order_id
inner join {{ ref('stg_olist__products') }} as p
    on oi.product_id = p.product_id
inner join {{ ref('stg_olist__order_reviews') }} as r
    on o.order_id = r.order_id
where o.order_status = 'delivered'