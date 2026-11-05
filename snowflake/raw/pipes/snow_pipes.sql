
CREATE PIPE IF NOT EXISTS
    RAKSHIT_PIPELINE_DB.RAW.USERS_PIPE
    AUTO_INGEST = FALSE
AS
COPY INTO RAKSHIT_PIPELINE_DB.RAW.USERS
FROM @RAKSHIT_PIPELINE_DB.RAW.CSV_STAGE
PATTERN = '.*users[.]csv' 
FILE_FORMAT = (
    FORMAT_NAME = 'RAKSHIT_PIPELINE_DB.RAW.CSV_FORMAT'
)
on_error = 'continue';

CREATE PIPE IF NOT EXISTS
    RAKSHIT_PIPELINE_DB.RAW.FOOD_PIPE
    AUTO_INGEST = FALSE
AS
COPY INTO RAKSHIT_PIPELINE_DB.RAW.FOOD
FROM @RAKSHIT_PIPELINE_DB.RAW.CSV_STAGE
pattern ='.*food[.]csv'
FILE_FORMAT = (
    FORMAT_NAME = 'RAKSHIT_PIPELINE_DB.RAW.CSV_FORMAT'
)
ON_ERROR = 'CONTINUE';


create pipe if not exists rakshit_pipeline_db.raw.orders_pipe
auto_ingest = false
as
copy into rakshit_pipeline_db.raw.orders
from @rakshit_pipeline_db.raw.csv_stage
pattern = '.*order_items[.]csv'
file_format = (format_name ='rakshit_pipeline_db.raw.csv_format')
on_error = 'continue';


create pipe if not exists rakshit_pipeline_db.raw.menu_pipe
auto_ingest =false
as 
copy into rakshit_pipeline_db.raw.menu
from @rakshit_pipeline_db.raw.csv_stage
pattern = '.*menu[.]csv'
file_format = (format_name = 'rakshit_pipeline_db.raw.csv_format')
on_error = 'continue';


create pipe if not exists rakshit_pipeline_db.raw.restaurants_pipe
auto_ingest = false
as
copy into rakshit_pipeline_db.raw.restaurant
from @rakshit_pipeline_db.raw.csv_stage
pattern = '.*restaurant[.]csv'
file_format = (format_name = 'rakshit_pipeline_db.raw.csv_format')
on_error = 'continue';


create pipe if not exists rakshit_pipeline_db.raw.reviews_pipe
auto_ingest =false
as
copy into rakshit_pipeline_db.raw.reviews
from @rakshit_pipeline_db.raw.csv_stage
pattern = '.*reviews[.]csv'
file_format = (format_name = 'rakshit_pipeline_db.raw.csv_format')
on_error = 'continue';

