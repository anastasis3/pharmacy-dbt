-- One row per product. The source has no id, so a surrogate key is built from the product name.
select
    md5(lower(trim(name)))                       as product_key,
    trim(name)                                   as product_name,
    trim(category)                               as category_name,
    cast(price as decimal(10, 2))                as list_price,
    trim(manufacturer)                           as manufacturer,
    cast(availability_status as boolean)         as is_available
from {{ ref('raw_products') }}
