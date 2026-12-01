-- Product dimension, one row per product, with its category and top-level category.
select
    p.product_key,
    p.product_name,
    p.category_name,
    coalesce(c.parent_category_name, p.category_name)   as top_category_name,
    p.manufacturer,
    p.list_price,
    p.is_available
from {{ ref('stg_products') }} p
left join {{ ref('stg_categories') }} c
    on p.category_name = c.category_name
