select
    customer_unique_id,
    count(order_id) as total_orders,
    cast(round(sum(order_total_amount), 2) as numeric) as customer_lifetime_value,
    cast(round(avg(order_total_amount), 2) as numeric) as avg_order_value,
    min(date(order_purchase_timestamp)) as first_order_date,
    max(date(order_purchase_timestamp)) as last_order_date,
    case
        when count(order_id) > 1 then 'repeat'
        else 'one_time'
    end as customer_type
from {{ ref('silver_customer_order_metrics') }}
where order_status = 'delivered'
group by customer_unique_id
order by customer_lifetime_value desc