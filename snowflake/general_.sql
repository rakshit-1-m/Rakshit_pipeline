list @rakshit_pipeline_db.raw.csv_stage;

show pipes in rakshit_pipeline_db.raw;
DESC FILE FORMAT RAKSHIT_PIPELINE_DB.RAW.CSV_FORMAT;
list @rakshit_pipeline_db.raw.csv_stage;

DESC TABLE RAKSHIT_PIPELINE_DB.MONITORING.PIPE_FILE_LOG;

desc stage rakshit_pipeline_db.raw.csv_stage;
desc user "RAKSHIT";


alter user rakshit
set rsa_public_key = '<rsa_key>';


SELECT *
FROM RAKSHIT_PIPELINE_DB.MONITORING.PIPE_RUN_LOG
ORDER BY RUN_TS DESC;



SELECT *
FROM RAKSHIT_PIPELINE_DB.MONITORING.PIPE_FILE_LOG
ORDER BY LOAD_TS DESC;


SELECT CURRENT_ACCOUNT();
SELECT CURRENT_ACCOUNT_NAME();
SELECT CURRENT_ORGANIZATION_NAME();

SELECT *
FROM RAKSHIT_PIPELINE_DB.MONITORING.PIPE_FILE_LOG
ORDER BY LOAD_TS DESC;

SELECT *
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME => 'USERS',
        START_TIME => DATEADD('DAY', -2, CURRENT_TIMESTAMP())
    )
);

DESC PIPE RAKSHIT_PIPELINE_DB.RAW.USERS_PIPE;


SELECT *
FROM TABLE(
    VALIDATE_PIPE_LOAD(
        PIPE_NAME => 'RAKSHIT_PIPELINE_DB.RAW.USERS_PIPE',
        START_TIME => DATEADD('DAY', -2, CURRENT_TIMESTAMP())
    )
);

DESC STAGE RAKSHIT_PIPELINE_DB.RAW.CSV_STAGE;

SELECT SYSTEM$PIPE_STATUS(
    'RAKSHIT_PIPELINE_DB.RAW.USERS_PIPE'
);

GRANT READ, WRITE ON STAGE rakshit_pipeline_db.raw.csv_stage TO ROLE accountadmin;


SELECT SYSTEM$PIPE_STATUS('rakshit_pipeline_db.raw.users_pipe');


TRUNCATE TABLE RAKSHIT_PIPELINE_DB.MONITORING.PIPE_FILE_LOG;
TRUNCATE TABLE RAKSHIT_PIPELINE_DB.MONITORING.PIPE_RUN_LOG;


select get_ddl(
'pipe', 'rakshit_pipeline_db.raw.users_pipe'
);


SELECT
    PIPE_NAME,
    PIPE_CATALOG,
    PIPE_SCHEMA,
    DEFINITION
FROM RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.PIPES
WHERE PIPE_SCHEMA = 'RAW';

SELECT *
FROM TABLE(
    VALIDATE_PIPE_LOAD(
        PIPE_NAME => 'RAKSHIT_PIPELINE_DB.RAW.orders_pipe',
        START_TIME => DATEADD('DAY', -7, CURRENT_TIMESTAMP())
    )
);

SELECT *
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME => 'RAKSHIT_PIPELINE_DB.RAW.food',
        START_TIME => DATEADD('DAY', -7, CURRENT_TIMESTAMP())
    )
)
ORDER BY LAST_LOAD_TIME DESC;


DESC TABLE RAKSHIT_PIPELINE_DB.MONITORING.LOAD_audit;

DESC TABLE RAKSHIT_PIPELINE_DB.MONITORING.LOAD_ERROR;


SELECT
    FILE_NAME,
    PIPE_NAME,
    STATUS,
    LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME => 'RAKSHIT_PIPELINE_DB.RAW.USERS',
        START_TIME => DATEADD(MINUTE,-30,CURRENT_TIMESTAMP())
    )
)
ORDER BY LAST_LOAD_TIME DESC;


WITH ALL_LOADS AS (

SELECT FILE_NAME, PIPE_NAME, TABLE_NAME, STATUS, LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME=>'RAKSHIT_PIPELINE_DB.RAW.USERS',
        START_TIME=>DATEADD(HOUR,-1,CURRENT_TIMESTAMP())
    )
)

