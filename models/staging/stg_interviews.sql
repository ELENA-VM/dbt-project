{{ config(materialized='table') }}

{{ staging_model(
    raw_table_name='INTERVIEWS',
    source_table_name='interviews',
    unique_key='ID'
) }}