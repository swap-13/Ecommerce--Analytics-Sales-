-- SECTION 1: BASIC EXPLORATION
-- Purpose: Understand the data before writing complex queries

-- Q1: What order statuses exist and how many orders per status?
-- Simple terms: Is the order delivered, cancelled, in transit?
SELECT 
     order_status,
	 COUNT(*) as Total_orders,
	 ROUND(COUNT(*)* 100.0 / SUM(COUNT(*)) OVER (),2) AS percentage
FROM orders
GROUP BY 1
ORDER BY 2 DESC;

-- Q2: What payment methods do customers use?
-- Simple terms: Credit card, boleto (Brazil's bank slip), voucher?
SELECT 
     payment_type,
	 COUNT(*) AS Total_Transactions,
	 ROUND(SUM(payment_value),2) AS Total_revenue,
	 ROUND(AVG(payment_value),2) AS avg_transaction_revenue
FROM order_payments
GROUP BY 1
ORDER BY 3 DESC;

-- Q3: Which states have the most customers?
-- Simple terms: Where in Brazil are most buyers from?
SELECT 
      customer_state,
	  COUNT(*) AS Total_customers
FROM customers
GROUP BY 1
ORDER BY 2 DESC 
LIMIT 10;


-- Q4: Top 10 product categories by number of orders
-- Simple terms: What do people buy the most?

SELECT
      ct.product_category_name_english AS category,
	  COUNT(oi.order_id) AS Total_orders
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN category_translation ct ON p.product_category_name=ct.product_category_name
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10;


 -- SECTION 2: CTE QUERIES (Common Table Expressions)
-- Simple terms: CTEs are like named temporary results you

-- Q1: Monthly Revenue Trend with Growth %
-- Simple terms: How much money did the store make each month?
-- Did it grow or shrink compared to the previous month?

WITH monthly_revenue AS (
    SELECT 
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        COUNT(DISTINCT o.order_id)                       AS total_orders,
        ROUND(SUM(oi.price), 2)                          AS revenue,
        ROUND(SUM(oi.freight_value), 2)                  AS freight_collected
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
)
SELECT 
    month,
    total_orders,
    revenue,
    freight_collected,
    LAG(revenue) OVER (ORDER BY month)  AS prev_month_revenue,  --lag is used for returning previous row value here previous month revenue is returned 
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month))   -- we are calculating growth pct by cr-pr/pr*100 for m-m gwowth 
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100
    , 2)                                AS revenue_growth_pct
FROM monthly_revenue
ORDER BY month;

-- Q2: Delivery Performance — On Time vs Late
-- Simple terms: Did the product arrive before or after the
-- estimated delivery date? How many days early or late?

