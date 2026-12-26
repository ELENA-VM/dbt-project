
{% macro get_columns(raw_table_name) %}

    {% set query %}
        select
            raw_column_name,
            target_column_name,
            target_data_type
        from {{ ref('metadata_config') }}
        where upper(raw_table_name) = upper('{{ raw_table_name }}')
        order by target_order_num
    {% endset %}

    {% if execute %}

        {% set results = run_query(query) %}
        {% set columns = [] %}

        {% for row in results.rows %}

            {% set expression %}
                cast({{ adapter.quote(row[0]) }} as {{ row[2] }}) as {{ adapter.quote(row[1]) }}
            {% endset %}

            {% do columns.append(expression | trim) %}

        {% endfor %}

        {{ return(columns) }}

    {% else %}
        {{ return([]) }}
    {% endif %}

{% endmacro %}
