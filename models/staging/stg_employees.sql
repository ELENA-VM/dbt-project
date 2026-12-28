{{ config(materialized='table') }}

with staged_employees as (

    {{ staging_model(
        raw_table_name='EMPLOYEES',
        source_table_name='employees',
        unique_key='EMPLOYEE_ID',
        where_condition='EMPLOYEE_ID IS NOT NULL'
    ) }}

)

select
    * exclude (PRIMARY_SKILL_ID, JOB_FUNCTION_ID),

    case
        when exists (
            select 1
            from {{ ref('stg_skills') }} s
            where s.skill_id = staged_employees.PRIMARY_SKILL_ID
        )
        then PRIMARY_SKILL_ID
        else NULL
    end as PRIMARY_SKILL_ID,

    case
        when exists (
            select 1
            from {{ ref('stg_job_functions') }} j
            where j.job_function_id = staged_employees.JOB_FUNCTION_ID
        )
        then JOB_FUNCTION_ID
        else NULL
    end as JOB_FUNCTION_ID

from staged_employees