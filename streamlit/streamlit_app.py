
import streamlit as st
import pandas as pd
from snowflake.snowpark.context import get_active_session


# ============================================================
# 1. PAGE CONFIGURATION
# ============================================================

st.set_page_config(
    page_title="Zomato | Executive Intelligence",
    page_icon="🍽️",
    layout="wide",
    initial_sidebar_state="expanded"
)

st.markdown("""
<style>
    .block-container {
        padding-top: 1.5rem;
        padding-bottom: 2rem;
    }

    div[data-testid="stMetric"] {
        background-color: rgba(128, 128, 128, 0.08);
        border: 1px solid rgba(128, 128, 128, 0.18);
        padding: 16px;
        border-radius: 12px;
    }

    h1, h2, h3 {
        font-weight: 650;
    }
</style>
""", unsafe_allow_html=True)


# ============================================================
# 2. SNOWFLAKE CONNECTION
# ============================================================

session = get_active_session()

DB = "RAKSHIT_PIPELINE_DB"
SCHEMA = "MARTS"

FACT_ORDERS = f"{DB}.{SCHEMA}.FACT_ORDERS"
FACT_ITEMS = f"{DB}.{SCHEMA}.FACT_ORDERS_ITEM"
FACT_REVIEWS = f"{DB}.{SCHEMA}.FACT_REVIEWS"

DIM_CUSTOMER = f"{DB}.{SCHEMA}.DIM_CUST"
DIM_RESTAURANT = f"{DB}.{SCHEMA}.DIM_RESTAURANT"
DIM_FOOD = f"{DB}.{SCHEMA}.DIM_FOOD"
DIM_DATE = f"{DB}.{SCHEMA}.DIM_DATE"


# ============================================================
# 3. HELPER FUNCTIONS
# ============================================================

def run_query(query):
    """Execute an analytical query in Snowflake."""
    result = session.sql(query).to_pandas()
    result.columns = [column.lower() for column in result.columns]
    return result


def sql_string(value):
    """Safely escape a string for a SQL literal."""
    return "'" + str(value).replace("'", "''") + "'"


def money(value):
    if value is None or pd.isna(value):
        return "₹0"
    return f"₹{value:,.0f}"


def number(value):
    if value is None or pd.isna(value):
        return "0"
    return f"{value:,.0f}"


def date_filter(alias="d"):
    return f"""
        {alias}.FULL_DATE >= TO_DATE('{start_date}')
        AND {alias}.FULL_DATE <= TO_DATE('{end_date}')
    """


def city_filter(alias="r"):
    if selected_city == "All Cities":
        return "1=1"

    return f"{alias}.CITY = {sql_string(selected_city)}"


def show_chart(data, x, y, chart_type="bar", title=None):
    if data.empty:
        st.info("No data available for this selection.")
        return

    if title:
        st.subheader(title)

    chart_data = data.set_index(x)[y]

    if chart_type == "line":
        st.line_chart(chart_data, use_container_width=True)
    elif chart_type == "area":
        st.area_chart(chart_data, use_container_width=True)
    else:
        st.bar_chart(chart_data, use_container_width=True)


# ============================================================
# 4. GET AVAILABLE DATE RANGE AND CITIES
# ============================================================

date_metadata = run_query(f"""
    SELECT
        MIN(FULL_DATE) AS MIN_DATE,
        MAX(FULL_DATE) AS MAX_DATE
    FROM {DIM_DATE}
""")

if date_metadata.empty or pd.isna(date_metadata.iloc[0]["min_date"]):
    st.error("No dates found in DIM_DATE.")
    st.stop()

min_date = pd.to_datetime(
    date_metadata.iloc[0]["min_date"]
).date()

max_date = pd.to_datetime(
    date_metadata.iloc[0]["max_date"]
).date()

cities_data = run_query(f"""
    SELECT DISTINCT CITY
    FROM {DIM_RESTAURANT}
    WHERE CITY IS NOT NULL
    ORDER BY CITY
""")

city_options = ["All Cities"] + cities_data["city"].dropna().tolist()


# ============================================================
# 5. SIDEBAR FILTERS
# ============================================================

st.sidebar.title("🍽️ Zomato Analytics")
st.sidebar.caption("Executive Intelligence Dashboard")

st.sidebar.divider()

st.sidebar.subheader("Dashboard Filters")

selected_dates = st.sidebar.date_input(
    "Select date range",
    value=(min_date, max_date),
    min_value=min_date,
    max_value=max_date
)

