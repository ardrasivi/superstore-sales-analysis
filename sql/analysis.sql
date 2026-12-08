-- Superstore analysis (SQLite). Table: orders

-- 1. Overall KPIs
SELECT ROUND(SUM(sales),0) AS total_sales,
       ROUND(SUM(profit),0) AS total_profit,
       ROUND(SUM(profit)*100.0/SUM(sales),2) AS margin_pct,
       COUNT(DISTINCT order_id) AS orders
FROM orders;

-- 2. Top 10 products by profit
SELECT product_name, ROUND(SUM(sales),0) AS sales, ROUND(SUM(profit),0) AS profit
FROM orders GROUP BY product_name ORDER BY profit DESC LIMIT 10;

-- 3. Loss-making sub-categories
SELECT category, sub_category, ROUND(SUM(profit),0) AS profit
FROM orders GROUP BY category, sub_category
HAVING SUM(profit) < 0 ORDER BY profit;

-- 4. Margin by region and category
SELECT region, category,
       ROUND(SUM(profit)*100.0/SUM(sales),2) AS margin_pct
FROM orders GROUP BY region, category ORDER BY margin_pct;

-- 5. Impact of discounts on profit
SELECT CASE WHEN discount = 0 THEN '0%'
            WHEN discount <= 0.2 THEN '1-20%'
            WHEN discount <= 0.4 THEN '21-40%'
            ELSE '40%+' END AS discount_band,
       COUNT(*) AS line_items,
       ROUND(SUM(profit),0) AS profit,
       ROUND(SUM(profit)*100.0/SUM(sales),2) AS margin_pct
FROM orders GROUP BY discount_band ORDER BY MIN(discount);

-- 6. Month-over-month sales growth
WITH monthly AS (
  SELECT strftime('%Y-%m', order_date) AS month, SUM(sales) AS sales
  FROM orders GROUP BY month)
SELECT month, ROUND(sales,0) AS sales,
       ROUND((sales - LAG(sales) OVER (ORDER BY month))*100.0
             / LAG(sales) OVER (ORDER BY month),1) AS mom_growth_pct
FROM monthly;

-- 7. Seasonality: average sales by calendar month
SELECT strftime('%m', order_date) AS month_num, ROUND(AVG(sales),2) AS avg_sales,
       ROUND(SUM(sales),0) AS total_sales
FROM orders GROUP BY month_num ORDER BY month_num;

-- 8. Top 10 customers by revenue
SELECT customer_id, ROUND(SUM(sales),0) AS revenue, ROUND(SUM(profit),0) AS profit
FROM orders GROUP BY customer_id ORDER BY revenue DESC LIMIT 10;

-- 9. Top product in each category (window function)
SELECT * FROM (
  SELECT category, product_name, ROUND(SUM(profit),0) AS profit,
         RANK() OVER (PARTITION BY category ORDER BY SUM(profit) DESC) AS rnk
  FROM orders GROUP BY category, product_name)
WHERE rnk = 1;

-- 10. Year-over-year sales by region
SELECT region, strftime('%Y', order_date) AS year, ROUND(SUM(sales),0) AS sales
FROM orders GROUP BY region, year ORDER BY region, year;
