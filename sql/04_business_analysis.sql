-- =====================================================
-- OLIST E-COMMERCE ANALYSIS
-- 04. BUSINESS ANALYSIS
-- =====================================================
-- Analysis of commercial, geographic, temporal,
-- and logistics performance of Olist orders

USE olist_ecommerce;

-- =====================================================
-- 01. SALES PERFORMANCE
-- =====================================================

-- 1. Total Item Value
-- Total value of recorded items, excluding freight costs
SELECT 
SUM(price) AS total_item_value
FROM olist_order_items;

-- 2. Delivered Order Item Value
-- Total item value associated with delivered orders,
-- excluding freight costs
SELECT 
	SUM(oi.price) AS delivered_item_value
FROM olist_orders o
INNER JOIN olist_order_items oi	
	ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

-- 3. Total Delivered Orders
-- Total number of orders classified as delivered
-- Includes delivered orders with missing delivery timestamps
SELECT
    COUNT(order_id) AS total_delivered_orders
FROM olist_orders
WHERE order_status = 'delivered';

-- 4. Average Order Value (AOV)
-- Average merchandise value per delivered order,
-- excluding freight costs
SELECT ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM olist_orders o
INNER JOIN olist_order_items oi	
	ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- =====================================================
-- 02. GEOGRAPHIC & TEMPORAL ANALYSIS
-- =====================================================

-- 5. Sales Performance by State
-- Total merchandise value, order volume, and AOV by customer state
SELECT 
	ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov, 
    COUNT(DISTINCT o.order_id) AS total_orders,
	c.customer_state,
    SUM(oi.price) AS total_item_value
FROM olist_order_items oi	
INNER JOIN olist_orders o
	ON oi.order_id = o.order_id 
INNER JOIN olist_customers c
	ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_item_value DESC;

-- 6. Monthly Sales Performance
-- Monthly trends in delivered orders, merchandise value, and AOV
-- Grouped by purchase year and month
SELECT 
	YEAR(o.order_purchase_timestamp) AS year,
	MONTH(o.order_purchase_timestamp) AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
	SUM(oi.price) AS total_item_value,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM olist_order_items oi	
INNER JOIN olist_orders o
	ON oi.order_id = o.order_id 
WHERE o.order_status = 'delivered'
GROUP BY year, month
ORDER BY year ASC, month ASC;


-- =====================================================
-- 03. LOGISTICS & DELIVERY PERFORMANCE
-- =====================================================

-- 7. Late Delivery Rate
-- Percentage of delivered orders arriving after the estimated date
-- Includes delivered orders with available actual and estimated dates
-- Deliveries completed on the estimated date are considered on time
SELECT 
	COUNT(order_id) AS total_deliveries,
	COUNT(
		CASE 
			WHEN DATE(order_delivered_customer_date) > 
				 DATE(order_estimated_delivery_date) 
            THEN order_id 
		END
	) AS late_deliveries,
	ROUND(
		COUNT(
			CASE 
				WHEN DATE(order_delivered_customer_date) > 
					 DATE(order_estimated_delivery_date) 
                     THEN order_id 
			END
		) / COUNT(order_id) * 100, 2
	) AS late_delivery_rate
FROM olist_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

-- 8. Average Delivery Time
-- Average time elapsed from purchase to customer delivery
SELECT 
	ROUND(
		AVG(
			TIMESTAMPDIFF(
				MINUTE, 
                order_purchase_timestamp, 
                order_delivered_customer_date)
            ) / 1440, 2
		) AS avg_delivery_days
FROM olist_orders
WHERE order_status = 'delivered'
    AND order_purchase_timestamp IS NOT NULL
    AND order_delivered_customer_date IS NOT NULL;

-- 9. Delivery Time Breakdown
-- Average delivery time broken down by logistics stage
-- Includes only orders with all three required timestamps
-- and chronologically consistent delivery records
SELECT 
	ROUND(
		AVG(
			TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_delivered_customer_date)
            ) / 1440, 2
		) AS avg_delivery_days,
     ROUND(
		AVG(
			TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_delivered_carrier_date)
            ) / 1440, 2
		) AS avg_purchase_to_carrier,  
        ROUND(
		AVG(
			TIMESTAMPDIFF(MINUTE, order_delivered_carrier_date, order_delivered_customer_date)
            ) / 1440, 2
		) AS avg_carrier_to_customer 
