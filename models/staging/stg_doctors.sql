-- One row per doctor; the export has no id, so the license number is the natural key.
select
    trim(license_number)                                   as license_number,
    trim(name)                                             as doctor_name,
    trim(specialization)                                   as specialization,
    lower(trim(email))                                     as email
from {{ ref('raw_doctors') }}
