with source_data as (

    select *
    from {{ source('raw', 'reviews') }}

),

deduplicate as (

    select distinct
        try_to_number(review_id)        as review_id,
        try_to_number(order_id)         as order_id,
        try_to_number(user_id)          as user_id,
        try_to_number(restaurant_id)    as restaurant_id,
        try_to_number(rating)           as rating,
        trim(comment)                   as comment,
        try_to_date(review_date)        as review_date

    from source_data

)

select *
from deduplicate