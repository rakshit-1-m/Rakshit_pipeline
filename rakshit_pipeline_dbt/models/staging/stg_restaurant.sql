with source_data as (

    select *
    from {{ source('raw', 'restaurant') }}

),

deduplicate as (

    select
        try_to_number(id)                              as restaurant_id,
        trim(name)                                     as restaurant_name,
        trim(city)                                     as city,
        try_to_number(rating),
        trim(rating_count)                             as rating_count,
        try_to_number(
            regexp_replace(cost, '[^0-9]', '')
        )                                              as cost,
        trim(cuisine)                                  as cuisine,
        trim(lic_no)                                   as license_number,
        trim(link)                                     as restaurant_link,
        trim(address)                                  as address,
        trim(menu)                                     as menu_path
    from source_data
)

select *
from deduplicate