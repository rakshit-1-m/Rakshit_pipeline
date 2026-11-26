/*file is loaded in csv_stage 


now we run our python ingestion script that gives rest api to snowflake and then our snowpipe gets activate and scan for all files in stage and if its already processed the file is skipped and if new the file is processed */

SELECT
    FILE_NAME,
    PIPE_NAME,
    TABLE_NAME,
    ROW_PARSED,
    ROW_COUNT,
    ERROR_COUNT,
    STATUS,
    FIRST_ERROR_MESSAGE,
    LAST_LOAD_TIME
FROM TABLE(
    RAKSHIT_PIPELINE_DB.INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME => 'RAKSHIT_PIPELINE_DB.RAW.USERS',
        START_TIME => DATEADD(HOUR, -2, CURRENT_TIMESTAMP())
    )
)
ORDER BY LAST_LOAD_TIME DESC;
--also we see if the snowpipe and file run was successfull 

select * from rakshit_pipeline_db.monitoring.pipe_file_log;
select * from rakshit_pipeline_db.monitoring.pipe_run_log;


-- validate it using sql or i can check from 

SELECT *
FROM RAKSHIT_PIPELINE_DB.RAW.USERS
ORDER BY INGESTED_AT DESC
LIMIT 10;

-- record was found and now i have ran dbt to see if it gets in staging layer also 


select * from rakshit_pipeline_db.staging.stg_users
order by ingested_at desc 
limit 10;

-- found record here as wewll now we see if our streams and task are working properly 

select * from rakshit_pipeline_db.staging.current_users
order by last_ingested_at desc
limit 10;

-- stream also working porpely the current_user table has updated the record


-- now check for snapshots if they have saved our changes 

-- first run the snapshot dbt 


SELECT *
FROM RAKSHIT_PIPELINE_DB.SNAPSHOTS.user_snapshot
WHERE USER_ID = 1000;

SELECT *
FROM RAKSHIT_PIPELINE_DB.SNAPSHOTS.USER_SNAPSHOT
WHERE USER_ID = 999999;