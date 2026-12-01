{#
  SCD Type 2 history for customers: when a customer's address or role changes,
  dbt closes the old row (dbt_valid_to) and inserts a new one.
#}
{% snapshot customers_snapshot %}
{{
    config(
        target_schema='snapshots',
        unique_key='user_id',
        strategy='check',
        check_cols=['address', 'role']
    )
}}
select user_id, user_name, address, role
from {{ ref('stg_users') }}
{% endsnapshot %}
