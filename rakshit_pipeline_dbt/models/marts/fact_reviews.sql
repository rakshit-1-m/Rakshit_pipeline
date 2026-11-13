
with reviews as (

    select *
    from {{ ref('stg_review') }}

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

        -- Review identifiers
        rv.review_id,
        rv.order_id,

        -- Dimension keys
        c.customer_key,
        r.restaurant_key,
        d.date_key,

        -- Review details
        rv.rating,
        rv.comment

    from reviews rv

    left join customers c
        on rv.user_id = c.user_id

    left join restaurants r
        on rv.restaurant_id = r.restaurant_id

    left join dates d
        on rv.review_date::date = d.full_date

)

select *
from final
