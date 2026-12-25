{{ config(materialized='table') }}

select
    cast(_offset as bigint) as source_offset,
    candidate_id,
    primary_skill_id,
    staffing_status,
    english_level,
    job_function_id,
    _created_micros,
    _updated_micros,
    to_timestamp_ntz(
        cast(_created_micros as number) / 1000000
    ) as created_at,

    to_timestamp_ntz(
        cast(_updated_micros as number) / 1000000
    ) as updated_at

from {{ source('recruitment', 'candidates') }}