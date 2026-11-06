
import os
import uuid
import time
import requests
import snowflake.connector
import jwt

from urllib.parse import quote
from cryptography.hazmat.primitives import serialization


# =====================================================
# 1. CONFIGURATION
# =====================================================

USER_NAME = "RAKSHIT"

PUBLIC_KEY_FINGERPRINT = (
    "SHA256:FXChjP/Feyv23ER/P2zvmMnG73NMklZeMgywxInG5sk="
)

PRIVATE_KEY_FILE = "/Users/rakshitmehta/rsa_key.p8"

ACCOUNT_IDENTIFIER = "XMVNSOC-YV98451"

DATABASE = "RAKSHIT_PIPELINE_DB"
SCHEMA = "RAW"
WAREHOUSE = "RAKSHIT_PIPELINE_WH"

STAGE = "RAKSHIT_PIPELINE_DB.RAW.CSV_STAGE"



# =====================================================
# 2. PIPE CONFIGURATION
# =====================================================

# Folder paths are relative to the named stage.
# These match the current COPY INTO definitions.

PIPE_CONFIG = {
    "RAKSHIT_PIPELINE_DB.RAW.USERS_PIPE": {
        "folder": "users/",
        "table": "USERS"
    },

    "RAKSHIT_PIPELINE_DB.RAW.FOOD_PIPE": {
        "folder": "food/",
        "table": "FOOD"
    },

    "RAKSHIT_PIPELINE_DB.RAW.MENU_PIPE": {
        "folder": "menu/",
        "table": "MENU"
    },

    "RAKSHIT_PIPELINE_DB.RAW.ORDERS_PIPE": {
        "folder": "orders/",
        "table": "ORDERS"
    },

    "RAKSHIT_PIPELINE_DB.RAW.RESTAURANTS_PIPE": {
        "folder": "restaurants/",
        "table": "RESTAURANT"
    },

    "RAKSHIT_PIPELINE_DB.RAW.REVIEWS_PIPE": {
        "folder": "reviews/",
        "table": "REVIEWS"
    }
}

PIPES = list(PIPE_CONFIG.keys())


# =====================================================
# 3. GENERATE JWT TOKEN
# =====================================================

def generate_jwt():

    with open(PRIVATE_KEY_FILE, "rb") as key_file:

        private_key = serialization.load_pem_private_key(
            key_file.read(),
            password=None
        )

    now = int(time.time())

    qualified_username = (
        f"{ACCOUNT_IDENTIFIER.upper()}."
        f"{USER_NAME.upper()}"
    )

    payload = {
        "iss": (
            f"{qualified_username}."
            f"{PUBLIC_KEY_FINGERPRINT}"
        ),
        "sub": qualified_username,
        "iat": now,
        "exp": now + 3600
    }

    return jwt.encode(
        payload,
        private_key,
        algorithm="RS256"
    )


# =====================================================
# 4. CONNECT TO SNOWFLAKE
# =====================================================

conn = snowflake.connector.connect(
    account="your account",
    user="RAKSHIT",
    password="<your password",
    warehouse="rakshit_pipeline_wh",
    database="rakshit_pipeline_db",
    schema="raw",
    enable_server_session_keep_alive_auto_detection=True
)

cur = conn.cursor()

RUN_ID = str(uuid.uuid4())

print("\n======================================")
print("SNOWPIPE PIPELINE STARTED")
print("RUN ID:", RUN_ID)
print("======================================\n")


# =====================================================
# 5. MONITORING FUNCTIONS
# =====================================================

def log_run(files_found, status, message):

    cur.execute(
        """
        INSERT INTO RAKSHIT_PIPELINE_DB.MONITORING.PIPE_RUN_LOG
        (
            RUN_ID,
            RUN_TS,
            FILES_FOUND,
            STATUS,
            MESSAGE
        )
        VALUES (
            %s,
            CURRENT_TIMESTAMP(),
            %s,
            %s,
            %s
        )
        """,
        (
            RUN_ID,
            files_found,
            status,
            message
        )
    )


