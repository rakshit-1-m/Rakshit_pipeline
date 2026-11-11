with source_data as (

    select *
    from {{ source('raw', 'menu') }}

),

deduplicate as (

    select distinct
        menu_id,
        try_to_number(r_id) as restaurant_id,
        trim(f_id) as food_id,
        trim(cuisine) as cuisine,
        try_to_decimal(price,10,2) as price
    from source_data

)

select *
from deduplicate