
SELECT
    ID,
    CANDIDATE_ID
FROM {{ source('stg_recruitment', 'stg_interviews') }}
WHERE CANDIDATE_ID IS NULL
   OR TRIM(CANDIDATE_ID) = ''
