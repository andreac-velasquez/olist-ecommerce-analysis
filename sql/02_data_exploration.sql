-- =====================================================
-- OLIST E-COMMERCE ANALYSIS
-- 02. DATA EXPLORATION
-- =====================================================
-- Initial exploration of orders, customers, and order items
-- Additional investigation of potential outliers

USE olist_ecommerce;

-- 1. Total Orders
-- Total number of recorded orders
SELECT COUNT(*) AS total_orders
FROM olist_orders;

-- 2. Order Status Distribution
-- Distribution of orders by order status
SELECT 
	COUNT(order_id) AS orders, 
    order_status 
FROM olist_orders
GROUP BY order_status
ORDER BY orders DESC;

-- 3. Unique Customers
-- Total number of unique customers
SELECT
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM olist_customers;

-- 4. Order Items Overview
-- Total number of order items and distinct associated orders
SELECT
    COUNT(*) AS total_order_items,
    COUNT(DISTINCT order_id) AS orders_with_items
FROM olist_order_items;

-- 5. Investigation: Extreme Delivery Delays in Amapá (AP)
-- Individual examination of late deliveries recorded in AP
-- Investigation of potential outliers in delivery delay duration
SELECT
    o.order_id,
    o.order_purchase_timestamp,
    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,
    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    ) AS days_late
FROM olist_orders o
INNER JOIN olist_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_state = 'AP'
    AND o.order_status = 'delivered'
    AND DATE(o.order_delivered_customer_date) >
        DATE(o.order_estimated_delivery_date)
ORDER BY days_late DESC;