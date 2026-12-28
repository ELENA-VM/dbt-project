SELECT
    SKILL_ID,
    PARENT_ID,
    NAME
FROM {{ ref('stg_skills') }}
WHERE SKILL_ID = PARENT_ID