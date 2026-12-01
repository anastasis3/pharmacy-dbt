-- One row per order. The export repeats the order header on every line, so it is deduplicated with ROW_NUMBER.
with headers as (
    select
        order_id,
        user_id,
        ordered_at,
        order_total_reported,
        row_number() over (partition by order_id order by line_number) as rn
    from {{ ref('stg_order_lines') }}
)

select
    order_id,
    user_id,
    ordered_at,
    order_total_reported
from headers
where rn = 1
