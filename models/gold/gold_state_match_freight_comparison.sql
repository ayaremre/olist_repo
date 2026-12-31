select
    state_match_type,
    count(order_id) as total_orders,
    cast(round(avg(order_item_count), 2) as numeric) as avg_items_per_order,
    cast(round(avg(seller_count), 2) as numeric) as avg_seller_count,
    cast(round(avg(total_price), 2) as numeric) as avg_order_price,
    cast(round(avg(total_freight), 2) as numeric) as avg_freight,
    cast(round(sum(total_freight), 2) as numeric) as total_freight,
    cast(round(avg(total_freight / nullif(total_price, 0)) * 100, 2) as numeric) as avg_freight_to_price_pct
from {{ ref('silver_order_geography_summary') }}
where order_status = 'delivered'
group by state_match_type
order by avg_freight desc