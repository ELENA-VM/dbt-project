{{ config(
    materialized='incremental',
    unique_key='id',
    on_schema_change='fail'  ) }}


with job_functions as (
    select * from {{ source('recruitment', 'job_functions') }}

    {% if is_incremental() %}

    where _updated_micros > (select max(_updated_micros) from {{this}})

    {% endif %}
),

final as (
    select
        cast(_offset as bigint) as source_offset,

        job_function_id,
        base_name,
        category,
        cast(is_active as boolean) as is_active,

        cast(level as integer) as job_level,
        track,
        seniority_level,
        cast(seniority_index as integer) as seniority_index,

        to_timestamp_ntz(
            cast(_created_micros as number) / 1000000
        ) as created_at,

        to_timestamp_ntz(
           cast(_updated_micros as number) / 1000000
        ) as updated_at,

        _created_micros,
        _updated_micros,

        '{{ invocation_id }}' as batch_id
    from job_functions
)

select *
from final
