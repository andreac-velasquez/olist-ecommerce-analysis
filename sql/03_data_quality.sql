-- =====================================================
-- OLIST E-COMMERCE ANALYSIS
-- 03. DATA QUALITY
-- =====================================================
-- Validation of missing dates, chronological consistency,
-- and referential integrity between tables

USE olist_ecommerce;

-- =====================================================
-- 01. MISSING DELIVERY TIMESTAMPS
-- =====================================================

-- 1. Count orders without a recorded customer delivery date
SELECT COUNT(order_id) AS orders_without_delivery_date
FROM olist_orders
WHERE order_delivered_customer_date IS NULL;

-- 2. Distribution of missing delivery dates by order status
SELECT 
	COUNT(order_id) AS orders_without_delivery_date, 
    order_status
FROM olist_orders
WHERE order_delivered_customer_date IS NULL
GROUP BY order_status
ORDER BY orders_without_delivery_date DESC;

-- 3. Identify delivered orders without a recorded delivery date
SELECT 
	order_id, 
	order_status, 
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM olist_orders
WHERE order_status = 'delivered' 
	AND order_delivered_customer_date IS NULL;
    
-- =====================================================
-- 02. INCONSISTENT DELIVERY CHRONOLOGY
-- =====================================================

-- 4. Count orders where customer delivery was recorded
-- before carrier handoff
SELECT COUNT(order_id) AS inconsistent_orders
FROM olist_orders
WHERE order_delivered_customer_date < order_delivered_carrier_date; 

-- 5. Examine orders with inconsistent delivery timestamps
SELECT 
	order_id, 
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM olist_orders
WHERE order_delivered_customer_date < order_delivered_carrier_date; 

-- 6. Calculate the time difference in hours
-- between inconsistent delivery timestamps
SELECT 
	order_id, 
    order_delivered_carrier_date,
    order_delivered_customer_date,
    TIMESTAMPDIFF(
		HOUR, 
		order_delivered_customer_date, 
        order_delivered_carrier_date
	) AS difference_hours
FROM olist_orders
WHERE order_delivered_customer_date < order_delivered_carrier_date
ORDER BY difference_hours DESC; 

-- =====================================================
-- 03. ORDERS & ORDER ITEMS INTEGRITY
-- =====================================================

-- 7. Identify orders without associated order items
SELECT 
	o.order_id
FROM olist_orders o
LEFT JOIN olist_order_items oi
	ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

-- 8. Count orders without associated order items
SELECT 
	COUNT(*) AS orders_without_items
FROM olist_orders o
LEFT JOIN olist_order_items oi
	ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

-- 9. Distribution of orders without items by order status
SELECT 
	o.order_status,
    COUNT(*) AS orders_without_items
FROM olist_orders o
LEFT JOIN olist_order_items oi
	ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;

-- 10. Check for order items without a matching order
-- in the Orders table
SELECT 
	COUNT(*) AS items_without_orders
FROM olist_order_items oi					
LEFT JOIN olist_orders o
	ON oi.order_id = o.order_id 
WHERE o.order_id IS NULL;

-- =====================================================
-- 04. ORDERS & CUSTOMERS INTEGRITY
-- =====================================================

-- 11. Identify orders without a matching customer
SELECT 
	COUNT(*) AS orders_without_customer
FROM olist_orders o				
LEFT JOIN olist_customers c
	ON o.customer_id = c.customer_id 
WHERE c.customer_id IS NULL;

-- 12. Identify customer records without a matching order
SELECT 
	COUNT(*) AS customers_without_orders
FROM olist_customers c				
LEFT JOIN olist_orders o
	ON c.customer_id = o.customer_id 
WHERE o.customer_id IS NULL;

