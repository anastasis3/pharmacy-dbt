{{ config(severity='warn') }}
-- Data quality check: a sold unit price that differs from the catalogue price is flagged for review.
select
    f.order_id,
    f.line_number,
    p.product_name,
    f.unit_price,
    p.list_price
from {{ ref('fct_order_lines') }} f
join {{ ref('dim_products') }} p on f.product_key = p.product_key
where f.unit_price <> p.list_price
