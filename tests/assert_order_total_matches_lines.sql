{{ config(severity='warn') }}
-- Data quality check: the order total in the source should equal the sum of its lines.
select
    o.order_id,
    o.order_total_reported,
    sum(l.line_amount)  as lines_total
from {{ ref('stg_orders') }} o
join {{ ref('stg_order_lines') }} l on o.order_id = l.order_id
group by 1, 2
having abs(o.order_total_reported - sum(l.line_amount)) > 0.01
