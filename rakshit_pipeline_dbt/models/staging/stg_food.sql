
{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='FOOD_ID',
    alias='STG_FOOD'
) }}

with source_data as (

    select *
    from {{ source('raw', 'food') }}

    {% if is_incremental() %}
        where ingested_at > (
            select coalesce(max(ingested_at), '1900-01-01'::timestamp_ltz)
            from {{ this }}
        )
    {% endif %}

),

deduplicated as (

    select
        trim(f_id) as food_id,
        trim(item) as item,
        trim(veg_or_non_veg) as veg_or_non_veg,
        ingested_at,
        source_file,
        source_row_number

    from source_data

    qualify row_number() over (
        partition by trim(f_id)
        order by ingested_at desc,
                 source_file desc,
                 source_row_number desc
    ) = 1

),

cleaned as (

    select
        food_id,
        item,

        case
            when upper(trim(veg_or_non_veg)) = 'VEG'
                then 'Veg'

            when upper(trim(veg_or_non_veg)) in ('NON-VEG', 'NON VEG')
                then 'Non-veg'

            else trim(veg_or_non_veg)
        end as veg_or_non_veg,

        ingested_at,
        source_file,
        source_row_number

    from deduplicated

    where food_id is not null
      and item is not null
      and veg_or_non_veg is not null

)

select *
from cleaned
