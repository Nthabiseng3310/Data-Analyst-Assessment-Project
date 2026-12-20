-- Databricks notebook source
-- MAGIC %md
-- MAGIC ##Displaying the dischem dataset

-- COMMAND ----------

SHOW TABLES IN da_assessment.dischem;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Data Inspection

-- COMMAND ----------

DESCRIBE da_assessment.dischem.dim_customer;

-- COMMAND ----------

DESCRIBE da_assessment.dischem.dim_product;

-- COMMAND ----------

DESCRIBE da_assessment.dischem.dim_store;

-- COMMAND ----------

DESCRIBE da_assessment.dischem.dim_date;

-- COMMAND ----------

DESCRIBE da_assessment.dischem.legacy_reports;

-- COMMAND ----------

DESCRIBE da_assessment.dischem.legacy_report_figures;

-- COMMAND ----------

DESCRIBE da_assessment.dischem. product_cost_greg;

-- COMMAND ----------

DESCRIBE da_assessment.dischem.category_month;

-- COMMAND ----------

DESCRIBE da_assessment.dischem.fact_sales_line;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##checking for number of Records

-- COMMAND ----------

SELECT COUNT(*) FROM da_assessment.dischem.fact_sales_line;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##Work through the six questions
-- MAGIC ##Question 1: Net sales by category and fiscal period

-- COMMAND ----------

CREATE OR REPLACE VIEW vw_q1_sales_by_fiscal_period AS

SELECT
    d.fiscal_year,
    d.fiscal_period,
    p.category,
    SUM(s.net_amount) AS total_net_sales

FROM da_assessment.dischem.fact_sales_line s

JOIN da_assessment.dischem.dim_date d
    ON s.date_key = d.date_key

JOIN da_assessment.dischem.dim_product p
    ON s.product_key = p.product_key

WHERE d.fiscal_year IN (2026, 2027)

GROUP BY
    d.fiscal_year,
    d.fiscal_period,
    p.category;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC I am connecting sales to the calendar and product tables,then adds up net sales, and group the results by category and fiscal period.

-- COMMAND ----------

SELECT *
FROM vw_q1_sales_by_fiscal_period
ORDER BY fiscal_year, fiscal_period, category;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##Question 2: Wellness Club members and annual spending
-- MAGIC ##Business question: How many members do we have, and how much does each member spend in a year?

-- COMMAND ----------

--counting unique members
SELECT
    COUNT(DISTINCT customer_key) AS total_members
FROM da_assessment.dischem. dim_customer;

-- COMMAND ----------

--Annual spending Structure
CREATE OR REPLACE VIEW vw_q2_member_annual_spend AS

SELECT
    s.customer_key,
    d.year AS calendar_year,
    SUM(s.net_amount) AS annual_spend

FROM da_assessment.dischem.fact_sales_line s

JOIN da_assessment.dischem.dim_date d
    ON s.date_key = d.date_key

WHERE s.customer_key IS NOT NULL

GROUP BY
    s.customer_key,
    d.year;

-- COMMAND ----------

--Calculaying the AVG:this code calculates how much each member spends in each calendar year, then calculates the average member spending.

SELECT
    calendar_year,
    COUNT(DISTINCT customer_key) AS members,
    ROUND(AVG(annual_spend), 2) AS average_annual_spend
FROM vw_q2_member_annual_spend
GROUP BY calendar_year
ORDER BY calendar_year;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##Question 3: Where does sales growth come from?
-- MAGIC ##Business question: Which categories and stores contributed to sales growth over the 18-month period? Was growth caused by higher prices or increased sales volume?

-- COMMAND ----------

--We need to compare sales between periods and calculate:
- Net sales.
- Units sold.
- Average selling price.--

-- COMMAND ----------

CREATE OR REPLACE VIEW vw_q3_sales_by_month AS

SELECT
    d.year AS calendar_year,
    d.month AS calendar_month,
    p.category,
    st.store_name,

    SUM(s.net_amount) AS net_sales,
    SUM(s.quantity) AS units_sold,

    SUM(s.net_amount) /
        NULLIF(SUM(s.quantity), 0) AS average_selling_price

FROM da_assessment.dischem.fact_sales_line s

JOIN da_assessment.dischem.dim_date d
    ON s.date_key = d.date_key