UNION ALL

SELECT FILE_NAME, PIPE_NAME, TABLE_NAME, STATUS, LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME=>'RAKSHIT_PIPELINE_DB.RAW.FOOD',
        START_TIME=>DATEADD(HOUR,-1,CURRENT_TIMESTAMP())
    )
)

UNION ALL

SELECT FILE_NAME, PIPE_NAME, TABLE_NAME, STATUS, LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME=>'RAKSHIT_PIPELINE_DB.RAW.MENU',
        START_TIME=>DATEADD(HOUR,-1,CURRENT_TIMESTAMP())
    )
)

UNION ALL

SELECT FILE_NAME, PIPE_NAME, TABLE_NAME, STATUS, LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME=>'RAKSHIT_PIPELINE_DB.RAW.ORDERS',
        START_TIME=>DATEADD(HOUR,-1,CURRENT_TIMESTAMP())
    )
)

UNION ALL

SELECT FILE_NAME, PIPE_NAME, TABLE_NAME, STATUS, LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME=>'RAKSHIT_PIPELINE_DB.RAW.RESTAURANT',
        START_TIME=>DATEADD(HOUR,-1,CURRENT_TIMESTAMP())
    )
)

UNION ALL

SELECT FILE_NAME, PIPE_NAME, TABLE_NAME, STATUS, LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME=>'RAKSHIT_PIPELINE_DB.RAW.REVIEWS',
        START_TIME=>DATEADD(HOUR,-1,CURRENT_TIMESTAMP())
    )
)

)

SELECT *
FROM ALL_LOADS
ORDER BY LAST_LOAD_TIME DESC;



show grants to role dbt_role;




DESC TABLE RAKSHIT_PIPELINE_DB.RAW.USERS;
DESC TABLE RAKSHIT_PIPELINE_DB.RAW.FOOD;
DESC TABLE RAKSHIT_PIPELINE_DB.RAW.MENU;
DESC TABLE RAKSHIT_PIPELINE_DB.RAW.ORDERS;
DESC TABLE RAKSHIT_PIPELINE_DB.RAW.RESTAURANT;
DESC TABLE RAKSHIT_PIPELINE_DB.RAW.REVIEWS;


SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT(DISTINCT F_ID) AS DISTINCT_F_IDS,
    COUNT_IF(F_ID IS NULL) AS NULL_F_IDS
FROM RAKSHIT_PIPELINE_DB.RAW.FOOD;


SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT(ITEM) AS NON_NULL_ITEMS,
    COUNT_IF(ITEM IS NULL OR TRIM(ITEM) = '') AS EMPTY_ITEMS
FROM RAKSHIT_PIPELINE_DB.RAW.FOOD;


SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT_IF(FOOD_ID IS NULL) AS NULL_FOOD_IDS,
    COUNT_IF(FOOD_NAME IS NULL) AS NULL_FOOD_NAMES,
    COUNT_IF(FOOD_CATEGORY IS NULL) AS NULL_CATEGORIES
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_FOOD;



SELECT
    PRICE,
    COUNT(*) AS RECORD_COUNT
FROM RAKSHIT_PIPELINE_DB.RAW.MENU
GROUP BY PRICE
ORDER BY RECORD_COUNT DESC
LIMIT 20;

SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT_IF(PRICE IS NULL) AS NULL_PRICES,
    COUNT_IF(TRIM(PRICE) = '') AS EMPTY_PRICES,
    COUNT_IF(
        PRICE IS NOT NULL
        AND TRIM(PRICE) != ''
        AND TRY_TO_DECIMAL(TRIM(PRICE), 10, 2) IS NULL
    ) AS INVALID_PRICES
FROM RAKSHIT_PIPELINE_DB.RAW.MENU;

SELECT
    PRICE,
    COUNT(*) AS RECORD_COUNT
FROM RAKSHIT_PIPELINE_DB.RAW.MENU
WHERE TRY_TO_DECIMAL(TRIM(PRICE), 10, 2) IS NULL
GROUP BY PRICE
ORDER BY RECORD_COUNT DESC
LIMIT 20;


