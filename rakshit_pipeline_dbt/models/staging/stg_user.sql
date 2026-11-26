
{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='USER_ID',
    on_schema_change='sync_all_columns',
    alias='STG_USERS'
) }}

with source_data as (

    select *
    from {{ source('raw', 'users') }}

    {% if is_incremental() %}
        where ingested_at >= (
            select dateadd(
                minute, -30, coalesce(
                    max(ingested_at),
                    '1900-01-01'::timestamp_ltz
                )
            )
            from {{ this }}
        )
    {% endif %}

),

deduplicated as (

    select
        try_to_number(user_id) as user_id,
        trim(name) as user_name,
        lower(trim(email)) as email,
        try_to_number(age) as age,
        trim(gender) as gender,
        trim(marital_status) as marital_status,
        trim(occupation) as occupation,
        trim(monthly_income) as monthly_income,
        trim(educational_qualifications)
            as educational_qualifications,
        try_to_number(family_size) as family_size,
        ingested_at,
        source_file,
        source_row_number

    from source_data

    qualify row_number() over (
        partition by try_to_number(user_id)
        order by ingested_at desc,
                 source_file desc,
                 source_row_number desc
    ) = 1

),

cleaned as (

    select *
    from deduplicated

    where user_id is not null
      and user_name is not null

)

select *
from cleaned