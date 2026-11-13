
with source_data as (

    select distinct
        order_date::date as full_date
    from {{ ref('stg_real_order') }}
    where order_date is not null

),

final as (

    select
        to_number(to_char(full_date, 'YYYYMMDD')) as date_key,
        full_date,
        year(full_date) as year,
        quarter(full_date) as quarter,
        month(full_date) as month,
        monthname(full_date) as month_name,
        day(full_date) as day,
        dayofweekiso(full_date) as day_of_week,
        dayname(full_date) as day_name,
        weekofyear(full_date) as week_of_year

    from source_data

)

select *
from final
