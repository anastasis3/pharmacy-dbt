-- Report: revenue, units and orders per month and category (the same question as the Power BI report).
select
    d.year_month,
    p.top_category_name,
    count(distinct f.order_id)        as orders,
    sum(f.quantity)                   as units_sold,
    sum(f.line_amount)                as revenue
from {{ ref('fct_order_lines') }} f
join {{ ref('dim_products') }} p on f.product_key = p.product_key
join {{ ref('dim_date') }} d on f.order_date = d.date_day
group by 1, 2
order by 1, 2
