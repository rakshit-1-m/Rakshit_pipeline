with source_data as (

    select *
    from {{ source('raw', 'food') }}

),

deduplicated as (

    select distinct
        trim(f_id) as food_id,
        trim(item) as item,
        trim(veg_or_non_veg) as veg_or_non_veg
    from source_data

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

            else veg_or_non_veg
        end as veg_or_non_veg

    from deduplicated
    where item is not null
      and veg_or_non_veg is not null

)

select *
from cleaned