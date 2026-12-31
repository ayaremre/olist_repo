select
    count(order_id) as total_orders,
    cast(round(sum(order_total_amount), 2) as numeric) as total_revenue,
    cast(round(avg(order_total_amount), 2) as numeric) as aov,
    cast(round(sum(order_freight), 2) as numeric) as total_freight,
    cast(round(sum(order_freight) / nullif(sum(order_total_amount), 0) * 100, 2) as numeric) as freight_share_pct,
    cast(round(avg(order_item_count), 2) as numeric) as avg_items_per_order
from {{ ref('gold_order_revenue_summary') }}
where order_status = 'delivered'