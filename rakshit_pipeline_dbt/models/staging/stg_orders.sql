with source_data as (

    select *
    from {{ source('raw', 'orders') }}

),

deduplicate as (

    select distinct

        try_to_number(order_item_id) as order_item_id,

        try_to_number(order_id) as order_id,

        try_to_number(r_id) as restaurant_id,

        trim(f_id) as food_id,

        try_to_decimal(price,10,2) as price,

        try_to_decimal(line_amount,10,2) as line_amount,

        try_to_number(quantity) as quantity

    from source_data

)

select *
from deduplicate