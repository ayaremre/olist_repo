select
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    coalesce(sim.order_item_count, 0) as order_item_count,
    coalesce(sim.order_revenue, 0) as order_revenue,
    coalesce(sim.order_freight, 0) as order_freight,
    coalesce(sim.order_total_amount, 0) as order_total_amount,
    coalesce(spm.payment_record_count, 0) as payment_record_count,
    coalesce(spm.total_payment_value, 0) as total_payment_value
from {{ ref('stg_olist__orders') }} as o
left join {{ ref('silver_order_item_metrics') }} as sim
    on o.order_id = sim.order_id
left join {{ ref('silver_order_payment_metrics') }} as spm
    on o.order_id = spm.order_id