-- Calendar dimension, one row per day, covering every month that has orders.
with bounds as (
    select
        date_trunc('month', min(ordered_at))::date                         as start_date,
        (date_trunc('month', max(ordered_at)) + interval 1 month)::date    as end_date
    from {{ ref('stg_orders') }}
)

select
    d::date                                   as date_day,
    year(d)                                   as year,
    month(d)                                  as month,
    strftime(d, '%Y-%m')                      as year_month,
    dayname(d)                                as day_name
from bounds, range(bounds.start_date, bounds.end_date, interval 1 day) as t(d)