FROM olist_orders
WHERE order_status = 'delivered'
    AND order_purchase_timestamp IS NOT NULL
    AND order_delivered_carrier_date IS NOT NULL
    AND order_delivered_customer_date IS NOT NULL
    AND order_delivered_carrier_date <= order_delivered_customer_date
    AND order_purchase_timestamp <= order_delivered_carrier_date;

-- 10. Late Delivery Rate by State
-- Percentage of late deliveries by customer state
-- Includes delivered orders with available delivery dates
SELECT 
	COUNT(o.order_id) AS total_deliveries,
    COUNT(
		CASE 
			WHEN DATE(o.order_delivered_customer_date) > 
				 DATE(o.order_estimated_delivery_date) 
            THEN o.order_id 
		END
	) AS late_deliveries,
    ROUND(
		COUNT(
			CASE 
				WHEN DATE(o.order_delivered_customer_date) > 
					 DATE(o.order_estimated_delivery_date) 
                     THEN o.order_id 
			END
		) / COUNT(o.order_id) * 100, 2
	) AS late_delivery_rate,
    c.customer_state AS state
FROM olist_orders o
INNER JOIN olist_customers c
	ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_delivery_rate DESC;

-- 11. Regional Delivery Performance Analysis
-- Comparison of actual delivery times, estimated delivery windows,
-- and late delivery rates by customer state
-- Excludes records with missing dates or dates preceding purchase
SELECT 
	c.customer_state AS state,
    COUNT(o.order_id) AS total_deliveries,
    ROUND(
		AVG(
			TIMESTAMPDIFF(MINUTE, o.order_purchase_timestamp, o.order_delivered_customer_date)
            ) / 1440, 2
		) AS avg_delivery_days,
	ROUND(
		AVG(
			TIMESTAMPDIFF(MINUTE, o.order_purchase_timestamp, o.order_estimated_delivery_date)
            ) / 1440, 2
		) AS avg_estimated_delivery_days,
	ROUND(
		COUNT(
			CASE 
				WHEN DATE(o.order_delivered_customer_date) > 
					 DATE(o.order_estimated_delivery_date) 
                     THEN o.order_id 
			END
		) / COUNT(o.order_id) * 100, 2
	) AS late_delivery_rate
FROM olist_orders o
INNER JOIN olist_customers c 
	ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
	AND o.order_purchase_timestamp IS NOT NULL
    AND o.order_delivered_customer_date IS NOT NULL 
    AND o.order_estimated_delivery_date IS NOT NULL
    AND o.order_purchase_timestamp <= o.order_delivered_customer_date
    AND o.order_purchase_timestamp <= o.order_estimated_delivery_date
GROUP BY c.customer_state
ORDER BY late_delivery_rate DESC; 

-- 12. Average Days Late by State
-- Comparison of delay frequency and severity by customer state
-- Delivery totals and rates include all eligible delivered orders
-- Average days late includes only orders delivered after the estimated date
SELECT 
	c.customer_state AS state, 
    COUNT(o.order_id) AS total_deliveries,
    	COUNT(
		CASE 
			WHEN DATE(o.order_delivered_customer_date) > 
				 DATE(o.order_estimated_delivery_date) 
            THEN o.order_id 
		END
	) AS late_deliveries,
	ROUND(
		COUNT(
			CASE 
				WHEN DATE(o.order_delivered_customer_date) > 
					 DATE(o.order_estimated_delivery_date) 
                     THEN o.order_id
			END
		) / COUNT(o.order_id) * 100, 2
	) AS late_delivery_rate,
    ROUND(
		AVG(
			CASE 
			WHEN DATE(o.order_delivered_customer_date) > 
				 DATE(o.order_estimated_delivery_date) 
            THEN 
            DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date)
            END
			), 2) AS avg_days_late
FROM olist_orders o
INNER JOIN olist_customers c 
	ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
	AND o.order_delivered_customer_date IS NOT NULL 
    AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_days_late DESC;

-- 13. Average Days Late
-- Average delay duration for orders delivered after the estimated date
-- Includes only late deliveries with available delivery timestamps
SELECT 
	ROUND(
		AVG(
			DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date)
			), 2) AS avg_days_late
FROM olist_orders
WHERE order_status = 'delivered'
	AND order_delivered_customer_date IS NOT NULL 
    AND order_estimated_delivery_date IS NOT NULL
    AND  DATE(order_delivered_customer_date) > 
		DATE(order_estimated_delivery_date);
