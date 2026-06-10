-- =====================================================
-- Superstore SQL Analysis Project
-- PostgreSQL
-- =====================================================

-- Query 1: Preview Dataset
SELECT * FROM orders
LIMIT 10;

-- Query 2: Total Orders
SELECT COUNT(*) AS total_orders
FROM orders;

-- Query 3: Unique Customers, Categories, Regions
SELECT COUNT(DISTINCT customer_id) AS unique_customers,
       COUNT(DISTINCT category) AS unique_categories,
       COUNT(DISTINCT region) AS unique_regions
FROM orders;

-- Query 4: Top Sales Orders in West Region
SELECT order_id, customer_name, region, sales
FROM orders
WHERE region = 'West'
ORDER BY sales DESC
LIMIT 10;

-- Query 5: Category-wise Sales Analysis
SELECT category,
       COUNT(*) AS total_orders,
       ROUND(SUM(sales)::numeric, 2) AS total_sales,
       ROUND(AVG(sales)::numeric, 2) AS avg_sales
FROM orders
GROUP BY category
ORDER BY total_sales DESC;

-- Query 6: Regional Sales Above Threshold
SELECT region,
       ROUND(SUM(sales)::numeric, 2) AS total_sales
FROM orders
GROUP BY region
HAVING SUM(sales) > 100000
ORDER BY total_sales DESC;

-- Query 7: Sales Categorization
SELECT order_id,
       customer_name,
       sales,
       CASE
           WHEN sales >= 1000 THEN 'High Value'
           WHEN sales >= 500 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS sales_category
FROM orders
ORDER BY sales DESC
LIMIT 20;

-- Query 8: Orders Above Average Sales
SELECT order_id, customer_name, sales
FROM orders
WHERE sales > (
    SELECT AVG(sales) FROM orders
)
ORDER BY sales DESC
LIMIT 10;

-- Query 9: Region Sales Contribution
WITH region_sales AS (
    SELECT region,
           ROUND(SUM(sales)::numeric, 2) AS total_sales,
           COUNT(*) AS total_orders
    FROM orders
    GROUP BY region
)
SELECT region,
       total_sales,
       total_orders,
       ROUND((total_sales / SUM(total_sales) OVER()) * 100, 2) AS sales_percentage
FROM region_sales
ORDER BY total_sales DESC;

-- Query 10: Customer Ranking by Region
SELECT customer_name,
       region,
       ROUND(SUM(sales)::numeric, 2) AS total_sales,
       RANK() OVER(PARTITION BY region ORDER BY SUM(sales) DESC) AS rank_in_region
FROM orders
GROUP BY customer_name, region
ORDER BY region, rank_in_region
LIMIT 20;

-- Query 11: Top Products by Category
WITH ranked_products AS (
    SELECT product_name,
           category,
           ROUND(SUM(sales)::numeric, 2) AS total_sales,
           ROW_NUMBER() OVER(PARTITION BY category ORDER BY SUM(sales) DESC) AS rn
    FROM orders
    GROUP BY product_name, category
)
SELECT product_name, category, total_sales, rn
FROM ranked_products
WHERE rn <= 3
ORDER BY category, rn;

-- Query 12: Year-over-Year Sales Growth
WITH yearly_sales AS (
    SELECT EXTRACT(YEAR FROM order_date) AS year,
           ROUND(SUM(sales)::numeric, 2) AS total_sales
    FROM orders
    GROUP BY EXTRACT(YEAR FROM order_date)
)
SELECT year,
       total_sales,
       LAG(total_sales) OVER(ORDER BY year) AS previous_year_sales,
       ROUND(((total_sales - LAG(total_sales) OVER(ORDER BY year)) /
              LAG(total_sales) OVER(ORDER BY year) * 100)::numeric, 2) AS growth_percentage
FROM yearly_sales
ORDER BY year;

-- Query 13: Delivery Time Analysis
SELECT order_id,
       customer_name,
       order_date,
       ship_date,
       (ship_date - order_date) AS delivery_days,
       ship_mode
FROM orders
ORDER BY delivery_days DESC
LIMIT 10;

-- Query 14: String Functions on Customer Names
SELECT customer_name,
       UPPER(customer_name) AS name_upper,
       LOWER(customer_name) AS name_lower,
       LENGTH(customer_name) AS name_length,
       SPLIT_PART(customer_name, ' ', 1) AS first_name,
       SPLIT_PART(customer_name, ' ', 2) AS last_name
FROM orders
LIMIT 10;

-- Query 15: Customer Spending Summary
WITH customer_summary AS (
    SELECT customer_id,
           customer_name,
           segment,
           COUNT(DISTINCT order_id) AS total_orders,
           ROUND(SUM(sales)::numeric, 2) AS total_spent
    FROM orders
    GROUP BY customer_id, customer_name, segment
)
SELECT c.customer_name,
       c.segment,
       c.total_orders,
       c.total_spent,
       o.region
FROM customer_summary c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_name, c.segment, c.total_orders, c.total_spent, o.region
ORDER BY c.total_spent DESC
LIMIT 10;

-- Query 16: Repeat Customer Orders
SELECT DISTINCT o1.customer_name,
       o1.order_id AS first_order,
       o2.order_id AS second_order,
       o1.order_date AS first_order_date,
       o2.order_date AS second_order_date
FROM orders o1
JOIN orders o2 ON o1.customer_id = o2.customer_id
               AND o1.order_id < o2.order_id
ORDER BY o1.customer_name
LIMIT 10;

-- Query 17: Create Top Customers View
CREATE VIEW top_customers AS
SELECT customer_name,
       segment,
       region,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales)::numeric, 2) AS total_sales
FROM orders
GROUP BY customer_name, segment, region
ORDER BY total_sales DESC;

SELECT * FROM top_customers LIMIT 10;

-- Query 18: Monthly Sales Trend
SELECT EXTRACT(YEAR FROM order_date) AS year,
       EXTRACT(MONTH FROM order_date) AS month,
       TO_CHAR(order_date, 'Mon-YYYY') AS month_name,
       ROUND(SUM(sales)::numeric, 2) AS monthly_sales,
       COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY EXTRACT(YEAR FROM order_date),
         EXTRACT(MONTH FROM order_date),
         TO_CHAR(order_date, 'Mon-YYYY')
ORDER BY year, month;

-- Query 19: Segment Performance Analysis
SELECT segment,
       COUNT(DISTINCT customer_id) AS total_customers,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales)::numeric, 2) AS total_sales,
       ROUND(AVG(sales)::numeric, 2) AS avg_order_value,
       ROUND((SUM(sales) / (SELECT SUM(sales) FROM orders) * 100)::numeric, 2) AS revenue_share_percent
FROM orders
GROUP BY segment
ORDER BY total_sales DESC;

-- Query 20: Overall Business Summary
WITH summary AS (
    SELECT
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS total_customers,
        COUNT(DISTINCT product_id) AS total_products,
        ROUND(SUM(sales)::numeric, 2) AS total_revenue,
        ROUND(AVG(sales)::numeric, 2) AS avg_order_value,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date
    FROM orders
)
SELECT * FROM summary;
