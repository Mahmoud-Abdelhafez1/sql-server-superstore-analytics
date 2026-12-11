# Central Superstore Analytics: SQL Server Star Schema & Python Dashboard

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL%20%26%20Star%20Schema-CC2927.svg)
![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)
![pyodbc](https://img.shields.io/badge/pyodbc-SQL%20to%20Pandas-150458.svg)
![Matplotlib](https://img.shields.io/badge/Matplotlib%20%26%20Seaborn-Dashboard-orange.svg)

**Interactive Case Study:** [View on Portfolio Website](https://mahmoud-abdelhafez1.github.io/mahmoud-portfolio/projects/sql-server-superstore.html)

---

## 1. Project Overview
An end-to-end **SQL Server (T-SQL) & Python** analytics project built on the **Central US Superstore** retail dataset (`2,323` order line items across `1,175` distinct orders). The project designs a normalized **Star Schema** (`central_superstore`), loads raw CSV data via a staging table and ETL `INSERT` pipeline, executes analytical T-SQL queries (aggregations, CTEs, and window functions), and connects Python (`pyodbc` + `pandas`) to SQL Server to generate an executive visual dashboard.

## 2. Business Problem
Flat transactional CSV exports make it difficult to run fast, consistent multi-dimensional reporting across customers, products, geography, shipping modes, and calendar hierarchies. Management needs a structured relational data warehouse to track sales, profitability, discounting impact, and regional/segment performance.

## 3. Project Objectives
1. Design and implement a **Star Schema** in SQL Server (`Customer`, `Product`, `Location`, `order_date`, `ShipMode` dimensions + `Sales` fact table).
2. Build a reproducible staging-to-star-schema ETL script (`import_sales` → dimension & fact tables).
3. Answer key business questions using T-SQL joins, `GROUP BY` aggregations, and CTEs.
4. Connect Python (`pyodbc`) directly to SQL Server to visualize KPIs and trends in an executive dashboard.

## 4. Dataset Description
- **File:** `data/Central_Superstore.csv` (`2,323` order line items, `1,175` unique orders)
- **Star Schema Tables:**
  - `Sales` (Fact): `Sales_key`, `Order_id`, `Row_id`, `Sales`, `Quantity`, `Discount`, `Profit`, and foreign keys to all dimensions
  - `Customer` (Dim): `Customer_key`, `Customer_id`, `customer_name`, `segment`
  - `Product` (Dim): `Product_key`, `Product_id`, `Product_name`, `Category`, `Sub_category`
  - `Location` (Dim): `Location_key`, `City`, `PostCode`, `Region`, `Country`, `State`
  - `order_date` (Dim): `Date_key`, `Full_date`, `Order_Day`, `Order_Month`, `Order_Year`, `Order_Quarter`
  - `ShipMode` (Dim): `ShipMode_key`, `Ship_mode`

## 5. Tools & Technologies
- **Database:** Microsoft SQL Server / SSMS (T-SQL, DDL, Constraints, `BULK INSERT`, CTEs)
- **Data Modeling:** Draw.io (`docs/erd_star_schema.drawio`)
- **Python:** `pyodbc`, `pandas`, `matplotlib`, `seaborn`
- **Documentation:** Jupyter Notebook & PDF Report (`docs/Central_Superstore_SQL_Report.pdf`)

## 6. Data Cleaning & Preparation
- Created `import_sales` staging table and loaded `Central_Superstore.csv` via `BULK INSERT`.
- Deduplicated dimension entities (`SELECT DISTINCT` for `Customer`, `Location`, `ShipMode`; grouped `Product_ID` for `Product`; `UNION` of `order_date` and `ship_date` for `order_date`).
- Populated `Sales` fact table by joining `import_sales` against all 5 dimension tables (`2,323` rows verified across every dimension join).

## 7. Analysis Process
- **SQL Analytics (`sql/superstore_star_schema_and_analysis.sql`):**
  - Executive KPIs (total sales, profit, quantity, orders, profit margin)
  - Revenue & profit breakdowns by `Category`, `Sub_category`, `Region`, `State`, `Segment`, and `Ship_mode`
  - Temporal trends by `Order_Year`, `Order_Month`, and `Order_Quarter`
  - Discount-tier profitability analysis (`Discount_level`) and top-10 customer/product rankings using CTEs
- **Python Dashboard (`notebooks/create_dashboard.ipynb`):**
  - Connected to `.\SQLEXPRESS` (`central_superstore`) via `pyodbc` and rendered 10+ analytical charts and an executive overview dashboard.

## 8. Key Findings
From the `central_superstore` SQL Server database (`1,175` orders / `2,323` line items):
- **Total Sales:** **`$501,239.75`**
- **Total Profit:** **`$39,706.20`**
- **Overall Profit Margin:** **`7.92%`**
- **Total Units Sold:** **`8,780`**

## 9. Business Recommendations
- **Control High Discount Tiers:** Review deep discount brackets (`Profit by Discount value`) where discounting erodes net profit margin.
- **Focus on High-Margin Categories & Top States:** Prioritize inventory and marketing in top-performing states and sub-categories while auditing unprofitable product lines.
- **Optimize Shipping Mix:** Align fulfillment SLAs with the dominant `Ship_mode` segments to balance delivery cost and customer satisfaction.

## 10. Schema & Dashboard Preview

### Star Schema ERD
![Star Schema ERD](images/erd_star_schema.png)

### SSMS Database Diagram
![SSMS Database Diagram](images/ssms_database_diagram.png)

### Executive Dashboard Overview
![Dashboard Overview](images/dashboard_overview.png)

### Detailed Breakdown Charts
| Category & Sub-Category | Trends & Seasonality |
|---|---|
| ![Sales by Category](images/sales_by_category.png) | ![Yearly Trend](images/yearly_sales_profit_trend.png) |
| ![Top 10 Sub-Categories](images/top_10_sub_categories.png) | ![Sales by Quarter](images/sales_by_quarter.png) |

## 11. Project Structure
```text
sql-server-superstore-analytics/
├── data/
│   └── Central_Superstore.csv
├── docs/
│   ├── Central_Superstore_SQL_Report.pdf
│   └── erd_star_schema.drawio
├── images/
│   ├── dashboard_overview.png
│   ├── erd_star_schema.png
│   ├── ssms_database_diagram.png
│   └── ... (10 analytical chart PNGs)
├── notebooks/
│   └── create_dashboard.ipynb
├── sql/
│   └── superstore_star_schema_and_analysis.sql
├── requirements.txt
├── .gitignore
└── README.md
```

## 12. How to Run the Project
1. Clone the repository:
   ```bash
   git clone https://github.com/Mahmoud-Abdelhafez1/sql-server-superstore-analytics.git
   cd sql-server-superstore-analytics
   ```
2. Open `sql/superstore_star_schema_and_analysis.sql` in **SQL Server Management Studio (SSMS)**, update the `BULK INSERT` path to your local `data/Central_Superstore.csv`, and execute the DDL/ETL sections.
3. Install Python dependencies and run `notebooks/create_dashboard.ipynb` (update `server=.\SQLEXPRESS` if your SQL Server instance name differs):
   ```bash
   pip install -r requirements.txt
   ```

## 13. Data Sources & Acknowledgments
- Central US Superstore retail dataset (`Central_Superstore.csv`), built as part of DEPI SQL Server Data Analytics training.
