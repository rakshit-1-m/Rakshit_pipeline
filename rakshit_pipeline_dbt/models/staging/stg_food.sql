WITH source AS (

    SELECT *
    FROM {{ source('raw', 'food') }}

),

renamed AS (

    SELECT
        TRIM(F_ID) AS FOOD_ID,
        NULLIF(TRIM(ITEM), '') AS FOOD_NAME,
        UPPER(TRIM(VEG_OR_NON_VEG)) AS FOOD_CATEGORY

    FROM source

)

SELECT *
FROM renamed


