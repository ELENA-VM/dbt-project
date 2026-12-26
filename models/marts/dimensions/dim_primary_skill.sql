
select
    SKILL_ID,
    IS_ACTIVE,
    TYPE,
    NAME,
    URL,
    PARENT_ID
from {{ ref('latest_skills') }}