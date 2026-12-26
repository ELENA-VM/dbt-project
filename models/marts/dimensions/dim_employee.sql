
{{ config(materialized='table') }}

select
    SOURCE_OFFSET,
    EMPLOYEE_ID,
    JOB_FUNCTION_ID,
    PRIMARY_SKILL_ID,
    PRODUCTION_CATEGORY,
    EMPLOYMENT_STATUS,
    ORG_CATEGORY,
    ORG_CATEGORY_TYPE,

    dateadd(
        microsecond,
        try_to_number(WORK_START_MICROS),
        '1970-01-01'::timestamp_ntz
    )::date as WORK_START_DATE,

    case
        when WORK_END_MICROS is not null then
            dateadd(
                microsecond,
                try_to_number(WORK_END_MICROS),
                '1970-01-01'::timestamp_ntz
            )::date
    end as WORK_END_DATE,

    IS_ACTIVE,

    ROW_VALID_FROM as VALID_FROM_DATETIME,
    ROW_VALID_TO as VALID_TO_DATETIME

from {{ ref('stg_employees') }}