def log_processed_file(
    file_name,
    pipe_name,
    status,
    message
):

    cur.execute(
        """
        INSERT INTO RAKSHIT_PIPELINE_DB.MONITORING.PIPE_FILE_LOG
        (
            FILE_NAME,
            PIPE_NAME,
            LOAD_TS,
            STATUS,
            MESSAGE
        )
        VALUES (
            %s,
            %s,
            CURRENT_TIMESTAMP(),
            %s,
            %s
        )
        """,
        (
            file_name,
            pipe_name,
            status,
            message
        )
    )


# =====================================================
# 6. CHECK DUPLICATE FILE SUBMISSIONS
# =====================================================

def already_processed(file_name, pipe_name):

    cur.execute(
        """
        SELECT STATUS
        FROM RAKSHIT_PIPELINE_DB.MONITORING.PIPE_FILE_LOG
        WHERE FILE_NAME = %s
          AND PIPE_NAME = %s
        QUALIFY ROW_NUMBER() OVER (
            PARTITION BY FILE_NAME, PIPE_NAME
            ORDER BY LOAD_TS DESC
        ) = 1
        """,
        (
            file_name,
            pipe_name
        )
    )

    result = cur.fetchone()

    if result is None:
        return False

    latest_status = result[0]

    # Do not submit the same file repeatedly
    # if its latest notification was accepted.

    if latest_status in ("SUBMITTED", "LOADED"):
        return True

    # FAILED files can be retried.
    return False


# =====================================================
# 7. NORMALIZE STAGE FILE PATHS
# =====================================================

def get_pipe_relative_path(stage_path, folder):

    """
    Convert a stage-relative file path into a path
    relative to the COPY INTO source directory.

    Examples:

    csv_stage/users/users.csv -> users.csv
    users/users.csv           -> users.csv

    This also preserves nested directories.
    """

    path = stage_path.strip("/")
    folder_name = folder.strip("/")

    parts = path.split("/")
    folder_parts = folder_name.split("/")

    # Find the exact folder sequence in the stage path.

    for i in range(len(parts) - len(folder_parts) + 1):

        if parts[i:i + len(folder_parts)] == folder_parts:

            relative_parts = parts[i + len(folder_parts):]

            if relative_parts:
                return "/".join(relative_parts)

    return None


# =====================================================
# 8. LIST FILES FROM SNOWFLAKE STAGE
# =====================================================

print("Checking Snowflake stage...")

cur.execute(f"LIST @{STAGE}")

stage_files = cur.fetchall()

print("\n========== STAGE FILE DEBUG ==========")

for row in stage_files:

    print("File path:", repr(row[0]))
    print("File size:", row[1])

print("======================================\n")


# =====================================================
# 9. DISCOVER NEW FILES
# =====================================================

new_files = []

for row in stage_files:

    file_path = row[0].lstrip("/")
    file_size = int(row[1])

    # Keep the full stage-relative path.
    new_files.append({
        "path": file_path,
        "size": file_size
    })


total_files_found = len(new_files)

print("Total files discovered:", total_files_found)


# =====================================================
# 10. HANDLE NO FILES
# =====================================================

if total_files_found == 0:

    log_run(
        0,
        "NO_FILES",
        "No files found in Snowflake stage."
    )

    conn.commit()

    print("No files found. Pipeline stopped.")

    cur.close()
    conn.close()

    raise SystemExit(0)


# =====================================================
# 11. GENERATE JWT ONCE
# =====================================================

jwt_token = generate_jwt()

headers = {
    "Authorization": f"Bearer {jwt_token}",
    "Content-Type": "application/json",
    "Accept": "application/json"
}

session = requests.Session()
session.headers.update(headers)


# =====================================================
# 12. SUBMIT FILES TO EACH SNOWPIPE
# =====================================================

successful_pipes = 0
failed_pipes = 0
skipped_files = 0
submitted_files = 0

