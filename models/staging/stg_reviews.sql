-- One row per review. Reviews reference medicines by name, so the product key is built the same way as in stg_products.
select
    row_number() over (order by user_id, medicine_name)   as review_id,
    cast(user_id as integer)                              as user_id,
    md5(lower(trim(medicine_name)))                       as product_key,
    cast(rating as integer)                               as rating,
    trim(comments)                                        as comment_text
from {{ ref('raw_reviews') }}
