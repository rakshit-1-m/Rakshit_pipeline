
{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='RESTAURANT_ID',
    alias='STG_RESTAURANTS'
) }}

with source_data as (

    select *
    from {{ source('raw', 'restaurant') }}

    {% if is_incremental() %}
        where ingested_at > (
            select coalesce(
                max(ingested_at),
                '1900-01-01'::timestamp_ltz
            )
            from {{ this }}
        )
    {% endif %}

),

deduplicated as (

    select
        try_to_number(id) as restaurant_id,
        trim(name) as restaurant_name,
        trim(city) as city,
        try_to_double(rating) as rating,
        trim(rating_count) as rating_count,
        try_to_number(
            regexp_replace(cost, '[^0-9]', '')
        ) as cost,
        trim(cuisine) as cuisine,
        trim(lic_no) as license_number,
        trim(link) as restaurant_link,
        trim(address) as address,
        trim(menu) as menu_path,

        ingested_at,
        source_file,
        source_row_number

    from source_data

    qualify row_number() over (
        partition by try_to_number(id)
        order by ingested_at desc,
                 source_file desc,
                 source_row_number desc
    ) = 1

),

cleaned as (

    select *
    from deduplicated

    where restaurant_id is not null
      and restaurant_name is not null

)

select *
from cleaned
