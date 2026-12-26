{{ config(materialized='table') }}

{{ staging_model(
    raw_table_name='CANDIDATES',
    source_table_name='candidates',
    unique_key='CANDIDATE_ID'
) }}