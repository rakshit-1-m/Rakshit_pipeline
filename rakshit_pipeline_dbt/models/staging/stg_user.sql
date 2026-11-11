with source_data as (

    select *
    from {{ source('raw', 'users') }}

),

deduplicate as (

    select distinct
        try_to_number(user_id)                as user_id,
        trim(name)                            as user_name,
        lower(trim(email))                    as email,
        try_to_number(age)                    as age,
        trim(gender)                          as gender,
        trim(marital_status)                  as marital_status,
        trim(occupation)                      as occupation,
        trim(monthly_income)                  as monthly_income,
        trim(educational_qualifications)      as educational_qualifications,
        try_to_number(family_size)            as family_size

    from source_data

)

select *
from deduplicate