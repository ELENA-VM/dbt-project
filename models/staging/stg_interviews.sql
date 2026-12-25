{{ config(
    materialized='incremental',
    unique_key='id'  ) }}


with interviews as (
    select * from {{ source('recruitment', 'interviews') }}

    {% if is_incremental() %}

    where _updated_micros > (select max(_updated_micros) from {{this}})

    {% endif %}
),

final as (
    select
        cast(_offset as bigint) as source_offset,

        id as interview_id,
        candidate_id,
        candidate_type,
        status as interview_status,
        interviewer_id,
        location as interview_location,
        logged,
        media_available,
        run_type,
        type as interview_type,
        media_status,
        invite_answer_status,

        to_timestamp_ntz(
            cast(_created_micros as number) / 1000000
        ) as created_at,

        to_timestamp_ntz(
            cast(_updated_micros as number) / 1000000
        ) as updated_at,

        _created_micros,
        _updated_micros,

        '{{ invocation_id }}' as batch_id
    from interviews
)

select *
from final
