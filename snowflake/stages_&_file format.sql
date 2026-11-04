create stage if not exists rakshit_pipeline_db.raw.csv_stage
comment = 'internal stage for csv ingestion';

create file format if not exists rakshit_pipeline_db.raw.csv_format
    type = csv
    field_delimiter =','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    EMPTY_FIELD_AS_NULL = TRUE
    NULL_IF = ('NULL', 'null', '');