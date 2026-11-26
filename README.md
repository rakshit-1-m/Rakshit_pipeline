# 🍽️ Zomato End-to-End Data Engineering Pipeline

> A production-style Data Engineering project built using **Snowflake, Snowpipe, Python, dbt, SQL, and Git** that ingests, validates, transforms, monitors, and models restaurant ordering data into analytics-ready datasets.

---

## 📌 Project Overview

Modern data platforms require much more than loading files into a database. Organizations need reliable pipelines capable of:

- Ingesting raw data automatically
- Tracking data quality
- Monitoring load failures
- Detecting source changes
- Preserving historical information
- Supporting analytical workloads
- Maintaining lineage and traceability

This project demonstrates a complete end-to-end Data Engineering workflow using Zomato-related datasets.

The solution starts with raw CSV files and progressively transforms them into curated analytical models through multiple processing layers inside Snowflake and dbt.

The project emphasizes engineering best practices such as:

✅ Automated Data Ingestion

✅ Data Quality Validation

✅ Monitoring & Auditing

✅ Change Data Detection

✅ Historical Data Tracking (SCD Type 2)

✅ Reusable dbt Transformations

✅ Dimensional Modelling

✅ Version Control & Documentation

---

# 📑 Table of Contents

1. [Business Problem](#1-business-problem)
2. [Project Objectives](#2-project-objectives)
3. [Technology Stack](#3-technology-stack)
4. [End-to-End Architecture](#4-end-to-end-architecture)
5. [Source Datasets](#5-source-datasets)
6. [Snowflake Architecture](#6-snowflake-architecture)
7. [Automated Data Ingestion](#7-automated-data-ingestion)
8. [Monitoring & Auditing Framework](#8-monitoring--auditing-framework)
9. [dbt Transformation Architecture](#9-dbt-transformation-architecture)
10. [Hash-Based Change Detection](#10-hash-based-change-detection)
11. [Slowly Changing Dimensions (SCD Type 2)](#11-slowly-changing-dimensions-scd-type-2)
12. [Dimensional Data Model](#12-dimensional-data-model)
13. [Data Quality Framework](#13-data-quality-framework)
14. [Project Structure](#14-project-structure)
15. [Execution Workflow](#15-execution-workflow)
16. [Implementation Status](#16-implementation-status)
17. [Future Enhancements](#17-future-enhancements)
18. [Engineering Concepts Demonstrated](#18-engineering-concepts-demonstrated)
19. [Key Learnings](#19-key-learnings)

---

# 1. Business Problem

Online food delivery platforms generate data from multiple operational systems:

- Customers
- Restaurants
- Menus
- Orders
- Reviews
- Payments
- Delivery systems

These datasets typically arrive as independent files and require significant processing before becoming useful for analytics.

Challenges include:

- Duplicate records
- Missing values
- Data quality issues
- Historical tracking requirements
- Inconsistent naming conventions
- Referential integrity failures
- Manual ingestion processes

This project simulates how a real Data Engineering team would design a solution to process such datasets reliably.

---

# 2. Project Objectives

The primary objective is to design and implement a complete cloud-based data platform capable of:

### Data Ingestion

- Automatically detecting incoming files
- Loading data into Snowflake
- Tracking ingestion status

### Data Transformation

- Standardizing source data
- Cleaning malformed records
- Implementing reusable business logic

### Data Quality

- Null validation
- Duplicate checks
- Referential integrity verification
- Record count validation

### Historical Tracking

- Detecting record changes
- Maintaining historical versions
- Supporting point-in-time analysis

### Analytics Enablement

- Fact Tables
- Dimension Tables
- Bridge Tables
- Reporting Models

---

# 3. Technology Stack

| Technology | Purpose |
|------------|----------|
| Snowflake | Cloud Data Warehouse |
| Snowpipe | Continuous ingestion |
| Python | Automation & API integration |
| SQL | Data processing |
| dbt | Transformations & Testing |
| Git | Version Control |
| GitHub | Repository Management |
| REST APIs | File Notifications |
| Internal Stage | Landing Zone |
| dbt Snapshots | Historical Tracking |

---

# 4. End-to-End Architecture

```text
                      SOURCE DATA
                           │
                           ▼
                    CSV DATA FILES
                           │
                           ▼
               SNOWFLAKE INTERNAL STAGE
                           │
                           ▼
              PYTHON FILE DISCOVERY SCRIPT
                           │
                           ▼
                 SNOWPIPE REST API
                   insertFiles()
                           │
                           ▼
                       SNOWPIPE
                           │
                           ▼
                     RAW TABLES
                           │
                           ▼
                   INGESTION AUDIT
                           │
                           ▼
                     DBT SOURCES
                           │
                           ▼
                    STAGING LAYER
                           │
                           ▼
                 INTERMEDIATE LAYER
                           │
                           ▼
                     DBT SNAPSHOTS
                           │
                           ▼
                      MARTS LAYER
               ┌────────┬────────┬────────┐
               ▼        ▼        ▼
            DIMENSIONS FACTS BRIDGES
               │
               ▼
        ANALYTICS & REPORTING
```

---

# 5. Source Datasets

The pipeline processes multiple business entities.

| Dataset | Description |
|----------|-------------|
| Users | Customer information |
| Food | Food catalog |
| Menu | Restaurant-food mapping |
| Orders | Order item records |
| Restaurants | Restaurant master data |
| Reviews | Customer feedback |
| Real Orders | Transaction-level order data |

These datasets collectively represent the end-to-end food-ordering ecosystem.

---

# 6. Snowflake Architecture

## Database

```sql
RAKSHIT_PIPELINE_DB
```

## Warehouse

```sql
RAKSHIT_PIPELINE_WH
```

## Role

```sql
RAKSHIT_PIPELINE_DBT_ROLE
```

---

## Schema Design

### RAW

Stores source data exactly as received.

Purpose:

- Auditability
- Traceability
- Source preservation

---

### STAGING

Provides standardized source datasets.

Responsibilities:

- Datatype conversions
- Standardized naming
- Null handling
- Initial validations

---

### INTERMEDIATE

Contains reusable business transformations.

Examples:

- Hash generation
- Change detection
- Business aggregations
- Reusable joins

---

### SNAPSHOTS

Stores Slowly Changing Dimension history.

Purpose:

- Historical analysis
- Point-in-time reporting
- SCD Type 2 tracking

---

### MARTS

Business-facing analytical models.

Includes:

- Dimensions
- Facts
- Bridge Tables
- Reporting Models

---

### MONITORING

Tracks ingestion execution and auditing.

Contains:

- PIPE_RUN_LOG
- PIPE_FILE_LOG
- LOAD_AUDIT
- LOAD_ERROR

---

# 7. Automated Data Ingestion

## Step 1 – File Upload

CSV files are uploaded to:

```sql
RAKSHIT_PIPELINE_DB.RAW.CSV_STAGE
```

This stage acts as the landing zone.

---

## Step 2 – Python File Discovery

A Python application:

- Scans stage contents
- Detects new incoming files
- Ignores processed files
- Creates Run IDs
- Sends notifications to Snowpipe
- Records execution details

This decouples discovery from ingestion.

---

## Step 3 – Snowpipe Notification

Snowpipe receives notifications using:

```http
insertFiles
```

Snowpipe then triggers the appropriate COPY INTO operation.

---

## Configured Snowpipes

| Pipe Name | Target Table |
|------------|-------------|
| USERS_PIPE | RAW.USERS |
| FOOD_PIPE | RAW.FOOD |
| MENU_PIPE | RAW.MENU |
| ORDERS_PIPE | RAW.ORDERS |
| RESTAURANTS_PIPE | RAW.RESTAURANTS |
| REVIEWS_PIPE | RAW.REVIEWS |
| REAL_ORDER_PIPE | RAW.REAL_ORDER |

---

## Benefits

- Fully automated loading
- Minimal operational effort
- Reduced latency
- Independent ingestion pipelines
- Scalable architecture

---

# 8. Monitoring & Auditing Framework

A successful pipeline requires visibility.

Monitoring is implemented separately from data loading.

---

## PIPE_RUN_LOG

Tracks:

- Run ID
- Timestamp
- Pipe Name
- Status
- Success / Failure

---

## PIPE_FILE_LOG

Tracks:

- Filename
- Pipe
- Processed Status
- Processing Time

Prevents duplicate notifications.

---

## LOAD_AUDIT

Tracks actual Snowflake loading.

Captures:

- Load ID
- File Name
- Target Table
- Start Time
- End Time
- Row Count
- Error Count

---

## LOAD_ERROR

Tracks rejected records.

Captures:

- File Name
- Row Number
- Error Message
- Column Name
- Record Data

---

## Why Auditing Matters

A file notification can succeed while rows fail to load.

Monitoring therefore exists at two levels:

1. Notification Success
2. Data Load Success

This design mirrors real-world enterprise pipelines.

---

# 9. dbt Transformation Architecture

The project follows the Medallion-style transformation pattern.

```text
RAW
  │
  ▼
STAGING
  │
  ▼
INTERMEDIATE
  │
  ▼
SNAPSHOTS
  │
  ▼
MARTS
```

---

## Staging Layer

Examples:

```text
stg_user
stg_food
stg_menu
stg_orders
stg_restaurant
stg_review
stg_real_order
```

Responsibilities:

- Standardization
- Deduplication
- Null handling
- Data type enforcement

---

## Example Standardization

Raw values:

```text
Paneer butter masala
Paneer Butter Masala
PANEER BUTTER MASALA
```

Standardized value:

```sql
UPPER(TRIM(ITEM))
```

Result:

```text
PANEER BUTTER MASALA
```

---

## Intermediate Layer

Contains reusable business logic.

Examples:

```text
INT_USER_CHANGE_DETECTION
INT_RESTAURANT_CHANGE_DETECTION
```

Responsibilities:

- Change Detection
- Hash Generation
- Business Rules
- Reusable Transformations

---

## Marts Layer

Business-facing datasets.

Components:

- Dimensions
- Facts
- Bridges
- Reporting Models

---

# 10. Hash-Based Change Detection

A major requirement is identifying whether a record has changed.

Instead of comparing every column individually, the project generates a SHA-256 hash.

Conceptually:

```sql
SHA2(
    CONCAT(
        BUSINESS_COLUMNS
    ),
256)
```

---

## Benefits

- Faster comparisons
- Simpler logic
- Reusable implementation
- Supports SCD processes

---

## Example

User:

```text
USER_ID = 101
CITY = Delhi
STATUS = Active
```

Hash:

```text
A1B2C3...
```

If CITY changes to Mumbai:

```text
D4E5F6...
```

The pipeline immediately detects the change.

---

# 11. Slowly Changing Dimensions (SCD Type 2)

The project uses dbt snapshots.

Configuration:

```yaml
strategy: check

unique_key: USER_ID

check_cols:
  - RECORD_HASH
```

---

## Snapshot Metadata

| Column | Purpose |
|----------|----------|
| DBT_VALID_FROM | Version start |
| DBT_VALID_TO | Version end |
| DBT_UPDATED_AT | Update timestamp |
| DBT_SCD_ID | Unique version |

---

## Example

Version 1

| USER_ID | CITY |
|----------|------|
| 101 | Delhi |

Version 2

| USER_ID | CITY |
|----------|------|
| 101 | Mumbai |

Both records exist historically.

Nothing is overwritten.

---

# 12. Dimensional Data Model

## Planned Dimensions

| Dimension | Strategy |
|------------|-----------|
| DIM_USER | SCD Type 2 |
| DIM_RESTAURANT | SCD Type 2 |
| DIM_FOOD | Type 1 |
| DIM_CUISINE | Type 1 |
| DIM_DATE | Static |
| DIM_TIME | Static |

---

## Planned Facts

### FCT_ORDERS

Grain:

```text
1 Row Per ORDER_ID
```

Measures:

- SALES_AMOUNT
- GST
- DELIVERY_FEE
- DISCOUNT
- DELIVERY_TIME

---

### FCT_ORDER_ITEMS

Grain:

```text
1 Row Per ORDER ITEM
```

Measures:

```sql
UNIT_PRICE * QUANTITY
```

---

### FCT_REVIEWS

Stores:

- Ratings
- Comments
- Review Analysis

---

## Planned Bridges

### BRIDGE_RESTAURANT_MENU

Many-to-many relationship between:

- Restaurants
- Menus
- Foods

---

### BRIDGE_MENU_CUISINE

Supports cuisine normalization.

---

# 13. Data Quality Framework

Data quality is enforced throughout the pipeline.

---

## Validation Categories

### Null Checks

```sql
not_null
```

---

### Uniqueness Checks

```sql
unique
```

---

### Referential Integrity

```sql
relationships
```

---

### Duplicate Detection

Business-key based validations.

---

### Historical Consistency

Ensures SCD implementations remain valid.

---

### Classification Validation

Detects anomalies such as:

```text
Paneer Butter Masala
Veg

Paneer Butter Masala
Non-Veg
```

These inconsistencies are flagged rather than silently modified.

---

# 14. Project Structure

```text
Rakshit_pipeline
│
├── ingestion
│   ├── snowpipe_ingestion.py
│
├── dbt
│   └── rakshit_pipeline_dbt
│       ├── macros
│       ├── staging
│       ├── intermediate
│       ├── marts
│       ├── snapshots
│       └── tests
│
├── sql
│   ├── database_setup.sql
│   ├── stage_setup.sql
│   ├── pipe_setup.sql
│   ├── monitoring_setup.sql
│
├── docs
│
└── README.md
```

---

# 15. Execution Workflow

## Configure Infrastructure

Create:

- Warehouse
- Database
- Schemas
- Stage
- File Format
- Raw Tables
- Pipes

---

## Upload Files

Upload source CSVs into the internal stage.

---

## Run Python Ingestion

```bash
python snowpipe_ingestion.py
```

---

## Validate Raw Loads

Review:

```sql
COPY_HISTORY()
```

and monitoring tables.

---

## Run dbt

```bash
dbt debug
dbt run
dbt test
dbt snapshot
```

---

# 16. Implementation Status

| Component | Status |
|------------|---------|
| Snowflake Setup | ✅ Complete |
| Internal Stage | ✅ Complete |
| Snowpipe Setup | ✅ Complete |
| Python Ingestion | ✅ Complete |
| Monitoring Framework | ✅ Complete |
| dbt Sources | ✅ Complete |
| Staging Models | ✅ Complete |
| Record Hashing | ✅ Complete |
| User Change Detection | ✅ Complete |
| User Snapshot | ✅ Complete |
| Dimensional Model | 🚧 In Progress |
| Fact Models | 🚧 Planned |
| Reporting Layer | 🚧 Planned |

---

# 17. Future Enhancements

- Complete all dimensional models
- Build reporting marts
- Implement Snowflake Tasks
- Add Snowflake Streams
- CDC Processing
- Incremental dbt Models
- Watermark Processing
- Streamlit Dashboards
- Cost Monitoring
- Data Observability

---

# 18. Engineering Concepts Demonstrated

This project demonstrates:

- Data Warehousing
- Snowflake Architecture
- Snowpipe Automation
- REST API Integration
- Python Automation
- ETL / ELT Design
- dbt Development
- Data Quality Management
- Data Governance
- Snapshot Management
- Slowly Changing Dimensions
- Hash-Based Change Detection
- Fact-Dimension Modelling
- Monitoring & Observability
- Git-Based Development

---

# 19. Key Learnings

Through this project, the following industry-relevant Data Engineering concepts were implemented and validated:

✅ Snowflake Stages & Snowpipes

✅ Automated File Ingestion

✅ Python API Integration

✅ dbt Data Transformations

✅ Data Quality Testing

✅ Historical Data Tracking

✅ Slowly Changing Dimensions (SCD Type 2)

✅ Change Detection Using Hashes

✅ Monitoring & Audit Logging

✅ Fact & Dimension Data Modelling

✅ Enterprise Data Pipeline Design

---

## 🎯 Project Objective

The ultimate goal of this project is to demonstrate how raw operational datasets can be transformed into reliable, governed, analytics-ready data assets.

The project focuses not only on loading data, but on designing a scalable platform capable of:

- Detecting Changes
- Preserving History
- Ensuring Quality
- Maintaining Traceability
- Supporting Analytics

Built as a hands-on Data Engineering implementation project using **Snowflake, Snowpipe, Python, SQL, dbt, and Git**.