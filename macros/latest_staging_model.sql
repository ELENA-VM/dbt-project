
{% macro latest_staging_model(staging_model_name) %}

    select *
    from {{ ref(staging_model_name) }}
    where ROW_IS_ACTIVE = 1

{% endmacro %}
