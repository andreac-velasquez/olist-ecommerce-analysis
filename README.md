# olist-ecommerce-analysis
SQL and Power BI analysis of Brazilian e-commerce sales and logistics performance.

# Olist E-Commerce Analysis

## Project Overview

This project analyzes the Brazilian E-Commerce Public Dataset by Olist to evaluate sales performance, customer purchasing patterns, and delivery efficiency.

Using MySQL, the analysis explores order records, identifies data quality issues, and calculates business and logistics KPIs to uncover regional performance differences and potential operational improvement opportunities.

## Objectives

- Evaluate sales performance across Brazilian states and over time.
- Measure order value and purchasing activity.
- Assess delivery efficiency and on-time performance.
- Identify regional differences in delivery delays.
- Investigate data quality issues that may affect reporting accuracy.

## Tools & Technologies

- **MySQL:** Data import, validation, exploration, and business analysis.
- **SQL:** Joins, aggregations, conditional expressions, date functions, and data quality checks.
- **Power BI:** Planned dashboard development and data visualization.

## Dataset

**Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The analysis uses three tables:

| Table | Records | Description |
|---|---:|---|
| olist_orders | 99,441 | Order details, statuses, and delivery timestamps |
| olist_customers | 99,441 | Customer identifiers and geographic information |
| olist_order_items | 112,650 | Product-level order items, prices, and freight values |

Sales calculations use item prices, excluding freight charges. Geographic analysis is based on the customer's state.

## Key Performance Indicators

| KPI | Result |
|---|---:|
| Total Delivered Merchandise Value | R$13,221,498.11 |
| Total Delivered Orders | 96,478 |
| Average Order Value (AOV) | R$137.04 |
| Late Delivery Rate | 6.77% |
| Average Delivery Time | 12.56 days |
| Average Purchase-to-Carrier Time | 3.23 days |
| Average Carrier-to-Customer Time | 9.33 days |
| Average Days Late | 10.62 days |

**Methodology notes:**
- Delivered merchandise value and AOV exclude freight charges.
- AOV is calculated using delivered orders with associated order items.
- An order is classified as late when its actual delivery calendar date exceeds its estimated delivery date.
- Delivery time breakdown metrics use records with complete and chronologically consistent timestamps.
- Average days late is calculated only for late deliveries.

## Key Findings

### 1. Geographic Sales Performance

São Paulo (SP) generated the highest delivered merchandise value, contributing approximately R$5.07 million.

Paraíba (PB) recorded the highest AOV at R$217.77, although its order volume was substantially lower than São Paulo's.

### 2. Delivery Performance Varies by State

The overall late delivery rate was 6.77%, but regional performance differed considerably.

Alagoas (AL) recorded a late delivery rate of 21.41%, while Rio de Janeiro (RJ) reached 12.11% across a much larger order volume.

These differences suggest that both delay frequency and affected order volume should be considered when prioritizing operational improvements.

### 3. Carrier-to-Customer Transit Accounts for Most Delivery Time

For orders with complete and consistent logistics timestamps, average delivery time was 12.57 days.

Approximately 9.33 days were spent between carrier handoff and customer delivery, compared with 3.23 days between purchase and carrier handoff.

This suggests that the carrier-to-customer stage represents the largest share of the measured delivery timeline.

### 4. Delivery Speed and On-Time Performance Are Different Measures

Some states exhibited relatively long delivery times but low late delivery rates.

This highlights the importance of evaluating actual delivery duration alongside estimated delivery windows when comparing regional logistics performance.

### 5. Data Quality Issues Require Attention

The analysis identified:

- 2,965 orders without recorded customer delivery timestamps.
- 8 orders marked as delivered despite missing customer delivery dates.
- 23 orders with chronologically inconsistent carrier and customer delivery timestamps.
- 775 orders without associated order items.

These findings demonstrate the importance of validating data completeness and consistency before calculating business KPIs.

## Repository Structure

```text
olist-ecommerce-analysis/
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_data_exploration.sql
│   ├── 03_data_quality.sql
│   └── 04_business_analysis.sql
└── README.md
```

### SQL Scripts

**01_database_setup.sql**  
Creates the database and imports the Orders, Customers, and Order Items CSV files.

**02_data_exploration.sql**  
Explores order volumes, order statuses, unique customers, and potential delivery outliers.

**03_data_quality.sql**  
Evaluates missing timestamps, chronological inconsistencies, and referential integrity.

**04_business_analysis.sql**  
Calculates sales and logistics KPIs, including regional and temporal performance metrics.

## How to Reproduce the Analysis

1. Download the Olist dataset from the source linked above.
2. Install MySQL and a compatible SQL client, such as MySQL Workbench.
3. Open `sql/01_database_setup.sql`.
4. Replace the example CSV paths with the corresponding local file locations.
5. Enable local file imports in the MySQL server and client connection as needed.
6. Execute the setup script to create and populate the database.
7. Run the remaining SQL scripts in numerical order.

**Note:** The import script is intended for initial database setup. Running the imports repeatedly against populated tables may result in duplicate-key errors.

## Next Steps

- Develop an interactive Power BI dashboard.
- Visualize sales trends, regional performance, and delivery efficiency.
- Add dashboard screenshots and documentation to this repository.
