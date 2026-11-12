create warehouse if not exists rakshit_pipeline_wh 
warehouse_size = 'small'
initially_suspended = TRUE
auto_resume = TRUE
auto_suspend = 60
comment = 'warehouse used by our rakshit_pipeline project';



create database if not exists rakshit_pipeline_db
comment = 'database used by our rakshit_pipeline project';

create schema if not exists rakshit_pipeline_db.integrations
comment = 'schema used to store github PAT and credentials';

create schema if not exists rakshit_pipeline_db.raw
comment ='schema used to store raw data';

create schema if not exists rakshit_pipeline_db.staging
comment ='schema used to store transformed data';

create schema if not exists rakshit_pipeline_db.marts
comment ='schema used to store all analytics and business data';

create schema if not exists rakshit_pipeline_db.monitoring
comment = 'schema used to store error record and used to store monitoring tables (which uses metadata for recovery)';

create schema if not exists rakshit_pipeline_db.snapshots
comment = 'schema used to store snapshots of older version of data for versioning';

create schema if not exists rakshit_pipeline_db.intermediate
comment = 'schema used to store intermediate data';

create schema if not exists rakshit_pipeline_db.marts
comment = 'schema used to store all analytics and business data';

create schema if not exists rakshit_pipeline_db.facts
comment = 'schema used to store fact tables/data';