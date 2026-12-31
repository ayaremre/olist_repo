select
    order_id,
    order_purchase_timestamp,
    order_status,
    customer_id,
    customer_city,
    customer_state,
    count(order_item_id) as order_item_count,
    count(distinct seller_id) as seller_count,
    count(distinct seller_state) as seller_state_count,
    round(sum(price), 2) as total_price,
    round(sum(freight_value), 2) as total_freight,
    sum(case when customer_state = seller_state then 1 else 0 end) as same_state_item_count,
    sum(case when customer_state != seller_state then 1 else 0 end) as different_state_item_count,
    case
        when sum(case when customer_state != seller_state then 1 else 0 end) = 0 then 'same_state_only'
        when sum(case when customer_state = seller_state then 1 else 0 end) = 0 then 'different_state_only'
        else 'mixed_state'
    end as state_match_type
from {{ ref('silver_order_geography_metrics') }}
group by
    order_id,
    order_purchase_timestamp,
    order_status,
    customer_id,
    customer_city,
    customer_state