if isinstance(selected_dates, (tuple, list)) and len(selected_dates) == 2:
    start_date, end_date = selected_dates
elif isinstance(selected_dates, (tuple, list)) and len(selected_dates) == 1:
    start_date = end_date = selected_dates[0]
else:
    start_date = end_date = selected_dates

if start_date is None or end_date is None:
    st.warning("Please select a valid date range.")
    st.stop()

if start_date > end_date:
    st.error("Start date cannot be after end date.")
    st.stop()

selected_city = st.sidebar.selectbox(
    "Select city",
    city_options
)

st.sidebar.divider()

st.sidebar.caption(
    f"Data available: {min_date} to {max_date}"
)

st.sidebar.caption(
    "Source: Snowflake dbt MARTS"
)


# ============================================================
# 6. HEADER
# ============================================================

st.title("🍽️ ZOMATO | Executive Intelligence")

st.markdown(
    "Business performance, revenue intelligence and customer analytics"
)

st.caption(
    f"Reporting period: {start_date} to {end_date}"
    f" | Location: {selected_city}"
)

st.divider()


# ============================================================
# 7. COMMON FILTER CONDITIONS
# ============================================================

ORDER_FILTER = f"""
    {date_filter("d")}
    AND {city_filter("r")}
"""


# ============================================================
# 8. EXECUTIVE KPI QUERY
# ============================================================

kpi = run_query(f"""
    SELECT

        COUNT(DISTINCT o.ORDER_ID) AS TOTAL_ORDERS,

        COALESCE(SUM(o.SALES_AMOUNT), 0) AS TOTAL_REVENUE,

        AVG(o.SALES_AMOUNT) AS AVG_ORDER_VALUE,

        COUNT(DISTINCT o.CUSTOMER_KEY) AS TOTAL_CUSTOMERS,

        AVG(o.DELIVERY_TIME_MIN) AS AVG_DELIVERY_TIME,

        COALESCE(SUM(o.DISCOUNT), 0) AS TOTAL_DISCOUNTS

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE {ORDER_FILTER}
""")

review_kpi = run_query(f"""
    SELECT
        AVG(rv.RATING) AS AVG_RATING,
        COUNT(*) AS TOTAL_REVIEWS

    FROM {FACT_REVIEWS} rv

    JOIN {DIM_DATE} d
        ON rv.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON rv.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE
        {date_filter("d")}
        AND {city_filter("r")}
""")

total_orders = kpi.iloc[0]["total_orders"]
total_revenue = kpi.iloc[0]["total_revenue"]
avg_order_value = kpi.iloc[0]["avg_order_value"]
total_customers = kpi.iloc[0]["total_customers"]
avg_delivery = kpi.iloc[0]["avg_delivery_time"]
total_discounts = kpi.iloc[0]["total_discounts"]

avg_rating = review_kpi.iloc[0]["avg_rating"]
total_reviews = review_kpi.iloc[0]["total_reviews"]


# ============================================================
# 9. EXECUTIVE OVERVIEW
# ============================================================

st.header("Executive Overview")

st.caption(
    "A snapshot of business performance across the selected period."
)

k1, k2, k3, k4 = st.columns(4)

k1.metric(
    "Total Revenue",
    money(total_revenue)
)

k2.metric(
    "Total Orders",
    number(total_orders)
)

k3.metric(
    "Average Order Value",
    money(avg_order_value)
)

k4.metric(
    "Total Customers",
    number(total_customers)
)

k5, k6, k7, k8 = st.columns(4)

k5.metric(
    "Average Rating",
    f"{avg_rating:.2f}/5" if pd.notna(avg_rating) else "N/A"
)

k6.metric(
    "Total Reviews",
    number(total_reviews)
)

k7.metric(
    "Average Delivery Time",
    f"{avg_delivery:.1f} min" if pd.notna(avg_delivery) else "N/A"
)

k8.metric(
    "Total Discounts",
    money(total_discounts)
)

st.divider()


# ============================================================
# 10. SALES AND REVENUE ANALYSIS
# ============================================================

st.header("💰 Sales & Revenue Analysis")

monthly_sales = run_query(f"""
    SELECT

        TO_CHAR(d.FULL_DATE, 'YYYY-MM') AS MONTH,

        SUM(o.SALES_AMOUNT) AS REVENUE,

        COUNT(DISTINCT o.ORDER_ID) AS ORDERS

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE {ORDER_FILTER}

    GROUP BY 1
    ORDER BY 1
""")

