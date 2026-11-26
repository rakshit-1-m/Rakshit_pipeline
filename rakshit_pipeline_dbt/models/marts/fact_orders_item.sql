
with order_items as (

    select *
    from {{ ref('stg_orders') }}

),

foods as (

    select
        food_key,
        food_id
    from {{ ref('dim_food') }}

),

restaurants as (

    select
        restaurant_key,
        restaurant_id
    from {{ ref('dim_restaurant') }}

),

final as (

    select

        -- Identifiers
        oi.order_item_id,
        oi.order_id,

        -- Dimension keys
        r.restaurant_key,
        f.food_key,

        -- Measures
        oi.price,
        oi.quantity,
        oi.line_amount

    from order_items oi

    left join foods f
        on oi.food_id = f.food_id

    left join restaurants r
        on oi.restaurant_id = r.restaurant_id

)

select *
from final
