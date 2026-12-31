with source as (
    select * from {{ source('olist', 'olist_products_dataset') }}
),

renamed as (
    select
        product_id,
        coalesce(lower(trim(product_category_name)), 'unknown') as product_category_name,
        case
            when product_weight_g <= 0 then null
            else product_weight_g
        end as product_weight_g,
        product_length_cm,
        product_height_cm,
        product_width_cm
    from source
)

select * from renamed