yearly_sales = run_query(f"""
    SELECT

        d.YEAR,

        SUM(o.SALES_AMOUNT) AS REVENUE,

        COUNT(DISTINCT o.ORDER_ID) AS ORDERS

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE {ORDER_FILTER}

    GROUP BY d.YEAR
    ORDER BY d.YEAR
""")

payment_analysis = run_query(f"""
    SELECT

        o.PAYMENT_METHOD,

        COUNT(DISTINCT o.ORDER_ID) AS ORDERS,

        SUM(o.SALES_AMOUNT) AS REVENUE

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE {ORDER_FILTER}

    GROUP BY o.PAYMENT_METHOD
    ORDER BY REVENUE DESC
""")

sales_col1, sales_col2 = st.columns(2)

with sales_col1:
    show_chart(
        monthly_sales,
        "month",
        ["revenue"],
        "line",
        "Monthly Revenue Trend"
    )

with sales_col2:
    show_chart(
        monthly_sales,
        "month",
        ["orders"],
        "bar",
        "Monthly Order Trend"
    )

st.subheader("Year-wise Sales Performance")

show_chart(
    yearly_sales,
    "year",
    ["revenue"],
    "bar"
)

year_col1, year_col2 = st.columns(2)

with year_col1:
    st.subheader("Annual Revenue Details")
    st.dataframe(
        yearly_sales,
        use_container_width=True,
        hide_index=True
    )

with year_col2:
    st.subheader("Payment Method Analysis")
    show_chart(
        payment_analysis,
        "payment_method",
        ["revenue"],
        "bar"
    )

st.divider()


# ============================================================
# 11. RESTAURANT PERFORMANCE
# ============================================================

st.header("🏪 Restaurant Performance")

restaurant_sales = run_query(f"""
    SELECT

        r.RESTAURANT_NAME,

        r.CITY,

        COUNT(DISTINCT o.ORDER_ID) AS TOTAL_ORDERS,

        SUM(o.SALES_AMOUNT) AS REVENUE,

        AVG(o.SALES_AMOUNT) AS AVG_ORDER_VALUE,

        AVG(o.DELIVERY_TIME_MIN) AS AVG_DELIVERY_TIME,

        AVG(r.RATING) AS RESTAURANT_RATING

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE {ORDER_FILTER}

    GROUP BY
        r.RESTAURANT_NAME,
        r.CITY

    ORDER BY REVENUE DESC
""")

restaurant_col1, restaurant_col2 = st.columns(2)

with restaurant_col1:
    show_chart(
        restaurant_sales.head(10),
        "restaurant_name",
        ["revenue"],
        "bar",
        "Top 10 Restaurants by Revenue"
    )

with restaurant_col2:
    show_chart(
        restaurant_sales.head(10),
        "restaurant_name",
        ["total_orders"],
        "bar",
        "Top 10 Restaurants by Orders"
    )

st.subheader("Restaurant Performance Details")

st.dataframe(
    restaurant_sales,
    use_container_width=True,
    hide_index=True
)


# ============================================================
# 12. FASTEST-GROWING RESTAURANTS
# ============================================================

st.subheader("🚀 Fastest-Growing Restaurants")

st.caption(
    "Growth compares revenue in the selected period with the "
    "immediately preceding period of equal duration."
)

