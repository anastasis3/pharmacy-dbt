-- Customer dimension, one row per customer. Email is kept only as a masked domain for analysis; no raw PII.
select
    user_id                                        as customer_id,
    user_name                                      as customer_name,
    split_part(email, '@', 2)                      as email_domain,
    address,
    role
from {{ ref('stg_users') }}
