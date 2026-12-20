
# Dis-Chem Retail Data Analysis

## Project Overview

This project focuses on analysing Dis-Chem's retail data to understand sales performance, customer activity, product categories and business performance.

The aim is to use data to answer important business questions and provide useful information that can help the Head of Retail make better decisions.

The project uses sales data and supporting business information to explore trends and identify areas that may need attention.

## Tools Used

- **Databricks:** Used as the main data analysis environment.
- **SQL:** Used to query, join and analyse the data.
- **Databricks AI/BI Dashboards:** Used to prepare a dashboard for presenting business performance.
- **GitHub:** Used to store and document the project.

## Data Used

The project includes 10 data files:

- 8 gold-layer tables containing the main business data.
- 2 additional business-supplied tables containing product cost and marketing category information.

Some of the main tables include:

- `fact_sales_line` – sales transactions and sales amounts.
- `dim_product` – product names and categories.
- `dim_date` – dates and financial-year information.
- `dim_customer` – customer and Wellness Club information.
- `dim_store` – store information.
- `fact_campaign_audience` – campaign audience information.
- `legacy_reports` and `legacy_report_figures` – information used to review older reports.

## Work Completed So Far

The data was organised in Databricks under the `da_assessment.dischem` schema.

SQL was used to prepare a sales performance query by joining the sales, product and date tables.

The query calculates:

- Total net sales.
- Total units sold.
- Number of transactions.
- Average selling price.
- Sales by product category.
- Sales by fiscal year and fiscal period.

The work also included preparing the sales dataset for a Databricks AI/BI dashboard.

## Dashboard Purpose

The planned dashboard is called **Dis-Chem Retail Performance Dashboard**.

It is intended to give the Head of Retail a clear view of sales performance through:

- Sales trends across fiscal periods.
- Net sales by product category.
- Units sold by product category.
- Key sales performance figures.
- A detailed sales summary.

The dashboard visuals are still to be completed.

## Business Questions

The wider assessment focuses on six key areas:

1. Net sales by product category and fiscal period.
2. Wellness Club membership and customer spending.
3. Sales growth by category and store, including price and volume changes.
4. Product category profitability and reconciliation of Marketing figures with the gold-layer data.
5. The performance of the March 2026 Wellness Club activation campaign.
6. Reviewing legacy reports and identifying reporting differences.

## Expected Business Value

This analysis is intended to help Dis-Chem understand which categories and stores are performing well, how sales are changing, and whether marketing activities are delivering value.

It also aims to improve confidence in business reporting by comparing different data sources and identifying differences in reported figures.

## Project Status

The SQL sales dataset has been prepared and the dashboard setup has started. The dashboard visuals and the remaining assessment analysis still need to be completed.

