{{ config(severity = 'warn') }}

select
    customer_unique_id,
    count(distinct customer_city) as city_count,
    count(distinct customer_state) as state_count
from {{ ref('stg_olist__customers') }}
group by customer_unique_id
having count(distinct customer_city) > 1
    or count(distinct customer_state) > 1