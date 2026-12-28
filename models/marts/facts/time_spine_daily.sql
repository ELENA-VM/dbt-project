{{
    config(
        materialized = 'table'
    )
}}

with dates as (

    select
        dateadd(
            day,
            seq4(),
            '2000-01-01'::date
        )::date as date_day

    from table(
        generator(rowcount => 20000)
    )

)

select
    date_day
from dates
where date_day <= '2054-10-03'::date