for pipe, config in PIPE_CONFIG.items():

    print("\n======================================")
    print("PROCESSING PIPE:", pipe)
    print("======================================")

    folder = config["folder"]

    files_for_pipe = []

    for file in new_files:

        stage_path = file["path"]

        # Convert full stage path into COPY-relative path.

        relative_path = get_pipe_relative_path(
            stage_path,
            folder
        )

        if relative_path is None:
            continue

        # Duplicate check uses the full stage path
        # and the specific pipe name.

        if already_processed(stage_path, pipe):

            print("Already submitted:", stage_path)

            skipped_files += 1
            continue

        files_for_pipe.append({
            "path": relative_path,
            "size": file["size"],
            "log_path": stage_path
        })

    if not files_for_pipe:

        print("No new files for:", pipe)
        continue

    # API payload should contain only path and size.

    payload = {
        "files": [
            {
                "path": file["path"],
                "size": file["size"]
            }
            for file in files_for_pipe
        ]
    }

    request_id = str(uuid.uuid4())

    encoded_pipe = quote(pipe, safe=".")

    url = (
        f"https://{ACCOUNT_IDENTIFIER.lower()}"
        f".snowflakecomputing.com"
        f"/v1/data/pipes/{encoded_pipe}/insertFiles"
        f"?requestId={request_id}"
    )

    print("\nNotification payload:")

    print(payload)

    try:

        response = session.post(
            url,
            json=payload,
            timeout=30
        )

        response.raise_for_status()

        print("\nNotification accepted!")
        print("HTTP Status:", response.status_code)
        print("Response:", response.text)

        successful_pipes += 1
        submitted_files += len(files_for_pipe)

        # Record submission, NOT successful ingestion.

        for file in files_for_pipe:

            log_processed_file(
                file["log_path"],
                pipe,
                "SUBMITTED",
                response.text
            )

    except requests.RequestException as e:

        failed_pipes += 1

        if e.response is not None:

            error_message = (
                f"HTTP Status: {e.response.status_code}. "
                f"Response: {e.response.text}"
            )

        else:

            error_message = str(e)

        print("\nPIPE SUBMISSION FAILED:", pipe)
        print(error_message)

        for file in files_for_pipe:

            log_processed_file(
                file["log_path"],
                pipe,
                "FAILED",
                error_message
            )


# =====================================================
# 13. DETERMINE PIPELINE RUN STATUS
# =====================================================

if failed_pipes == 0 and successful_pipes > 0:

    run_status = "SUCCESS"

elif successful_pipes == 0 and failed_pipes > 0:

    run_status = "FAILED"

elif successful_pipes > 0 and failed_pipes > 0:

    run_status = "PARTIAL_SUCCESS"

else:

    run_status = "NO_NEW_FILES"


message = (
    f"Files discovered: {total_files_found}. "
    f"Files submitted: {submitted_files}. "
    f"Files skipped: {skipped_files}. "
    f"Successful pipe submissions: {successful_pipes}. "
    f"Failed pipe submissions: {failed_pipes}."
)

log_run(
    total_files_found,
    run_status,
    message
)


# =====================================================
# 14. CHECK SNOWPIPE STATUS
# =====================================================

print("\n========== SNOWPIPE STATUS ==========")

for pipe in PIPES:

    try:

        cur.execute(
            "SELECT SYSTEM$PIPE_STATUS(%s)",
            (pipe,)
        )

        result = cur.fetchone()

        print("\nPipe:", pipe)
        print("Status:", result[0])

    except Exception as e:

        print("\nUnable to retrieve status:", pipe)
        print("Error:", str(e))


print("\n======================================")


# =====================================================
# 15. COMMIT AND CLOSE
# =====================================================

try:

    conn.commit()

    print("\n======================================")
    print("PIPELINE EXECUTION FINISHED")
    print("======================================")

    print("Run ID:", RUN_ID)
    print("Run Status:", run_status)
    print("Files Discovered:", total_files_found)
    print("Files Submitted:", submitted_files)
    print("Files Skipped:", skipped_files)
    print("Successful Pipes:", successful_pipes)
    print("Failed Pipes:", failed_pipes)

finally:

    session.close()
    cur.close()
    conn.close()

    print("\nSnowflake connection closed.")
