**Swiggy_SQL_ETL_Analytics_Project**

“End-to-end SQL project analyzing Swiggy food delivery data using data cleaning, star schema modeling, ETL, KPIs, and business insights including cloud kitchen opportunities, high-risk restaurants, premium customers, and underperforming cuisines.”

**Project Summary**

This SQL project analyzes Swiggy-like food delivery data to generate insights on city demand, restaurant performance, cuisines, and customer behavior.

Key Work Includes:

Data validation & cleaning

Star schema modeling (5 dimension tables + 1 fact table)

ETL pipeline using SQL joins

KPI development

Business problem analysis

**Data Modeling
**
Designed a complete Star Schema consisting of:

Dimensions: dim_date, dim_location, dim_restaurant, dim_category, dim_dish

Fact Table: fact_swiggy_orders

**KPIs & Analysis**

Total Orders & Revenue

Average Ratings & Dish Price

Monthly / Quarterly / Yearly Trends

Top Cities, Restaurants, Categories, Dishes

Price Range Analysis

**Key Business Problems Solved**

1️⃣ Cloud Kitchen Opportunity

Identify cities where demand exceeds supply.

Demand–Supply Ratio = Total Orders ÷ Total Restaurants

Cuisine Gap Index = Cuisine Orders ÷ Restaurants Serving That Cuisine

2️⃣ High-Risk Restaurants (Low Rating × High Orders)

Find restaurants causing customer dissatisfaction.

Restaurant Risk Score = Order Count × (5 − Avg Rating)

3️⃣ Premium Customer Identification

Analyze high-value customer behavior.

Premium Order Share = Orders ≥ ₹300 ÷ Total Orders

High Premium Share = Orders ≥ ₹500 ÷ Total Orders

4️⃣ Underperforming Cuisine Analysis

Identify weak cuisines for strategy improvement.

Cuisine Performance Score (CPS) = (Order Count × Avg Rating) ÷ Restaurant Supply

**Tech Stack** : MySQL, SQL Joins, CTEs, Aggregations, Window Functions

Dimensional Modeling (Star Schema)

**Final Outcome**

A fully developed SQL analytics project demonstrating real-world business insight generation, data modeling, ETL capability, and analytical thinking — ideal for Data Analyst, Business Analyst, and BI Analyst roles.
