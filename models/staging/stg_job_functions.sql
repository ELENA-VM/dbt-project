{{ config(materialized='table') }}

{{ staging_model(
    raw_table_name='JOB_FUNCTIONS',
    source_table_name='job_functions',
    unique_key='JOB_FUNCTION_ID'
) }}