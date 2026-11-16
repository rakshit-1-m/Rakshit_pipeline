create table if not exists rakshit_pipeline_db.raw.users(
    C_0 VARCHAR,
    USER_ID VARCHAR,
    NAME VARCHAR,
    EMAIL VARCHAR,
    password  varchar,
    AGE VARCHAR,
    GENDER VARCHAR,
    MARITAL_STATUS VARCHAR,
    OCCUPATION VARCHAR,
    MONTHLY_INCOME VARCHAR,
    EDUCATIONAL_QUALIFICATIONS VARCHAR,
    FAMILY_SIZE VARCHAR
);



create table if not exists rakshit_pipeline_db.raw.food(
c0 varchar,
f_id varchar,
item varchar, 
veg_or_non_veg varchar
);



create table if not exists rakshit_pipeline_db.raw.menu(
c0 varchar,
menu_id varchar, 
r_id varchar,
f_id varchar,
cuisine varchar, 
price varchar
);



create table if not exists rakshit_pipeline_db.raw.orders(
order_item_id varchar,
order_id varchar, 
r_id varchar,
f_id varchar,
price varchar, 
quantity varchar, 
line_amount varchar
);



create table if not exists rakshit_pipeline_db.raw.restaurant(
c0 varchar ,
id varchar,
name varchar,
city varchar, 
rating varchar, 
rating_count varchar, 
cost varchar, 
cuisine varchar,
lic_no varchar, 
link varchar, 
address varchar, 
menu varchar
);

create table if not exists rakshit_pipeline_db.raw.reviews(
review_id varchar, 
order_id varchar, 
user_id varchar, 
restaurant_id varchar, 
rating varchar, 
comment varchar,
review_date varchar
);


CREATE TABLE IF NOT EXISTS RAKSHIT_PIPELINE_DB.RAW.REAL_ORDER (
    ORDER_ID VARCHAR,
    ORDER_TIMESTAMP VARCHAR,
    ORDER_DATE VARCHAR,
    USER_ID VARCHAR,
    R_ID VARCHAR,
    RESTAURANT_CITY VARCHAR,
    CUISINE VARCHAR,
    ITEMS_COUNT VARCHAR,
    SALES_QTY VARCHAR,
    SUBTOTAL VARCHAR,
    DISCOUNT VARCHAR,
    DELIVERY_FEE VARCHAR,
    GST VARCHAR,
    SALES_AMOUNT VARCHAR,
    CURRENCY VARCHAR,
    PAYMENT_METHOD VARCHAR,
    ORDER_STATUS VARCHAR,
    CUSTOMER_RATING VARCHAR,
    DELIVERY_TIME_MIN VARCHAR
);


ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.USERS
ADD COLUMN INGESTED_AT TIMESTAMP_LTZ;

ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.USERS
ADD COLUMN SOURCE_FILE VARCHAR;

ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.USERS
ADD COLUMN SOURCE_ROW_NUMBER NUMBER;


ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.FOOD
ADD COLUMN INGESTED_AT TIMESTAMP_LTZ;

ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.FOOD
ADD COLUMN SOURCE_FILE VARCHAR;

ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.FOOD
ADD COLUMN SOURCE_ROW_NUMBER NUMBER;

ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.RESTAURANT
ADD COLUMN INGESTED_AT TIMESTAMP_LTZ;

ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.RESTAURANT
ADD COLUMN SOURCE_FILE VARCHAR;

ALTER TABLE RAKSHIT_PIPELINE_DB.RAW.RESTAURANT
ADD COLUMN SOURCE_ROW_NUMBER NUMBER;

select count(*) from rakshit_pipeline_db.raw.users;