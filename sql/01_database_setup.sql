-- =====================================================
-- OLIST E-COMMERCE ANALYSIS
-- 01. DATABASE SETUP
-- =====================================================
-- Database creation and CSV data import
-- Tables: Orders, Customers, and Order Items

-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS olist_ecommerce;

USE olist_ecommerce; 

-- Check and enable local CSV file imports
SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = ON;

-- 2. Create the Orders table
CREATE TABLE IF NOT EXISTS olist_orders (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_id VARCHAR(32),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);

-- 3. Import records from the CSV file
-- Replace the example file paths with the actual CSV locations
-- Convert empty date fields to NULL during import
LOAD DATA LOCAL INFILE 'C:/path/to/olist_orders_dataset.csv' 
INTO TABLE olist_orders -- Specifies the destination table
FIELDS TERMINATED BY ',' -- Uses commas as field separators
OPTIONALLY ENCLOSED BY '"' -- Allows fields enclosed in double quotes
LINES TERMINATED BY '\n' -- Identifies CSV line breaks
IGNORE 1 LINES -- Skips the CSV header row

(
    order_id,
    customer_id,
    order_status,
    @purchase_date,
    @approved_date,
    @carrier_date,
    @customer_date,
    @estimated_date
)
SET
    order_purchase_timestamp = NULLIF(@purchase_date, ''),
    order_approved_at = NULLIF(@approved_date, ''), 
    order_delivered_carrier_date = NULLIF(@carrier_date, ''), 
    order_delivered_customer_date = NULLIF(@customer_date, ''), 
    order_estimated_delivery_date = NULLIF(@estimated_date, ''); 
    
-- 4. Create the Customers table
CREATE TABLE IF NOT EXISTS olist_customers (
    customer_id VARCHAR(32) PRIMARY KEY,
    customer_unique_id VARCHAR(32),
    customer_zip_code_prefix VARCHAR(5),
    customer_city VARCHAR(100),
    customer_state VARCHAR(2)
);   

-- 5. Import records from the CSV file
LOAD DATA LOCAL INFILE 'C:/path/to/olist_customers_dataset.csv'
INTO TABLE olist_customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);

-- 6. Create the Order Items table
CREATE TABLE IF NOT EXISTS olist_order_items (
    order_id VARCHAR(32),
    order_item_id int,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
	freight_value DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

-- 7. Import records from the CSV file
LOAD DATA LOCAL INFILE 'C:/path/to/olist_order_items_dataset.csv'
INTO TABLE olist_order_items
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    @shipping_limit,
    price,
    freight_value
)
SET
    shipping_limit_date = NULLIF(@shipping_limit, '');

-- 8. Verify the number of imported records
SELECT 'olist_orders' AS table_name, COUNT(*) AS total_rows
FROM olist_orders

UNION ALL

SELECT 'olist_customers', COUNT(*)
FROM olist_customers

UNION ALL

SELECT 'olist_order_items', COUNT(*)
FROM olist_order_items;


