SELECT customer_id,
       ROUND(SUM(sales),0) AS revenue,
       ROUND(SUM(profit),0) AS profit
FROM orders
GROUP BY customer_id
ORDER BY revenue DESC
LIMIT 10;