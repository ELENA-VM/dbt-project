
select
    JOB_FUNCTION_ID,
    BASE_NAME,
    CATEGORY,
    IS_ACTIVE,
    JOB_LEVEL,
    TRACK,
    SENIORITY_LEVEL,
    SENIORITY_INDEX

from {{ ref('latest_job_functions') }}
