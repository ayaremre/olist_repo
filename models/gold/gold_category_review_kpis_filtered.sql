select *
from {{ ref('gold_category_review_kpis') }}
where total_orders >= 100
order by avg_review_score desc, total_orders desc