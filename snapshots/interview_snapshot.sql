{% snapshot interview_snapshot %}
{{
    config(
        target_schema='snapshots',
        unique_key='interview_id',
        strategy='timestamp',
        updated_at='updated_at',
        hard_deletes='invalidate'
    )
}}

    select * from {{ source('stg_recruitment', 'stg_interviews') }}
{% endsnapshot %}