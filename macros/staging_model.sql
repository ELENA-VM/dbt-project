{% macro staging_model(raw_table_name, source_table_name, unique_key, where_condition=none) %}

    {% set columns = get_columns(raw_table_name) %}

    with source_data as (

        select
            *,
            try_to_number(_UPDATED_MICROS) as updated_micros_num,
            to_timestamp_ntz(
                try_to_number(_UPDATED_MICROS) / 1000000
            ) as updated_at,
            to_timestamp_ntz(
                try_to_number(_CREATED_MICROS) / 1000000
            ) as created_at

        from {{ source('recruitment', source_table_name) }}

        {% if where_condition %}
            where {{ where_condition }}
        {% endif %}

    ),

    versioned as (

        select
            *,
            lead(updated_at) over (
                partition by {{ adapter.quote(unique_key) }}
                order by updated_micros_num, try_to_number(_OFFSET)
            ) as next_updated_at,

            row_number() over (
                partition by {{ adapter.quote(unique_key) }}
                order by updated_micros_num desc, try_to_number(_OFFSET) desc
            ) as version_num

        from source_data

    )

    select
        {{ columns | join(',\n        ') }},

        created_at as CREATED_AT,
        updated_at as UPDATED_AT,

        updated_at as ROW_VALID_FROM,

        coalesce(
            next_updated_at,
            to_timestamp_ntz('9999-12-31 00:00:00')
        ) as ROW_VALID_TO,

        case
            when version_num = 1 then 1
            else 0
        end as ROW_IS_ACTIVE

    from versioned

{% endmacro %}
