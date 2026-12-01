-- Fact table. Grain: one row per review.
select
    review_id,
    user_id       as customer_id,
    product_key,
    rating,
    comment_text
from {{ ref('stg_reviews') }}
