with source_data as
(

        select * from {{ref('stg_food')}}
),

final as (

            select 
            {{generate_surrogate_key(['food_id'])}} as food_key,
            food_id,
            item,
            veg_or_non_veg

            from source_data
)

select * from final