select * from rakshit_pipeline_db.raw.menu;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    ORDINAL_POSITION
FROM RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'RAW'
  AND TABLE_NAME IN (
      'USERS',
      'FOOD',
      'MENU',
      'ORDERS',
      'RESTAURANTS',
      'REVIEWS',
      'REAL_ORDER'
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- lets understand each table in detail and see how to transform them 

select count(*) from rakshit_pipeline_db.raw.food;

select * from rakshit_pipeline_db.raw.food limit 10;

-- now we check if f_id is unqiue or not 

select count(*) , count(distinct f_id ) as unique_key from rakshit_pipeline_db.raw.food;

select f_id , count(*) as t from rakshit_pipeline_db.raw.food
group by f_id 
having t>1
limit 20;

select count(*),count (distinct f_id,veg_or_non_veg,item) as r 
from rakshit_pipeline_db.raw.food;
-- conclusion they are duplicates 
-- now we check for nulls

SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT_if (F_ID is null ) AS FID_NOT_NULL,
    COUNT_if (ITEM is null) AS ITEM_NOT_NULL,
    COUNT_if(VEG_OR_NON_VEG is null) AS TYPE_NOT_NULL
FROM rakshit_pipeline_db.raw.food;


select * from rakshit_pipeline_db.raw.food 
where item is null;
-- got 2 null records here 

-- now we check for cardinality of data in each column one by one 

select count(*) , item 
from rakshit_pipeline_db.raw.food
group by item ;

select distinct item
from rakshit_pipeline_db.raw.food;

-- all unique mostly 


-- menu table 

select price from rakshit_pipeline_db.raw.menu where price like '%₹%';
select * from rakshit_pipeline_db.raw.menu limit 10;

select count(*) , count(distinct menu_id)
from rakshit_pipeline_db.raw.menu;

select count(*),count (distinct menu_id,r_id,f_id,price,cuisine) as r 
from rakshit_pipeline_db.raw.menu;

SELECT
    MENU_ID,
    COUNT(*) AS CNT
FROM rakshit_pipeline_db.raw.MENU
GROUP BY MENU_ID
HAVING COUNT(*) > 2
ORDER BY CNT DESC
LIMIT 20;

-- twice duplicated rows  conclusion

select count(*) as toatl_rows,
count_if(menu_id is null) as menu_null,
count_if(r_id is null ) as r_null,
count_if(price is null) as price_null,
count_if(cuisine is null) as cuisine_null,
count_if(f_id is null) as f_null

from rakshit_pipeline_db.raw.menu;

-- no null values 

-- order_item tables 
 select count(*) ,count(distinct order_item_id)from rakshit_pipeline_db.raw.orders;

 select * from rakshit_pipeline_db.raw.orders order by order_id desc limit 20;

 -- 2 duplicates as pervious table order_item_id is unique

 SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT_IF(ORDER_ID IS NULL) AS NULL_ORDER_ID,
    COUNT_IF(R_ID IS NULL) AS NULL_R_ID,
    COUNT_IF(F_ID IS NULL) AS NULL_F_ID,
    COUNT_IF(PRICE IS NULL) AS NULL_PRICE,
    COUNT_IF(QUANTITY IS NULL) AS NULL_QUANTITY,
    COUNT_IF(LINE_AMOUNT IS NULL) AS NULL_LINE_AMOUNT
FROM RAKSHIT_PIPELINE_DB.RAW.orders;

-- no nulls 


-- now turn for real order table 

select count(*) ,count(distinct order_id) from rakshit_pipeline_db.raw.real_order;
select * from rakshit_pipeline_db.raw.real_order order by order_id desc limit 20;
-- all unique rows 

SELECT
    COUNT(*) AS TOTAL_ROWS,
    COUNT_IF(ORDER_ID IS NULL) AS ORDER_ID_NULLS,
    COUNT_IF(ORDER_TIMESTAMP IS NULL) AS ORDER_TIMESTAMP_NULLS,
    COUNT_IF(ORDER_DATE IS NULL) AS ORDER_DATE_NULLS,
    COUNT_IF(USER_ID IS NULL) AS USER_ID_NULLS,
    COUNT_IF(R_ID IS NULL) AS R_ID_NULLS,
    COUNT_IF(RESTAURANT_CITY IS NULL) AS RESTAURANT_CITY_NULLS,
    COUNT_IF(CUISINE IS NULL) AS CUISINE_NULLS,
    COUNT_IF(ITEMS_COUNT IS NULL) AS ITEMS_COUNT_NULLS,
    COUNT_IF(SALES_QTY IS NULL) AS SALES_QTY_NULLS,
    COUNT_IF(SUBTOTAL IS NULL) AS SUBTOTAL_NULLS,
    COUNT_IF(DISCOUNT IS NULL) AS DISCOUNT_NULLS,
    COUNT_IF(DELIVERY_FEE IS NULL) AS DELIVERY_FEE_NULLS,
    COUNT_IF(GST IS NULL) AS GST_NULLS,
    COUNT_IF(SALES_AMOUNT IS NULL) AS SALES_AMOUNT_NULLS,
    COUNT_IF(CURRENCY IS NULL) AS CURRENCY_NULLS,
    COUNT_IF(PAYMENT_METHOD IS NULL) AS PAYMENT_METHOD_NULLS,
    COUNT_IF(ORDER_STATUS IS NULL) AS ORDER_STATUS_NULLS,
    COUNT_IF(CUSTOMER_RATING IS NULL) AS CUSTOMER_RATING_NULLS,
    COUNT_IF(DELIVERY_TIME_MIN IS NULL) AS DELIVERY_TIME_MIN_NULLS
FROM rakshit_pipeline_db.raw.real_order;


-- now we check restaurant tables and there data 
 select * from rakshit_pipeline_db.raw.restaurant where name is null ;

-- duplicate uniwue id now we check if whole record is duplicate
select id , count(*)
from rakshit_pipeline_db.raw.restaurant
group by 1
having count(*)>1
order by id asc;


--yes whole record is duplicate now 


-- now we check for reviews table 
select * from rakshit_pipeline_db.raw.reviews limit 5;
select count(*),count(distinct review_id) from rakshit_pipeline_db.raw.reviews;
-- duplicate records and review id is unique 
select count_if(review_id is null),
count_if(order_id is null),
count_if (user_id is null),
count_if(restaurant_id is null),
count_if(rating is null),
count_if(comment is null),
count_if(review_date is null)
from rakshit_pipeline_db.raw.reviews;

-- no null value 

-- now checking for users table 

select * from rakshit_pipeline_db.raw.users limit 5;

select count(*) , count(distinct user_id) from rakshit_pipeline_db.raw.users;

select * from rakshit_pipeline_db.staging.stg_user limit 5 ;

select
 restaurant_id,
 count(*)
from rakshit_pipeline_db.staging.stg_restaurant
group by restaurant_id
having count(*) > 1
order by count(*) desc;


select email,count(*) from rakshit_pipeline_db.staging.stg_user
group by email
having count(*) > 1
order by count(*) desc
limit 10;

select user_id from rakshit_pipeline_db.raw.users
where email= 'zsmith@example.net';


desc pipe rakshit_pipeline_db.raw.orders_pipe;


select max(user_id) from rakshit_pipeline_db.raw.users;


select order_id,count(*) from rakshit_pipeline_db.staging.stg_real_order
group by order_id
order by count(*) desc;


SELECT *
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_USER
LIMIT 10;

SELECT
    TABLE_NAME,
    LISTAGG(COLUMN_NAME, ', ')
        WITHIN GROUP (ORDER BY ORDINAL_POSITION) AS COLUMNS
FROM RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'STAGING'
  AND TABLE_NAME LIKE 'STG_%'
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;

SELECT
    'STG_MENU' AS SOURCE_TABLE,
    COUNT(*) AS TOTAL_ROWS,
    COUNT(DISTINCT MENU_ID) AS DISTINCT_KEYS,
    COUNT(DISTINCT RESTAURANT_ID) AS RESTAURANTS,
    COUNT(DISTINCT FOOD_ID) AS FOODS
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU

UNION ALL

SELECT
    'STG_ORDERS',
    COUNT(*),
    COUNT(DISTINCT ORDER_ITEM_ID),
    COUNT(DISTINCT ORDER_ID),
    COUNT(DISTINCT FOOD_ID)
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_ORDERS

UNION ALL

SELECT
    'STG_REAL_ORDER',
    COUNT(*),
    COUNT(DISTINCT ORDER_ID),
    COUNT(DISTINCT USER_ID),
    COUNT(DISTINCT RESTAURANT_ID)
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_REAL_ORDER

UNION ALL

SELECT
    'STG_REVIEW',
    COUNT(*),
    COUNT(DISTINCT REVIEW_ID),
    COUNT(DISTINCT USER_ID),
    COUNT(DISTINCT RESTAURANT_ID)
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_REVIEW;


SELECT
    CUISINE,
    COUNT(*) AS OCCURRENCES
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU
GROUP BY CUISINE
ORDER BY OCCURRENCES DESC limit 50;

WITH MENU_DUPLICATES AS (
    SELECT
        MENU_ID,
        COUNT(*) AS ROW_COUNT,
        COUNT(DISTINCT RESTAURANT_ID) AS RESTAURANT_COUNT,
        COUNT(DISTINCT FOOD_ID) AS FOOD_COUNT,
        COUNT(DISTINCT CUISINE) AS CUISINE_COUNT,
        COUNT(DISTINCT PRICE) AS PRICE_COUNT
    FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU
    GROUP BY MENU_ID
    HAVING COUNT(*) > 1
)

SELECT
    COUNT(*) AS DUPLICATE_MENU_IDS,
    SUM(ROW_COUNT - 1) AS EXTRA_ROWS,
    COUNT_IF(RESTAURANT_COUNT > 1) AS MULTIPLE_RESTAURANTS,
    COUNT_IF(FOOD_COUNT > 1) AS MULTIPLE_FOODS,
    COUNT_IF(CUISINE_COUNT > 1) AS MULTIPLE_CUISINES,
    COUNT_IF(PRICE_COUNT > 1) AS MULTIPLE_PRICES
FROM MENU_DUPLICATES;

SELECT *
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU
WHERE MENU_ID IN (
    SELECT MENU_ID
    FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU
    GROUP BY MENU_ID
    HAVING COUNT(*) > 1
)
ORDER BY MENU_ID, FOOD_ID
LIMIT 15;

WITH MENU_FOOD AS (
    SELECT
        MENU_ID,
        FOOD_ID,
        COUNT(*) AS ROW_COUNT
    FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU
    GROUP BY MENU_ID, FOOD_ID
)
SELECT
    COUNT(*) AS TOTAL_MENU_FOOD_COMBINATIONS,
    COUNT_IF(ROW_COUNT > 1) AS DUPLICATE_COMBINATIONS,
    SUM(ROW_COUNT - 1) AS EXTRA_ROWS
FROM MENU_FOOD;

SELECT
    MENU_ID,
    COUNT(DISTINCT FOOD_ID) AS FOOD_COUNT,
    COUNT(DISTINCT PRICE) AS PRICE_COUNT
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU
GROUP BY MENU_ID
HAVING COUNT(DISTINCT FOOD_ID) > 1
ORDER BY FOOD_COUNT DESC
LIMIT 10;

SELECT
    COUNT_IF(R.RESTAURANT_ID IS NULL) AS INVALID_RESTAURANTS,
    COUNT_IF(F.FOOD_ID IS NULL) AS INVALID_FOODS,
    COUNT(*) AS TOTAL_MENU_ROWS
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_MENU M
LEFT JOIN RAKSHIT_PIPELINE_DB.STAGING.STG_RESTAURANT R
    ON M.RESTAURANT_ID = R.RESTAURANT_ID
LEFT JOIN RAKSHIT_PIPELINE_DB.STAGING.STG_FOOD F
    ON M.FOOD_ID = F.FOOD_ID;


SELECT 'ORDERS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT
FROM RAKSHIT_PIPELINE_DB.RAW.ORDERS

UNION ALL

SELECT 'REAL_ORDER', COUNT(*)
FROM RAKSHIT_PIPELINE_DB.RAW.REAL_ORDER;

SELECT *
FROM RAKSHIT_PIPELINE_DB.STAGING.STG_ORDERS
WHERE ORDER_ID IN (
    SELECT ORDER_ID
    FROM RAKSHIT_PIPELINE_DB.STAGING.STG_ORDERS
    GROUP BY ORDER_ID
    HAVING COUNT(*) > 1
)
ORDER BY ORDER_ID
LIMIT 10;


select food_id , count(*)
from rakshit_pipeline_db.staging.stg_food
group by food_id
having count(*)>1;


select * from rakshit_pipeline_db.marts.fact_orders_item
where order_id = 2385132;