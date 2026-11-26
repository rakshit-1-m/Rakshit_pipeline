create stage if not exists rakshit_pipeline_db.raw.csv_stage
comment = 'internal stage for csv ingestion';


list @rakshit_pipeline_db.raw.csv_stage;

select * from rakshit_pipeline_db.monitoring.load_audit;