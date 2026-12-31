select
    p.payment_type,
    count(distinct p.order_id) as total_orders,
    cast(round(sum(p.payment_value), 2) as numeric) as total_payment_value,
    cast(round(avg(p.payment_value), 2) as numeric) as avg_payment_value
from {{ ref('stg_olist__order_payments') }} as p
inner join {{ ref('stg_olist__orders') }} as o
    on p.order_id = o.order_id
where o.order_status = 'delivered'
group by p.payment_type
order by total_orders desc