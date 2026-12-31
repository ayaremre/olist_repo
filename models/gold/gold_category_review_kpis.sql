select
    coalesce(t.product_category_name_english, s.product_category_name) as product_category,
    count(*) as total_items,
    count(distinct s.order_id) as total_orders,
    cast(round(avg(s.review_score), 2) as numeric) as avg_review_score,
    cast(round(avg(s.price), 2) as numeric) as avg_item_price,
    cast(round(sum(s.price), 2) as numeric) as total_sales_value
from {{ ref('silver_order_review_product_metrics') }} as s
left join {{ ref('stg_olist__product_category_name_translation') }} as t
    on s.product_category_name = t.product_category_name
group by product_category
order by avg_review_score desc, total_orders desc