JOIN da_assessment.dischem.dim_product p
    ON s.product_key = p.product_key

JOIN da_assessment.dischem.dim_store st
    ON s.store_key = st.store_key

GROUP BY
    d.year,
    d.month,
    p.category,
    st.store_name;

-- COMMAND ----------

--This gives us the monthly figures needed to investigate growth.--
SELECT *
FROM vw_q3_sales_by_month
ORDER BY calendar_year, calendar_month, category, store_name;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##Question 4: Which categories earn the most?
-- MAGIC ##Business question: Which categories are most profitable, and is Marketing's summary reliable?

-- COMMAND ----------

--Comparing the golden 8 datasets with the 2non-golden datasets--
 CREATE OR REPLACE VIEW vw_q4_category_profit AS

SELECT
    p.category,

    SUM(s.net_amount) AS net_sales,

    SUM(s.quantity * c.cost_price) AS estimated_cost,

    SUM(s.net_amount)
      - SUM(s.quantity * c.cost_price) AS estimated_profit

FROM da_assessment.dischem.fact_sales_line s

JOIN da_assessment.dischem.dim_product p
    ON s.product_key = p.product_key

JOIN da_assessment.dischem.product_cost_greg c
    ON s.product_key = c.product_key

GROUP BY p.category;

-- COMMAND ----------

SELECT
    category,
    CAST(net_sales AS DECIMAL(18, 2)) AS net_sales,
    CAST(estimated_cost AS DECIMAL(18, 2)) AS estimated_cost,
    CAST(estimated_profit AS DECIMAL(18, 2)) AS estimated_profit
FROM vw_q4_category_profit
ORDER BY estimated_profit DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##Question 5: Was the March 2026 campaign successful?
-- MAGIC ##Business question: Did the members who received the campaign spend more than the members who did not?

-- COMMAND ----------

--comparing the treatment group against the holdout group.--
CREATE OR REPLACE VIEW vw_q5_campaign_spend AS

SELECT
    a.audience_group,

    COUNT(DISTINCT a.customer_key) AS members,

    SUM(s.net_amount) AS total_spend,

    AVG(s.net_amount) AS average_transaction_value

FROM da_assessment.dischem.fact_campaign_audience a

LEFT JOIN da_assessment.dischem.fact_sales_line s
    ON a.customer_key = s.customer_key

WHERE (a.sent_date >= DATE '2026-03-01'
      AND a.sent_date < DATE '2026-04-01')
   OR a.sent_date IS NULL

GROUP BY a.audience_group;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##Question 6: Audit the 12 legacy reports
-- MAGIC ##Business question: Which reports should be retired, and which definitions conflict with the gold layer?

-- COMMAND ----------

--First check the reports--
SELECT *
FROM da_assessment.dischem.legacy_reports
ORDER BY report_id;

-- COMMAND ----------

--Check thier published figures--
SELECT *
FROM da_assessment.dischem.legacy_report_figures
ORDER BY report_id;

-- COMMAND ----------

--Check the most used reports--so as to use the report definitions, usage, and differences against the gold-layer calculations to identify the three reports to retire
SELECT
    report_id,
    report_name,
    views_90d
FROM da_assessment.dischem.legacy_reports
ORDER BY views_90d ASC;

-- COMMAND ----------

SELECT
    d.fiscal_year,
    d.fiscal_period,
    d.fiscal_period_label,
    p.category,
    ROUND(SUM(s.net_amount), 2) AS total_net_sales,
    SUM(s.quantity) AS total_units_sold,
    COUNT(DISTINCT s.transaction_id) AS total_transactions,
    ROUND(
        SUM(s.net_amount) / NULLIF(SUM(s.quantity), 0), 2
    ) AS average_selling_price
FROM da_assessment.dischem.fact_sales_line s

JOIN da_assessment.dischem.dim_date d
    ON s.date_key = d.date_key

JOIN da_assessment.dischem.dim_product p
    ON s.product_key = p.product_key

WHERE d.fiscal_year IN (2026, 2027)

GROUP BY
    d.fiscal_year,
    d.fiscal_period,
    d.fiscal_period_label,
    p.category

ORDER BY
    d.fiscal_year,
    d.fiscal_period,
    p.category;
