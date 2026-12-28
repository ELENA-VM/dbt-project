{{ config(materialized='table') }}

with staged_candidates as (

    {{ staging_model(
        raw_table_name='CANDIDATES',
        source_table_name='candidates',
        unique_key='CANDIDATE_ID'
    ) }}

)

select
    * exclude (PRIMARY_SKILL_ID),

    case
        when REGEXP_LIKE(
            TRIM(PRIMARY_SKILL_ID),
            '^[0-9]+$'
        )
        and exists (
            select 1
            from {{ ref('stg_skills') }} s
            where s.skill_id = staged_candidates.PRIMARY_SKILL_ID
        )
        then PRIMARY_SKILL_ID
        else NULL
    end as PRIMARY_SKILL_ID

from staged_candidates