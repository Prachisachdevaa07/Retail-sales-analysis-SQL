# 📊 Retail Sales Analysis Using PostgreSQL

## 📌 Project Overview

This project focuses on analyzing retail sales data using **PostgreSQL** to identify business insights, evaluate sales performance, and understand profitability across different products, customers, and regions.

The project involves importing raw sales data, performing data quality checks, removing duplicate records, handling missing values, creating calculated columns, and writing SQL queries to answer real-world business questions.

The goal is to transform raw sales data into meaningful information that can support business decision-making.

---

## 🎯 Project Objectives

- Analyze overall retail sales and business performance.
- Identify and remove duplicate order records.
- Detect missing values and perform data quality checks.
- Calculate profit and profit margin.
- Analyze monthly sales and profit trends.
- Identify top-performing products and regions.
- Find the highest-revenue customers.
- Answer business questions using SQL queries.

---

## 🛠️ Tools & Technologies

| Tool | Purpose |
|---|---|
| PostgreSQL | Database management and data analysis |
| pgAdmin 4 | SQL query execution and database management |
| Microsoft Excel | Source dataset |
| SQL | Data cleaning, transformation, and analysis |
| GitHub | Project documentation and version control |

---

## 📂 Dataset Description

The project uses a retail sales dataset exported from an Excel workbook in CSV format.

**Dataset:** `sales_raw_500.csv`

The dataset contains the following columns:

| Column Name | Description |
|---|---|
| Order_ID | Unique order identifier |
| Order_Date | Date of the order |
| Customer | Customer name |
| Region | Sales region |
| Product | Product purchased |
| Sales | Total sales amount |
| Cost | Cost of the product |

**Dataset Summary:**
- Total records imported: 520
- Duplicate records: 20
- Duplicated Order IDs: 10
- Missing Order Dates: 18
- Unique orders after deduplication: 500

---

## 🧹 Data Cleaning & Transformation

Data cleaning was performed using PostgreSQL to improve data quality and prepare the dataset for analysis.

The following operations were performed:

1. **Data Import:** Imported the CSV dataset into PostgreSQL using pgAdmin 4.

2. **Duplicate Identification:** Used `GROUP BY`, `COUNT()` and `HAVING` to identify duplicate Order IDs.

3. **Missing Value Detection:** Checked missing values in Order Date and other important columns.

4. **Duplicate Removal:** Used `ROW_NUMBER()` and `PARTITION BY` to retain one record per Order ID.

5. **Missing Date Handling:** Retained records with missing Order Dates instead of deleting them.

6. **Calculated Columns:** Created additional columns to calculate profitability.

**Profit Calculation:**

```sql
Profit = Sales - Cost
```

**Profit Margin Calculation:**

```sql
Profit Margin (%) = ((Sales - Cost) / Sales) * 100
```

The cleaned dataset contains 500 unique order records.

---

## 📈 SQL Analysis & Business Questions

The project uses SQL queries to answer the following 10 business questions:

| No. | Business Question |
|---|---|
| 1 | What are the overall business KPIs, including revenue, cost, profit, and profit margin? |
| 2 | What are the monthly sales and profit trends? |
| 3 | Which regions generate the highest and lowest profits? |
| 4 | Which products perform best in terms of revenue and profitability? |
| 5 | Who are the top 5 customers based on total revenue? |
| 6 | What are the top 3 products in each region? |
| 7 | What is the month-over-month revenue growth? |
| 8 | Which customers have spending above the average customer spend? |
| 9 | What does the data quality report reveal? |
| 10 | Which individual orders generate the highest profit? |

---

## 🧠 SQL Concepts & Functions Used

The following SQL concepts were applied throughout the project:

| SQL Concept | Application |
|---|---|
| SELECT | Retrieving data |
| WHERE | Filtering records |
| ORDER BY | Sorting results |
| GROUP BY | Aggregating data |
| HAVING | Filtering grouped results |
| COUNT(), SUM(), AVG() | Aggregate calculations |
| CASE WHEN | Conditional calculations |
| CTEs | Structuring complex queries |
| ROW_NUMBER() | Identifying duplicate records |
| DENSE_RANK() | Ranking products within regions |
| LAG() | Calculating previous month's revenue |
| DATE_TRUNC() | Monthly sales analysis |
| NULLIF() | Handling division by zero |
| CREATE VIEW | Creating reusable analytical views |
| CREATE INDEX | Improving query performance |

---

## 📊 Analytical Views Created

Three SQL views were created to simplify reporting and make the data easier to connect with reporting tools such as Power BI or Excel.

**1. vw_sales_monthly**

- Monthly order count
- Monthly revenue
- Total cost
- Total profit
- Average profit margin

**2. vw_sales_by_region**

- Orders by region
- Revenue by region
- Total cost
- Total profit
- Profit margin by region

**3. vw_sales_by_product**

- Orders by product
- Product revenue
- Total cost
- Total profit
- Product profit margin
---

## ⚙️ How to Run This Project

### Step 1: Install PostgreSQL

Install PostgreSQL and pgAdmin 4 on your system.

### Step 2: Create a Database

Create a new database named:

```sql
CREATE DATABASE retail_sales_db;
```

### Step 3: Create the Staging Table

Create the `sales_staging` table using the SQL script.

### Step 4: Import the Dataset

Import `sales_raw_500.csv` into the `sales_staging` table using the Import/Export option in pgAdmin 4.

### Step 5: Execute SQL Queries

Open `retail_sales_db.sql` in pgAdmin Query Tool and execute the appropriate SQL statements.

**Important:** The supplied SQL script begins by dropping and recreating `sales_staging`. If you have already imported the CSV through pgAdmin, comment out the initial `DROP TABLE` and `CREATE TABLE` statements before running the remaining queries. The `\copy` command is a psql command and is not executed through pgAdmin Query Tool.

### Step 6: Explore the Results

Execute the analytical queries and explore the results of the business questions and the three analytical views.

---

## 💡 Key Learnings

Through this project, I gained practical experience in:

- Working with PostgreSQL databases.
- Cleaning and preparing raw datasets using SQL.
- Identifying and handling duplicate records.
- Working with missing values.
- Writing complex SQL queries using CTEs and window functions.
- Performing business-focused sales and profitability analysis.
- Creating reusable SQL views for reporting.

---

## 🚀 Conclusion

This project demonstrates how PostgreSQL can be used to transform raw retail sales data into structured and meaningful business insights.

By performing data cleaning, transformation, and exploratory analysis, I developed a better understanding of how SQL supports real-world data analysis and business decision-making.

---

## 👨‍💻 Author

**PRACHI SACHDEVA**