growth_query = f"""
    WITH bounds AS (

        SELECT
            TO_DATE('{start_date}') AS START_DATE,
            TO_DATE('{end_date}') AS END_DATE,

            DATEDIFF(
                DAY,
                TO_DATE('{start_date}'),
                TO_DATE('{end_date}')
            ) + 1 AS PERIOD_DAYS

    ),

    restaurant_revenue AS (

        SELECT

            r.RESTAURANT_KEY,
            r.RESTAURANT_NAME,
            r.CITY,

            SUM(
                CASE
                    WHEN d.FULL_DATE BETWEEN
                        b.START_DATE AND b.END_DATE
                    THEN o.SALES_AMOUNT
                    ELSE 0
                END
            ) AS CURRENT_REVENUE,

            SUM(
                CASE
                    WHEN d.FULL_DATE BETWEEN
                        DATEADD(DAY, -b.PERIOD_DAYS, b.START_DATE)
                        AND DATEADD(DAY, -1, b.START_DATE)
                    THEN o.SALES_AMOUNT
                    ELSE 0
                END
            ) AS PREVIOUS_REVENUE

        FROM {FACT_ORDERS} o

        JOIN {DIM_DATE} d
            ON o.DATE_KEY = d.DATE_KEY

        JOIN {DIM_RESTAURANT} r
            ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

        CROSS JOIN bounds b

        WHERE
            (
                d.FULL_DATE BETWEEN b.START_DATE AND b.END_DATE

                OR

                d.FULL_DATE BETWEEN
                    DATEADD(DAY, -b.PERIOD_DAYS, b.START_DATE)
                    AND DATEADD(DAY, -1, b.START_DATE)
            )

            AND {city_filter("r")}

        GROUP BY
            r.RESTAURANT_KEY,
            r.RESTAURANT_NAME,
            r.CITY
    )

    SELECT

        RESTAURANT_NAME,
        CITY,
        CURRENT_REVENUE,
        PREVIOUS_REVENUE,

        CURRENT_REVENUE - PREVIOUS_REVENUE
            AS REVENUE_CHANGE,

        ROUND(
            (
                (CURRENT_REVENUE - PREVIOUS_REVENUE)
                / NULLIF(PREVIOUS_REVENUE, 0)
            ) * 100,
            2
        ) AS GROWTH_PERCENT

    FROM restaurant_revenue

    WHERE
        CURRENT_REVENUE > 0
        AND PREVIOUS_REVENUE > 0

    ORDER BY GROWTH_PERCENT DESC

    LIMIT 10
"""

growth_data = run_query(growth_query)

if not growth_data.empty:
    show_chart(
        growth_data,
        "restaurant_name",
        ["growth_percent"],
        "bar"
    )

    st.dataframe(
        growth_data,
        use_container_width=True,
        hide_index=True
    )
else:
    st.info(
        "No restaurants have revenue in both comparison periods. "
        "Try a different date range."
    )

st.divider()


# ============================================================
# 13. CITY-WISE BUSINESS ANALYSIS
# ============================================================

st.header("🌆 City-wise Business Analysis")

city_sales = run_query(f"""
    SELECT

        r.CITY,

        COUNT(DISTINCT o.ORDER_ID) AS TOTAL_ORDERS,

        SUM(o.SALES_AMOUNT) AS REVENUE,

        AVG(o.SALES_AMOUNT) AS AVG_ORDER_VALUE,

        COUNT(DISTINCT r.RESTAURANT_KEY) AS ACTIVE_RESTAURANTS

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE {ORDER_FILTER}

    GROUP BY r.CITY

    ORDER BY REVENUE DESC
""")

city_col1, city_col2 = st.columns(2)

with city_col1:
    show_chart(
        city_sales.head(15),
        "city",
        ["revenue"],
        "bar",
        "Top Cities by Revenue"
    )

with city_col2:
    show_chart(
        city_sales.head(15),
        "city",
        ["total_orders"],
        "bar",
        "Top Cities by Orders"
    )

st.subheader("City Performance Ranking")

st.dataframe(
    city_sales,
    use_container_width=True,
    hide_index=True
)

if not city_sales.empty:
    best_city = city_sales.iloc[0]

    st.success(
        f"Highest-revenue city: {best_city['city']} "
        f"with revenue of {money(best_city['revenue'])}."
    )

st.divider()


# ============================================================
# 14. CUSTOMER ANALYTICS
# ============================================================

st.header("👥 Customer Analytics")

customer_segments = run_query(f"""
    SELECT

        COALESCE(c.GENDER, 'Unknown') AS GENDER,

        COALESCE(c.OCCUPATION, 'Unknown') AS OCCUPATION,

        COUNT(DISTINCT o.CUSTOMER_KEY) AS CUSTOMERS,

        SUM(o.SALES_AMOUNT) AS REVENUE,

        COUNT(DISTINCT o.ORDER_ID) AS TOTAL_ORDERS,

        AVG(o.SALES_AMOUNT) AS AVG_ORDER_VALUE

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    LEFT JOIN {DIM_CUSTOMER} c
        ON o.CUSTOMER_KEY = c.CUSTOMER_KEY

    WHERE {ORDER_FILTER}

    GROUP BY 1, 2

    ORDER BY REVENUE DESC
""")

customer_col1, customer_col2 = st.columns(2)

