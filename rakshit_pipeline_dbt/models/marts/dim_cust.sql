
with source_data as (

    select *
    from {{ ref('stg_user') }}

),

final as (

    select
        {{ generate_surrogate_key(['user_id']) }} as customer_key,

        user_id,
        user_name,
        age,
        gender,
        marital_status,
        occupation,
        monthly_income,
        family_size

    from source_data

)

select *
from final
