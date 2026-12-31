select
    date_trunc(date(order_purchase_timestamp), month) as order_month,
    count(order_id) as total_orders,
    cast(round(sum(order_total_amount), 2) as numeric) as total_revenue,
    cast(round(avg(order_total_amount), 2) as numeric) as aov
from {{ ref('gold_order_revenue_summary') }}
where order_status = 'delivered'
  and date(order_purchase_timestamp) >= '2017-01-01'
group by order_month
order by order_month