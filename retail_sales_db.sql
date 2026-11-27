/*
PROJECT: Retail Sales Analysis using PostgreSQL
Input: sales_raw_500.csv (exported from the supplied Excel workbook)
Run from the folder containing this file and the CSV:
  createdb retail_sales_db
  psql -d retail_sales_db -f sales_analysis.sql

The staging table preserves all imported rows. The clean table removes repeated
Order_ID records (the source contains 20 repeated rows / 10 duplicated IDs)
and retains rows with missing dates so they are not silently discarded.
*/

/*CREATE SCHEMA IF NOT EXISTS retail;*/
/*SET search_path TO retail, public;*/

DROP TABLE IF EXISTS sales_staging CASCADE;
CREATE TABLE sales_staging (
    order_id       INTEGER,
    order_date     DATE,
    customer       VARCHAR(100),
    region         VARCHAR(30),
    product        VARCHAR(50),
    sales          NUMERIC(12,2),
    cost           NUMERIC(12,2)
);

--Confirm the existing staging table and inspect its data
SELECT *
FROM sales_staging
LIMIT 10;

SELECT COUNT(*) AS raw_rows
FROM sales_staging;
SELECT *

-- Data quality checks on raw import

-- Missing dates
SELECT COUNT(*) AS rows_missing_order_date
FROM sales_staging
WHERE order_date IS NULL;

-- Duplicate Order_IDs
SELECT
    order_id,
    COUNT(*) AS occurrences
FROM sales_staging
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC, order_id;

SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE customer IS NULL OR BTRIM(customer) = '') AS missing_customer,
    COUNT(*) FILTER (WHERE region IS NULL OR BTRIM(region) = '') AS missing_region,
    COUNT(*) FILTER (WHERE product IS NULL OR BTRIM(product) = '') AS missing_product,
    COUNT(*) FILTER (WHERE sales IS NULL) AS missing_sales,
    COUNT(*) FILTER (WHERE cost IS NULL) AS missing_cost,
    COUNT(*) FILTER (WHERE sales < 0 OR cost < 0) AS negative_amount_rows
FROM sales_staging;





-- Run psql from the folder where sales_raw_500.csv is located.
-- If needed, replace the relative path with the full path to your CSV.
--\copy sales_staging(order_id, order_date, customer, region, product, sales, cost) FROM 'sales_raw_500.csv' WITH (FORMAT csv, HEADER true, NULL '');


-- Data quality checks on raw import
SELECT COUNT(*) AS raw_rows FROM sales_staging;
SELECT COUNT(*) AS rows_missing_order_date
FROM sales_staging WHERE order_date IS NULL;
SELECT order_id, COUNT(*) AS occurrences
FROM sales_staging
GROUP BY order_id HAVING COUNT(*) > 1
ORDER BY occurrences DESC, order_id;

-- Create a deduplicated analytical table. Exact duplicate IDs in this file
-- represent repeated copies of the same row; retain one record per Order_ID.
---DROP TABLE IF EXISTS sales_clean CASCADE;


CREATE TABLE sales_clean AS
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY order_id
               ORDER BY order_date NULLS LAST, customer, region, product, sales, cost
           ) AS rn
    FROM sales_staging
)
SELECT order_id, order_date, customer, region, product, sales, cost,
       (sales - cost) AS profit,
       CASE WHEN sales = 0 THEN NULL
            ELSE ROUND(((sales - cost) / sales) * 100, 2)
       END AS profit_margin_pct
FROM ranked
WHERE rn = 1;


--ALTER TABLE sales_clean ADD CONSTRAINT sales_clean_pk PRIMARY KEY (order_id);
--ALTER TABLE sales_clean ADD CONSTRAINT sales_nonnegative_chk CHECK (sales >= 0 AND cost >= 0);
--CREATE INDEX idx_sales_clean_order_date ON sales_clean(order_date);
--CREATE INDEX idx_sales_clean_region ON sales_clean(region);
--CREATE INDEX idx_sales_clean_product ON sales_clean(product);

-- 4. Verify the cleaned table

SELECT
    COUNT(*) AS clean_rows,
    COUNT(*) FILTER (WHERE order_date IS NULL) AS missing_dates_retained
FROM sales_clean;

SELECT COUNT(*) AS clean_rows
FROM sales_clean;

-- This query should return no rows
SELECT order_id, COUNT(*) AS occurrences
FROM sales_clean
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check for missing key fields and invalid negative amounts
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE customer IS NULL OR BTRIM(customer) = '') AS missing_customer,
    COUNT(*) FILTER (WHERE region IS NULL OR BTRIM(region) = '') AS missing_region,
    COUNT(*) FILTER (WHERE product IS NULL OR BTRIM(product) = '') AS missing_product,
    COUNT(*) FILTER (WHERE sales IS NULL) AS missing_sales,
    COUNT(*) FILTER (WHERE cost IS NULL) AS missing_cost,
    COUNT(*) FILTER (WHERE sales < 0 OR cost < 0) AS negative_amount_rows
