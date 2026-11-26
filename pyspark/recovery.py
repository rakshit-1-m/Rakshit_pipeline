from snowflake.snowpark.context import get_active_session

# =====================================================
# INITIALIZE SESSION
# =====================================================

session = get_active_session()

# =====================================================
# ENVIRONMENT CHECK
# =====================================================

env_info = session.sql("""
SELECT
    CURRENT_DATABASE()  AS DATABASE_NAME,
    CURRENT_SCHEMA()    AS SCHEMA_NAME,
    CURRENT_WAREHOUSE() AS WAREHOUSE_NAME,
    CURRENT_ROLE()      AS ROLE_NAME
""").collect()

print("\n========== ENVIRONMENT ==========")

for row in env_info:
    print(f"Database  : {row['DATABASE_NAME']}")
    print(f"Schema    : {row['SCHEMA_NAME']}")
    print(f"Warehouse : {row['WAREHOUSE_NAME']}")
    print(f"Role      : {row['ROLE_NAME']}")

print("=================================\n")

# =====================================================
# STAGE CONFIGURATION
# =====================================================

STAGE_PATH = "@RAKSHIT_PIPELINE_DB.RAW.CSV_STAGE/food/"

# =====================================================
# LIST FILES IN STAGE
# =====================================================

print("Checking FOOD stage...\n")

files = session.sql(
    f"LIST {STAGE_PATH}"
).collect()

if not files:
    print("No files found in stage.")
else:

    print("Files available in FOOD stage:")

    for file in files:
        print(file)

print()

# =====================================================
# FETCH PENDING FOOD ERRORS
# =====================================================

pending_errors = session.sql("""

    SELECT
        ERROR_ID,
        LOAD_ID,
        FILE_NAME,
        ROW_NUMBER,
        COLUMN_NAME,
        RAW_RECORD,
        ERROR_STATUS

    FROM RAKSHIT_PIPELINE_DB.MONITORING.LOAD_ERROR

    WHERE ERROR_STATUS = 'PENDING'
      AND FILE_NAME ILIKE '%food%'

    ORDER BY ERROR_ID

""").collect()

print("========== PENDING FOOD ERRORS ==========\n")

for error in pending_errors:
    print(error)

print()

# =====================================================
# CORRECTION LOGIC
# =====================================================

corrected_records = []
unresolved_records = []

for error in pending_errors:

    raw_record = error["RAW_RECORD"]

    if not raw_record:

        unresolved_records.append(dict(error))
        continue

    # Remove trailing new line characters only
    clean_record = raw_record.rstrip("\r\n")

    # Expected bad pattern:
    # Mushroom Corn Biryani\,Veg

    if clean_record.endswith(r"\,Veg"):

        corrected_record = clean_record.replace(
            r"\,Veg",
            ",Veg",
            1
        )

        columns = corrected_record.split(",")

        if len(columns) == 4:

            corrected_records.append({

                "ERROR_ID": error["ERROR_ID"],
                "LOAD_ID": error["LOAD_ID"],
                "FILE_NAME": error["FILE_NAME"],
                "RAW_RECORD": clean_record,
                "CORRECTED_RECORD": corrected_record

            })

        else:

            unresolved_records.append(dict(error))

    else:

        unresolved_records.append(dict(error))

# =====================================================
# SHOW RESULTS
# =====================================================

print("========== CORRECTED RECORDS ==========\n")

if corrected_records:

    for record in corrected_records:

        print(f"ERROR_ID         : {record['ERROR_ID']}")
        print(f"LOAD_ID          : {record['LOAD_ID']}")
        print(f"FILE_NAME        : {record['FILE_NAME']}")
        print(f"RAW_RECORD       : {record['RAW_RECORD']}")
        print(f"CORRECTED_RECORD : {record['CORRECTED_RECORD']}")
        print("-" * 80)

else:

    print("No corrected records found.")

print()

# =====================================================
# UNRESOLVED RECORDS
# =====================================================

print("========== UNRESOLVED RECORDS ==========\n")

if unresolved_records:

    for record in unresolved_records:
        print(record)

else:

    print("No unresolved records.")

print()

# =====================================================
# BUILD RECOVERY FILE CONTENT
# =====================================================

recovery_csv = "\n".join(
    record["CORRECTED_RECORD"]
    for record in corrected_records
)

print("========== RECOVERY CSV ==========\n")

print(recovery_csv)

print("\n===================================")RAKSHIT_PIPELINE_DB.INTEGRATIONS