with source_data as (

    select *
    from {{ source('raw', 'real_order') }}

),

data_type_change as (

    select
        try_to_number(order_id)                    as order_id,
        try_to_timestamp(order_timestamp)          as order_timestamp,
        try_to_date(order_date)                    as order_date,
        try_to_number(user_id)                     as user_id,
        try_to_number(r_id)                        as restaurant_id,
        restaurant_city                            as restaurant_city,
        cuisine                                    as cuisine,
        try_to_number(items_count)                 as items_count,
        try_to_number(sales_qty)                   as sales_qty,
        try_to_decimal(subtotal, 18, 2)           as subtotal,
        try_to_decimal(discount, 18, 2)           as discount,
        try_to_decimal(delivery_fee, 18, 2)       as delivery_fee,
        try_to_decimal(gst, 18, 2)                as gst,
        try_to_decimal(sales_amount, 18, 2)       as sales_amount,
        currency                                   as currency,
        payment_method                             as payment_method,
        order_status                               as order_status,
        try_to_decimal(customer_rating, 3, 1)     as customer_rating,
        try_to_decimal(delivery_time_min, 6, 2)   as delivery_time_min

    from source_data

)

select *
from data_type_change