FROM sales_staging;



-- Helpful summary view for Power BI / Excel connection
CREATE OR REPLACE VIEW vw_sales_monthly AS
SELECT DATE_TRUNC('month', order_date)::date AS sales_month,
       COUNT(*) AS orders,
       SUM(sales) AS revenue,
       SUM(cost) AS total_cost,
       SUM(profit) AS total_profit,
       ROUND(AVG(profit_margin_pct), 2) AS avg_profit_margin_pct
FROM sales_clean
WHERE order_date IS NOT NULL
GROUP BY 1;



CREATE OR REPLACE VIEW vw_sales_by_region AS
SELECT region, COUNT(*) AS orders, SUM(sales) AS revenue,
       SUM(cost) AS total_cost, SUM(profit) AS total_profit,
       ROUND(SUM(profit) / NULLIF(SUM(sales),0) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY region;

CREATE OR REPLACE VIEW vw_sales_by_product AS
SELECT product, COUNT(*) AS orders, SUM(sales) AS revenue,
       SUM(cost) AS total_cost, SUM(profit) AS total_profit,
       ROUND(SUM(profit) / NULLIF(SUM(sales),0) * 100, 2) AS profit_margin_pct
FROM sales_clean
GROUP BY product;

-- ============================================================
-- BUSINESS QUESTIONS / PORTFOLIO QUERIES
-- ============================================================

-- 1. Overall business KPIs
SELECT COUNT(*) AS unique_orders,
       SUM(sales) AS total_revenue,
       SUM(cost) AS total_cost,
       SUM(profit) AS total_profit,
       ROUND(SUM(profit) / NULLIF(SUM(sales),0) * 100, 2) AS profit_margin_pct,
       ROUND(AVG(sales), 2) AS average_order_value
FROM sales_clean;

-- 2. Monthly revenue and profit trend
SELECT * FROM vw_sales_monthly ORDER BY sales_month;

-- 3. Best and worst performing regions by profit
SELECT * FROM vw_sales_by_region ORDER BY total_profit DESC;

-- 4. Product performance and profitability
SELECT * FROM vw_sales_by_product ORDER BY total_profit DESC;

-- 5. Top 5 customers by revenue
SELECT customer, COUNT(*) AS orders, SUM(sales) AS revenue,
       SUM(profit) AS profit
FROM sales_clean
GROUP BY customer
ORDER BY revenue DESC
LIMIT 5;

-- 6. Top 3 products in each region (window function)
WITH product_region AS (
    SELECT
        region,
        product,
        SUM(sales) AS revenue,
        SUM(profit) AS profit
    FROM public.sales_clean
    GROUP BY region, product
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY region
            ORDER BY revenue DESC
        ) AS product_rank
    FROM product_region
)
SELECT
    region,
    product,
    revenue,
    profit,
    product_rank
FROM ranked
WHERE product_rank <= 3
ORDER BY region, product_rank;

-- 7. Month-over-month revenue growth
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_date)::date AS sales_month,
           SUM(sales) AS revenue
    FROM sales_clean
    WHERE order_date IS NOT NULL
    GROUP BY 1
),
with_previous AS (
    SELECT sales_month, revenue,
           LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM monthly
)
SELECT sales_month, revenue, previous_month_revenue,
       ROUND((revenue - previous_month_revenue) /
             NULLIF(previous_month_revenue, 0) * 100, 2) AS mom_growth_pct
FROM with_previous
ORDER BY sales_month;

-- 8. Customers with above-average total spend
WITH customer_spend AS (
    SELECT customer, SUM(sales) AS revenue
    FROM sales_clean
    GROUP BY customer
)
SELECT customer, revenue
FROM customer_spend
WHERE revenue > (SELECT AVG(revenue) FROM customer_spend)
ORDER BY revenue DESC;

-- 9. Data quality report
SELECT
    (SELECT COUNT(*) FROM sales_staging) AS raw_rows,
    (SELECT COUNT(*) FROM sales_clean) AS unique_orders,
    (SELECT COUNT(*) FROM sales_staging WHERE order_date IS NULL) AS missing_dates_raw,
    (SELECT COUNT(*) FROM sales_staging) -
      (SELECT COUNT(*) FROM sales_clean) AS duplicate_rows_removed,
    (SELECT COUNT(*) FROM sales_clean WHERE order_date IS NULL) AS missing_dates_retained;

-- 10. Find the highest-profit individual orders
SELECT order_id, order_date, customer, region, product, sales, cost, profit,
       profit_margin_pct
FROM sales_clean
ORDER BY profit DESC
LIMIT 10;