WITH delivery_analysis AS (
    SELECT 
        order_id,
        order_purchase_timestamp,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        EXTRACT(DAY FROM 
            order_delivered_customer_date - order_purchase_timestamp
        )                                                       AS actual_delivery_days,
        EXTRACT(DAY FROM 
            order_estimated_delivery_date - order_purchase_timestamp
        )                                                       AS promised_delivery_days,
        CASE 
            WHEN order_delivered_customer_date <= order_estimated_delivery_date 
            THEN 'On Time'
            ELSE 'Late'
        END                                                     AS delivery_status
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT 
    delivery_status,
    COUNT(*)                            AS total_orders,
    ROUND(AVG(actual_delivery_days), 1) AS avg_delivery_days,
    ROUND(AVG(promised_delivery_days - actual_delivery_days), 1) AS avg_days_early_or_late,
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS percentage
FROM delivery_analysis
GROUP BY delivery_status;


-- Q3: Top Sellers by Revenue with their avg review score
-- Simple terms: Which sellers earned the most money?
-- And do their customers rate them well?

WITH seller_revenue AS(
     SELECT 
	       oi.seller_id,
		   COUNT(DISTINCT oi.order_id) AS total_orders,
		   ROUND(SUM(oi.price),2) AS total_revenue,
		   ROUND(AVG(r.review_score),2) AS avg_review_score
	FROM order_items oi 
	LEFT JOIN order_reviews r ON oi.order_id =r.order_id
	GROUP BY 1
)
SELECT 
     sr.seller_id,
	 s.seller_state,
	 sr.total_orders,
	 sr.total_revenue,
	 sr.avg_review_score,
	 RANK() OVER(ORDER BY sr.total_revenue DESC) AS revenue_rank
FROM seller_revenue sr
JOIN sellers s ON sr.seller_id= s.seller_id
ORDER BY 4 DESC
LIMIT 20;


-- Q4: Customer Repeat Purchase Analysis
-- Simple terms: How many customers bought more than once?
-- Loyal customers vs one-time buyers.

WITH customers_orders AS (
       SELECT
	         c.customer_unique_id,
			 COUNT(DISTINCT o.order_id) AS total_orders,
			 ROUND(SUM(oi.price),2) AS total_spent,
			 MIN(o.order_purchase_timestamp) AS first_purchase,
			 MAX(o.order_purchase_timestamp) AS last_purchase
	   FROM orders o
	   JOIN customers c ON o.customer_id= c.customer_id
	   JOIN order_items oi ON o.order_id=oi.order_id
	   WHERE o.order_status = 'delivered'
	   GROUP BY 1
)
SELECT 
      CASE 
	      WHEN total_orders =1 THEN '1- Time Buyers'
		  WHEN total_orders =2 THEN '2- Time Buyers'
		  WHEN total_orders >=3 THEN '3+ Loyal Customers'
	  END                       AS    customer_segment,
	  COUNT(*)                  AS    total_customers,
	  ROUND(AVG(total_spent),2) AS    avg_spend_per_customer
FROM customers_orders
GROUP BY customer_segment
ORDER BY customer_segment
	  

-- SECTION 3: WINDOW FUNCTIONS
-- Simple terms: Window functions let you calculate things
-- like running totals, rankings, and comparisons across rows
-- WITHOUT collapsing the data (unlike GROUP BY).


-- Q1: Running Total of Revenue by Month
-- Simple terms: What is the total revenue earned from the
-- very start up to each month? (Cumulative sum)

SELECT 
      DATE_TRUNC('month',o.order_purchase_timestamp) AS month,
	  ROUND(SUM(oi.price),2) AS monthy_revenue,
	  ROUND(SUM(SUM(oi.price)) OVER(ORDER BY DATE_TRUNC('month',o.order_purchase_timestamp)),2) AS cummlative_revenue
FROM orders o
JOIN order_items oi ON o.order_id=oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_TRUNC('month',o.order_purchase_timestamp)
ORDER BY 1;
	  
-- Q2: Rank product categories by revenue within each state
-- Simple terms: In each state of Brazil, which product
-- category earns the most money? Rank them 1, 2, 3...

SELECT 
      s.seller_state,
	  ct.product_category_name_english AS category,
	  ROUND(SUM(oi.price),2) AS revenue,
	  RANK()  OVER(PARTITION BY s.seller_state ORDER BY SUM(oi.price) DESC) AS rank_in_state
FROM order_items oi
JOIN sellers s ON oi.seller_id=s.seller_id
JOIN products p ON oi.product_id=p.product_id
JOIN category_translation ct ON p.product_category_name=ct.product_category_name
GROUP BY 1,2
ORDER BY 1,3 


-- Q3: Review Score Distribution with Running % 
-- Simple terms: What % of reviews are 1 star, 2 star etc?
-- And what is the cumulative % as scores go up?

SELECT 
    review_score,
    COUNT(*)                                                   AS total_reviews,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)        AS percentage,
    ROUND(SUM(COUNT(*)) OVER (ORDER BY review_score) * 100.0 
          / SUM(COUNT(*)) OVER (), 2)                          AS cumulative_percentage
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

-- Q4: Top 3 best-selling products per category
-- Simple terms: Inside each product category, which 3
-- specific products sell the most? (like a leaderboard per category)

WITH product_sales AS (
         SELECT 
		       ct.product_category_name_english AS category,
			   oi.product_id ,
			   COUNT(*) AS times_ordered,
			   ROUND(SUM(oi.price),2) AS total_revenue
		  FROM order_items oi 
		  JOIN products p ON oi.product_id=p.product_id
		  JOIN category_translation ct ON p.product_category_name=ct.product_category_name
		  GROUP BY 1 , 2
),
ranked AS(
      SELECT *,
	        ROW_NUMBER() OVER(PARTITION BY category ORDER BY total_revenue DESC) AS rank_in_category
	  FROM product_sales
)
SELECT category,product_id,times_ordered,total_revenue,rank_in_category
FROM ranked 
WHERE rank_in_category <=3
ORDER BY category, rank_in_category;



-- SECTION 4: CTAS — CREATE TABLE AS SELECT
-- Simple terms: CTAS creates a brand new permanent table
-- from the result of a SELECT query.
-- These summary tables will be exported as CSVs and loaded
-- into Tableau to build dashboards.

