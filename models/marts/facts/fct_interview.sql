with status_history as (

    select
        INTERVIEW_ID,
        UPDATED_AT,
        SOURCE_OFFSET,
        INTERVIEW_STATUS,

        lag(INTERVIEW_STATUS) over (
            partition by INTERVIEW_ID order by UPDATED_AT, SOURCE_OFFSET
        ) as PREVIOUS_STATUS

    from {{ ref('stg_interviews') }}

),

status_transitions as (

    select *
    from status_history
    where PREVIOUS_STATUS is null
       or INTERVIEW_STATUS <> PREVIOUS_STATUS

),

first_pending_feedback as (

    select *
    from status_transitions
    where INTERVIEW_STATUS = 'PENDING_FEEDBACK'

    qualify row_number() over (
        partition by INTERVIEW_ID
        order by UPDATED_AT, SOURCE_OFFSET
    ) = 1

),

last_in_progress as (

    select
        p.INTERVIEW_ID,
        s.UPDATED_AT as IN_PROGRESS_DATETIME

    from first_pending_feedback p

    inner join status_transitions s
        on p.INTERVIEW_ID = s.INTERVIEW_ID
       and s.INTERVIEW_STATUS = 'IN_PROGRESS'
       and (
            s.UPDATED_AT < p.UPDATED_AT
            or (
                s.UPDATED_AT = p.UPDATED_AT
                and s.SOURCE_OFFSET < p.SOURCE_OFFSET
            )
       )

    qualify row_number() over (
        partition by p.INTERVIEW_ID
        order by s.UPDATED_AT desc, s.SOURCE_OFFSET desc
    ) = 1

),

first_completed as (

    select
        p.INTERVIEW_ID,
        s.UPDATED_AT as COMPLETED_DATETIME

    from first_pending_feedback p

    inner join status_transitions s
        on p.INTERVIEW_ID = s.INTERVIEW_ID
       and s.INTERVIEW_STATUS = 'COMPLETED'
       and (
            s.UPDATED_AT > p.UPDATED_AT
            or (
                s.UPDATED_AT = p.UPDATED_AT
                and s.SOURCE_OFFSET > p.SOURCE_OFFSET
            )
       )

    qualify row_number() over (
        partition by p.INTERVIEW_ID
        order by s.UPDATED_AT, s.SOURCE_OFFSET
    ) = 1

),

other_status_dates as (

    select
        INTERVIEW_ID,

        min(iff(
            INTERVIEW_STATUS = 'REQUESTED',
            UPDATED_AT, null
        )) as REQUESTED_DATETIME,

        min(iff(
            INTERVIEW_STATUS = 'SCHEDULED',
            UPDATED_AT, null
        )) as SCHEDULED_DATETIME,

        min(iff(
            INTERVIEW_STATUS = 'CANCELLED',
            UPDATED_AT, null
        )) as CANCELLED_DATETIME

    from status_transitions
    group by INTERVIEW_ID

),

current_interviews as (

    select *
    from {{ ref('stg_interviews') }}
    where ROW_IS_ACTIVE = 1

)

select
    i.SOURCE_OFFSET,
    i.INTERVIEW_ID,
    i.CANDIDATE_TYPE,
    i.CANDIDATE_ID,
    i.INTERVIEWER_ID,
    i.INTERVIEW_STATUS,
    i.LOCATION,
    i.LOGGED,
    i.MEDIA_AVAILABLE,
    i.RUN_TYPE,
    i.INTERVIEW_TYPE,
    i.MEDIA_STATUS,
    i.INVITE_ANSWER_STATUS,
    i.CREATED_AT,
    i.CREATED_AT::date as CREATED_DATE,
    d.REQUESTED_DATETIME,
    d.SCHEDULED_DATETIME,
    ip.IN_PROGRESS_DATETIME,
    p.UPDATED_AT as PENDING_FEEDBACK_DATETIME,
    c.COMPLETED_DATETIME,
    d.CANCELLED_DATETIME,

    datediff(
        second,
        ip.IN_PROGRESS_DATETIME,
        p.UPDATED_AT
    ) as INTERVIEW_DURATION,

    datediff(
        second,
        p.UPDATED_AT,
        c.COMPLETED_DATETIME
    ) as FEEDBACK_DELAY

from current_interviews i
left join other_status_dates d on i.INTERVIEW_ID = d.INTERVIEW_ID
left join first_pending_feedback p on i.INTERVIEW_ID = p.INTERVIEW_ID
left join last_in_progress ip on i.INTERVIEW_ID = ip.INTERVIEW_ID 
left join first_completed c on i.INTERVIEW_ID = c.INTERVIEW_ID
