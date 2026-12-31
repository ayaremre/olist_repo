select
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    coalesce(sim.order_item_count, 0) as order_item_count,
    coalesce(sim.order_revenue, 0) as order_revenue,
    coalesce(sim.order_freight, 0) as order_freight,
    coalesce(sim.order_total_amount, 0) as order_total_amount
from {{ ref('stg_olist__orders') }} as o
inner join {{ ref('stg_olist__customers') }} as c
    on o.customer_id = c.customer_id
left join {{ ref('silver_order_item_metrics') }} as sim
    on o.order_id = sim.order_id