with clv_totals as (
    select
        sum(total_orders) as total_orders,
        sum(customer_lifetime_value) as total_revenue
    from {{ ref('gold_customer_clv_summary') }}
),

kpi_totals as (
    select
        total_orders,
        total_revenue
    from {{ ref('gold_order_summary_kpis') }}
)

select
    clv_totals.total_orders as clv_total_orders,
    kpi_totals.total_orders as kpi_total_orders,
    clv_totals.total_revenue as clv_total_revenue,
    kpi_totals.total_revenue as kpi_total_revenue
from clv_totals
cross join kpi_totals
where coalesce(clv_totals.total_orders, 0) != coalesce(kpi_totals.total_orders, 0)
   or abs(coalesce(clv_totals.total_revenue, 0) - coalesce(kpi_totals.total_revenue, 0)) > 0.01