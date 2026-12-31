select
    delivery_status,
    count(*) as total_items,
    count(distinct order_id) as total_orders,
    cast(round(avg(review_score), 2) as numeric) as avg_review_score
from {{ ref('silver_order_review_product_metrics') }}
group by delivery_status
order by avg_review_score desc