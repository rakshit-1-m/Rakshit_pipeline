
with orders as (

    select *
    from {{ ref('stg_real_order') }}

),

customers as (

    select
        customer_key,
        user_id
    from {{ ref('dim_cust') }}

),

restaurants as (

    select
        restaurant_key,
        restaurant_id
    from {{ ref('dim_restaurant') }}

),

dates as (

    select
        date_key,
        full_date
    from {{ ref('dim_date') }}

),

final as (

    select

        -- Order identifier
        o.order_id,

        -- Dimension keys
        c.customer_key,
        r.restaurant_key,
        d.date_key,

        -- Order details
        o.order_timestamp,
        o.order_status,
        o.payment_method,
        o.currency,

        -- Measures
        o.items_count as distinct_type_items,
        o.sales_qty as total_items_quantity,
        o.subtotal,
        o.discount,
        o.delivery_fee,
        o.gst,
        o.sales_amount,
        o.customer_rating,
        o.delivery_time_min

    from orders o

    left join customers c
        on o.user_id = c.user_id

    left join restaurants r
        on o.restaurant_id = r.restaurant_id

    left join dates d
        on o.order_date::date = d.full_date

)

select *
from final
