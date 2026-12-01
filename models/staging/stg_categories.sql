-- One row per category, with the parent category name (null for top-level categories).
select
    trim(name)                                   as category_name,
    nullif(trim(parent_category), '')            as parent_category_name
from {{ ref('raw_categories') }}
