{{ config(materialized='table') }}

{{ staging_model(
    raw_table_name='SKILLS',
    source_table_name='skills',
    unique_key='ID',
    where_condition="NAME IS NOT NULL AND TRIM(NAME) != ''"
) }}
