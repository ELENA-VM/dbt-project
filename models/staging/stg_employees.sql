{{ config(materialized='incremental') }}


with employees as (
    select * from {{ source('recruitment', 'employees') }}

    {% if is_incremental() %}

    where _updated_micros > (select max(_updated_micros) from {{this}})

    {% endif %}
),

final as (
    select
        cast(_offset as bigint) as source_offset,
        employee_id,
        job_function_id,
        primary_skill_id,
        production_category,
        employment_status,
        org_category,
        org_category_type,

        to_timestamp_ntz(
            cast(work_start_micros as number) / 1000000
        ) as work_start_at,

        to_timestamp_ntz(
            cast(work_end_micros as number) / 1000000
        ) as work_end_at,

        cast(is_active as boolean) as is_active,

        to_timestamp_ntz(
            cast(_created_micros as number) / 1000000
        ) as created_at,

        to_timestamp_ntz(
            cast(_updated_micros as number) / 1000000
        ) as updated_at,

        _created_micros,
        _updated_micros,

        '{{ invocation_id }}' as batch_id

    from employees
)

select *
from final