-- 4A: Monthly Sales Summary → feeds Tableau Line Chart
DROP TABLE IF EXISTS sales_monthly_summary;
CREATE TABLE sales_monthly_summary AS 
SELECT 
      DATE_TRUNC('month',o.order_purchase_timestamp) AS month,
	  COUNT(DISTINCT o.order_id) AS total_orders,
	  COUNT(DISTINCT o.customer_id) AS unique_customers,
	  ROUND(SUM(oi.price),2) AS revenue,
	  ROUND(SUM(oi.freight_value),2) AS freight_revenue,
	  ROUND(AVG(oi.price),2) AS avg_order_value 
FROM orders o 
JOIN order_items oi ON o.order_id = oi.order_id 
WHERE o.order_status = 'delivered'
GROUP BY DATE_TRUNC('month',o.order_purchase_timestamp)
ORDER BY month; 

SELECT * FROM sales_monthly_summary;


-- 4B: Category Revenue Summary → feeds Tableau Bar Chart
DROP TABLE IF EXISTS category_revenue_summary;
CREATE TABLE category_revenue_summary AS 
SELECT 
      ct.product_category_name_english AS category,
	  COUNT(DISTINCT oi.order_id) AS total_orders,
	  COUNT(DISTINCT oi.product_id) AS unique_products,
	  ROUND(SUM(oi.price),2) AS total_revenue,
	  ROUND(AVG(oi.price),2) AS avg_revenue,
	  ROUND(AVG(r.review_score),2) AS avg_review_score
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN category_translation ct ON p.product_category_name=ct.product_category_name
LEFT JOIN order_reviews r ON oi.order_id = r.order_id
GROUP BY 1
ORDER BY 2 DESC ;

SELECT * FROM category_revenue_summary;

-- 4C: State Performance Summary → feeds Tableau Brazil Map
DROP TABLE state_performance_summary;
CREATE TABLE state_performance_summary AS
SELECT 
      c.customer_state AS state,
	  COUNT(DISTINCT o.order_id) AS total_orders,
	  COUNT(DISTINCT c.customer_id) AS unique_customers,
	  ROUND(SUM(oi.price),2) AS revenue,
	  ROUND(AVG(EXTRACT(DAY FROM o.order_delivered_customer_date - o.order_purchase_timestamp)),1) AS avg_delivery_days
FROM orders o 
JOIN customers c ON o.customer_id=c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL 
GROUP BY state
ORDER BY revenue DESC ;

SELECT * FROM state_performance_summary;


-- 4D: Customer RFM Table → feeds Python for clustering
-- R = Recency (how recently did they buy?)
-- F = Frequency (how many times did they buy?)
-- M = Monetary (how much did they spend total?)

DROP TABLE IF EXISTS customer_rfm;
CREATE TABLE customer_rfm AS
WITH rfm_base AS
(
  SELECT 
        c.customer_unique_id,
		MAX(o.order_purchase_timestamp) AS last_purchase,
		COUNT(DISTINCT o.order_id) AS frequency,
		ROUND(SUM(oi.price),2) AS monetary
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id 
  JOIN order_items oi ON o.order_id= oi.order_id 
  WHERE order_status = 'delivered'
  GROUP BY 1 
)
SELECT 
     customer_unique_id,
	 last_purchase,
	 EXTRACT(DAY FROM((SELECT MAX(order_purchase_timestamp)FROM orders) - last_purchase)) AS recency_days,
	 frequency,
	 monetary
FROM rfm_base;

SELECT* FROM customer_rfm LIMIT 10;


-- - SECTION 5: EXPORT SUMMARY TABLES TO CSV FOR TABLEAU
-- Run each of these in pgAdmin Query Tool
-- Replace the path with your actual folder path

COPY sales_monthly_summary 
TO 'D:\MySql\E Commerce Customer Behaviour and Sales Analytics\sales_monthly_summary.csv' 
DELIMITER ',' CSV HEADER;
 
-- Export 2: Category revenue  
COPY category_revenue_summary 
TO 'D:\MySql\E Commerce Customer Behaviour and Sales Analytics\category_revenue_summary.csv' 
DELIMITER ',' CSV HEADER;
 
-- Export 3: State performance
COPY state_performance_summary 
TO 'D:\MySql\E Commerce Customer Behaviour and Sales Analytics\state_performance_summary.csv' 
DELIMITER ',' CSV HEADER;
 
-- Export 4: RFM table (for Python)
COPY customer_rfm 
TO 'D:\MySql\E Commerce Customer Behaviour and Sales Analytics\customer_rfm.csv' 
DELIMITER ',' CSV HEADER;
 
-- NOTE: Change 'C:/olist_project/tableau_data/' to wherever
-- your project folder is on your computer.
-- Create the folder first, then run these COPY commands.
      



