select
    product_id,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
from {{ ref('stg_olist__products') }}
where product_weight_g <= 0
   or product_length_cm <= 0
   or product_height_cm <= 0
   or product_width_cm <= 0