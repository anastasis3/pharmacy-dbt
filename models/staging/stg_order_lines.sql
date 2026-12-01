-- One row per order line. Legacy medicine ids are mapped to product names, then to the product key.
with source as (
    select * from {{ ref('raw_order_lines') }}
),

mapped as (
    select
        cast(s.order_id as integer)                                  as order_id,
        cast(s.user_id as integer)                                   as user_id,
        strptime(s.order_date, '%m/%d/%Y %H:%M')                     as ordered_at,
        cast(s.medicine_id as integer)                               as legacy_medicine_id,
        md5(lower(trim(m.product_name)))                             as product_key,
        cast(s.quantity as integer)                                  as quantity,
        cast(s.unit_price as decimal(10, 2))                         as unit_price,
        cast(s.total_cost as decimal(10, 2))                         as order_total_reported
    from source s
    left join {{ ref('legacy_medicine_id_map') }} m
        on cast(s.medicine_id as integer) = m.legacy_medicine_id
)

select
    order_id,
    row_number() over (partition by order_id order by legacy_medicine_id, quantity) as line_number,
    user_id,
    ordered_at,
    product_key,
    quantity,
    unit_price,
    quantity * unit_price                                            as line_amount,
    order_total_reported
from mapped
