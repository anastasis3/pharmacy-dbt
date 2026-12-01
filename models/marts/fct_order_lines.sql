-- Fact table. Grain: one row per order line.
select
    l.order_id,
    l.line_number,
    l.user_id                     as customer_id,
    l.product_key,
    cast(l.ordered_at as date)    as order_date,
    l.ordered_at,
    l.quantity,
    l.unit_price,
    l.line_amount
from {{ ref('stg_order_lines') }} l