with customer_col1:
    gender_data = run_query(f"""
        SELECT

            COALESCE(c.GENDER, 'Unknown') AS GENDER,

            COUNT(DISTINCT o.CUSTOMER_KEY) AS CUSTOMERS

        FROM {FACT_ORDERS} o

        JOIN {DIM_DATE} d
            ON o.DATE_KEY = d.DATE_KEY

        LEFT JOIN {DIM_RESTAURANT} r
            ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

        LEFT JOIN {DIM_CUSTOMER} c
            ON o.CUSTOMER_KEY = c.CUSTOMER_KEY

        WHERE {ORDER_FILTER}

        GROUP BY 1
        ORDER BY CUSTOMERS DESC
    """)

    show_chart(
        gender_data,
        "gender",
        ["customers"],
        "bar",
        "Customers by Gender"
    )

with customer_col2:
    occupation_data = run_query(f"""
        SELECT

            COALESCE(c.OCCUPATION, 'Unknown') AS OCCUPATION,

            COUNT(DISTINCT o.CUSTOMER_KEY) AS CUSTOMERS,

            SUM(o.SALES_AMOUNT) AS REVENUE

        FROM {FACT_ORDERS} o

        JOIN {DIM_DATE} d
            ON o.DATE_KEY = d.DATE_KEY

        LEFT JOIN {DIM_RESTAURANT} r
            ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

        LEFT JOIN {DIM_CUSTOMER} c
            ON o.CUSTOMER_KEY = c.CUSTOMER_KEY

        WHERE {ORDER_FILTER}

        GROUP BY 1
        ORDER BY REVENUE DESC
    """)

    show_chart(
        occupation_data.head(10),
        "occupation",
        ["revenue"],
        "bar",
        "Revenue by Occupation"
    )

st.subheader("Top Customers by Spending")

top_customers = run_query(f"""
    SELECT

        c.CUSTOMER_KEY,

        c.USER_NAME,

        c.AGE,

        c.GENDER,

        c.OCCUPATION,

        COUNT(DISTINCT o.ORDER_ID) AS TOTAL_ORDERS,

        SUM(o.SALES_AMOUNT) AS TOTAL_SPENDING

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    JOIN {DIM_CUSTOMER} c
        ON o.CUSTOMER_KEY = c.CUSTOMER_KEY

    WHERE {ORDER_FILTER}

    GROUP BY
        c.CUSTOMER_KEY,
        c.USER_NAME,
        c.AGE,
        c.GENDER,
        c.OCCUPATION

    ORDER BY TOTAL_SPENDING DESC

    LIMIT 15
""")

st.dataframe(
    top_customers,
    use_container_width=True,
    hide_index=True
)

st.divider()


# ============================================================
# 15. FOOD AND ITEM ANALYTICS
# ============================================================

st.header("🍔 Food & Item Analytics")

food_sales = run_query(f"""
    SELECT

        f.ITEM,

        f.VEG_OR_NON_VEG,

        SUM(oi.QUANTITY) AS TOTAL_QUANTITY_SOLD,

        SUM(oi.LINE_AMOUNT) AS TOTAL_REVENUE,

        COUNT(DISTINCT oi.ORDER_ID) AS ORDERS

    FROM {FACT_ITEMS} oi

    JOIN {FACT_ORDERS} o
        ON oi.ORDER_ID = o.ORDER_ID

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON oi.RESTAURANT_KEY = r.RESTAURANT_KEY

    JOIN {DIM_FOOD} f
        ON oi.FOOD_KEY = f.FOOD_KEY

    WHERE {ORDER_FILTER}

    GROUP BY
        f.ITEM,
        f.VEG_OR_NON_VEG

    ORDER BY TOTAL_REVENUE DESC
""")

food_col1, food_col2 = st.columns(2)

with food_col1:
    show_chart(
        food_sales.head(10),
        "item",
        ["total_revenue"],
        "bar",
        "Top 10 Foods by Revenue"
    )

with food_col2:
    show_chart(
        food_sales.head(10),
        "item",
        ["total_quantity_sold"],
        "bar",
        "Top 10 Foods by Quantity"
    )

food_category = run_query(f"""
    SELECT

        f.VEG_OR_NON_VEG,

        SUM(oi.QUANTITY) AS TOTAL_QUANTITY,

        SUM(oi.LINE_AMOUNT) AS TOTAL_REVENUE

    FROM {FACT_ITEMS} oi

    JOIN {FACT_ORDERS} o
        ON oi.ORDER_ID = o.ORDER_ID

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON oi.RESTAURANT_KEY = r.RESTAURANT_KEY

    JOIN {DIM_FOOD} f
        ON oi.FOOD_KEY = f.FOOD_KEY

    WHERE {ORDER_FILTER}

    GROUP BY f.VEG_OR_NON_VEG

    ORDER BY TOTAL_REVENUE DESC
""")

