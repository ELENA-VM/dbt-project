{{ config(materialized='table') }}

{{ staging_model(
    raw_table_name='EMPLOYEES',
    source_table_name='employees',
    unique_key='EMPLOYEE_ID'
) }}