
SELECT
    ID,
    PARENT_ID,
    NAME
FROM {{ source('stg_recruitment', 'stg_skills') }}
WHERE ID = PARENT_ID