st.subheader("Vegetarian vs Non-Vegetarian Performance")

show_chart(
    food_category,
    "veg_or_non_veg",
    ["total_revenue"],
    "bar"
)

st.subheader("Food Item Performance Details")

st.dataframe(
    food_sales,
    use_container_width=True,
    hide_index=True
)

st.divider()


# ============================================================
# 16. REVIEWS AND CUSTOMER SATISFACTION
# ============================================================

st.header("⭐ Customer Satisfaction & Reviews")

rating_distribution = run_query(f"""
    SELECT

        rv.RATING,

        COUNT(*) AS TOTAL_REVIEWS

    FROM {FACT_REVIEWS} rv

    JOIN {DIM_DATE} d
        ON rv.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON rv.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE
        {date_filter("d")}
        AND {city_filter("r")}

    GROUP BY rv.RATING

    ORDER BY rv.RATING
""")

restaurant_ratings = run_query(f"""
    SELECT

        r.RESTAURANT_NAME,

        r.CITY,

        COUNT(*) AS TOTAL_REVIEWS,

        AVG(rv.RATING) AS AVG_CUSTOMER_RATING

    FROM {FACT_REVIEWS} rv

    JOIN {DIM_DATE} d
        ON rv.DATE_KEY = d.DATE_KEY

    JOIN {DIM_RESTAURANT} r
        ON rv.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE
        {date_filter("d")}
        AND {city_filter("r")}

    GROUP BY
        r.RESTAURANT_NAME,
        r.CITY

    HAVING COUNT(*) >= 1

    ORDER BY AVG_CUSTOMER_RATING DESC
    LIMIT 15
""")

review_col1, review_col2 = st.columns(2)

with review_col1:
    show_chart(
        rating_distribution,
        "rating",
        ["total_reviews"],
        "bar",
        "Rating Distribution"
    )

with review_col2:
    show_chart(
        restaurant_ratings,
        "restaurant_name",
        ["avg_customer_rating"],
        "bar",
        "Top Restaurants by Customer Rating"
    )

st.subheader("Restaurant Customer Satisfaction")

st.dataframe(
    restaurant_ratings,
    use_container_width=True,
    hide_index=True
)

st.divider()


# ============================================================
# 17. ORDER STATUS AND DELIVERY ANALYSIS
# ============================================================

st.header("🚚 Order & Delivery Performance")

status_analysis = run_query(f"""
    SELECT

        o.ORDER_STATUS,

        COUNT(DISTINCT o.ORDER_ID) AS TOTAL_ORDERS,

        SUM(o.SALES_AMOUNT) AS REVENUE

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE {ORDER_FILTER}

    GROUP BY o.ORDER_STATUS

    ORDER BY TOTAL_ORDERS DESC
""")

delivery_analysis = run_query(f"""
    SELECT

        r.CITY,

        AVG(o.DELIVERY_TIME_MIN) AS AVG_DELIVERY_TIME,

        COUNT(DISTINCT o.ORDER_ID) AS TOTAL_ORDERS

    FROM {FACT_ORDERS} o

    JOIN {DIM_DATE} d
        ON o.DATE_KEY = d.DATE_KEY

    LEFT JOIN {DIM_RESTAURANT} r
        ON o.RESTAURANT_KEY = r.RESTAURANT_KEY

    WHERE
        {ORDER_FILTER}
        AND o.DELIVERY_TIME_MIN IS NOT NULL

    GROUP BY r.CITY

    ORDER BY AVG_DELIVERY_TIME
""")

delivery_col1, delivery_col2 = st.columns(2)

with delivery_col1:
    show_chart(
        status_analysis,
        "order_status",
        ["total_orders"],
        "bar",
        "Orders by Status"
    )

with delivery_col2:
    show_chart(
        delivery_analysis,
        "city",
        ["avg_delivery_time"],
        "bar",
        "Average Delivery Time by City"
    )

st.subheader("Delivery Performance Details")

st.dataframe(
    delivery_analysis,
    use_container_width=True,
    hide_index=True
)


# ============================================================
# 18. FOOTER
# ============================================================

st.divider()

st.caption(
    "Zomato Executive Intelligence | "
    "Powered by Snowflake, dbt and Streamlit"
)

st.caption(
    "All dashboard figures are calculated from the selected "
    "date range and city using the Snowflake MARTS models."
)
