-- One row per user. Password hashes and phone numbers are dropped here so they never reach the marts.
select
    cast(user_id as integer)        as user_id,
    trim(name)                      as user_name,
    lower(trim(email))              as email,
    trim(address)                   as address,
    lower(trim(role))               as role
from {{ ref('raw_users') }}
