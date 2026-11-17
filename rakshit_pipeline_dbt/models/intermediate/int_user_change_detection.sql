{{ config(materialized='view') }}
SELECT
    USER_ID,
    USER_NAME,
    EMAIL,
    AGE,
    GENDER,
    MARITAL_STATUS,
    OCCUPATION,
    MONTHLY_INCOME,
    EDUCATIONAL_QUALIFICATIONS,
    FAMILY_SIZE,

    {{ generate_record_hash([
        'USER_NAME',
        'EMAIL',
        'AGE',
        'GENDER',
        'MARITAL_STATUS',
        'OCCUPATION',
        'MONTHLY_INCOME',
        'EDUCATIONAL_QUALIFICATIONS',
        'FAMILY_SIZE'
    ]) }} AS RECORD_HASH

FROM {{ source('staging','current_users') }}
