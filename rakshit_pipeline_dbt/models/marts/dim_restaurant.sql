with source_data as
(
        select * from {{ref('stg_restaurant')}}
),

final as (

        select 
        {{ generate_surrogate_key(['restaurant_id']) }} as restaurant_key,
        restaurant_id,
        restaurant_name,
        city,
        rating,
        rating_count,
        cost as cost_per_two,
        cuisine

        from source_data
)

select * from final 

