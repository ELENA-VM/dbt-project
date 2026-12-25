{{ config(
    materialized='incremental',
    unique_key='id',
    on_schema_change='append_new_columns'  ) }}


with skills as (
    select * from {{ source('recruitment', 'skills') }}

    {% if is_incremental() %}

    where _updated_micros > (select max(_updated_micros) from {{this}})

    {% endif %}
),

final as (
    select
        cast(_offset as bigint) as source_offset,

        id skill_id,

        cast(is_active as boolean) as is_active,
        cast(is_primary as boolean) as is_primary,
        cast(is_key as boolean) as is_key,

        is_key_reason,
        type as skill_type,
        name as skill_name,
        url,

        parent_id,

        to_timestamp_ntz(
            cast(_created_micros as number) / 1000000
        ) as created_at,

        to_timestamp_ntz(
           cast(_updated_micros as number) / 1000000
        ) as updated_at,

        _created_micros,
        _updated_micros,

        '{{ invocation_id }}' as batch_id
    from skills
)

select *
from final


