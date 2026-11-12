
{% snapshot user_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='USER_ID',
        strategy='check',
        check_cols=['RECORD_HASH'],
        invalidate_hard_deletes=False
    )
}}

SELECT
    USER_ID,
    USER_NAME,
    EMAIL,
    AGE,
    GENDER,
    MARITAL_STATUS,
    OCCUPATION,
    MONTHLY_INCOME,
    EDUCATIONAL_QUALIFICATIONS,
    FAMILY_SIZE,
    RECORD_HASH

FROM {{ ref('int_user_change_detection') }}

{% endsnapshot %}
