{% set trap_config = fromjson(var('interview_time_trap_config')) %}

with trap_results as (

    {% for trap in trap_config %}

        {% if not loop.first %}
            union all
        {% endif %}

        {% if trap.scope == 'SAME_INTERVIEW' %}

            {% set start_column = trap.start_event ~ '_DATETIME' %}
            {% set end_column = trap.end_event ~ '_DATETIME' %}

            select
                i.CANDIDATE_ID,
                '{{ trap.name }}' as INTERVIEW_TIME_TRAP_NAME,

                datediff(
                    second,
                    i.{{ start_column }},
                    i.{{ end_column }}
                ) as TRAP_DURATION,

                i.{{ start_column }} as TRAP_START_DATETIME,
                i.{{ end_column }} as TRAP_END_DATETIME,
                i.INTERVIEW_ID as TRAP_START_INTERVIEW_ID

            from {{ ref('fct_interview') }} i

            where i.{{ start_column }} is not null
              and i.{{ end_column }} is not null

        {% elif trap.scope == 'SAME_CANDIDATE' %}

            select
                start_i.CANDIDATE_ID,
                '{{ trap.name }}' as INTERVIEW_TIME_TRAP_NAME,

                datediff(
                    second,
                    start_i.COMPLETED_DATETIME,
                    end_i.CREATED_AT
                ) as TRAP_DURATION,

                start_i.COMPLETED_DATETIME as TRAP_START_DATETIME,
                end_i.CREATED_AT as TRAP_END_DATETIME,
                start_i.INTERVIEW_ID as TRAP_START_INTERVIEW_ID

            from {{ ref('fct_interview') }} start_i

            inner join {{ ref('fct_interview') }} end_i
                on start_i.CANDIDATE_ID = end_i.CANDIDATE_ID
               and start_i.INTERVIEW_ID <> end_i.INTERVIEW_ID
               and end_i.INTERVIEW_TYPE = '{{ trap.end_type }}'
               and end_i.CREATED_AT > start_i.COMPLETED_DATETIME

            where start_i.INTERVIEW_TYPE = '{{ trap.start_type }}'
              and start_i.COMPLETED_DATETIME is not null

            qualify row_number() over (
                partition by start_i.CANDIDATE_ID
                order by
                    start_i.COMPLETED_DATETIME,
                    start_i.INTERVIEW_ID,
                    end_i.CREATED_AT,
                    end_i.INTERVIEW_ID
            ) = 1

        {% endif %}

    {% endfor %}

)

select
    CANDIDATE_ID,
    INTERVIEW_TIME_TRAP_NAME,
    TRAP_DURATION,
    TRAP_START_DATETIME,
    TRAP_END_DATETIME,
    TRAP_START_INTERVIEW_ID

from trap_results
