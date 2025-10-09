SELECT *
FROM sales.petroleum.fuel ;

SELECT *
FROM sales.petroleum.logistics ;
//WHERE delivery_status = 'Delivered' ;




SELECT *
FROM sales.petroleum.sales ;

SELECT COUNT (PRODUCT_TYPE)
FROM sales.petroleum.sales ;

SELECT DISTINCT (PRODUCT_TYPE)
FROM sales.petroleum.sales ;

SELECT PRODUCT_TYPE , MAX ( volume_sold_liters * unit_price ) AS highest_revenue 
FROM sales.petroleum.sales
GROUP BY PRODUCT_TYPE;


SELECT AVG(volume_sold_liters) AS avg_liters, customer_type
FROM sales.petroleum.sales
GROUP BY customer_type;

SELECT REGION , AVG(closing_stock_liters) AS average_stock
FROM sales.petroleum.fuel  -- or your low threshold
GROUP BY REGION
ORDER BY average_stock ;

-- Question 5--
-- The tricky part was the formular to fetermine success rate
-- Successs rate = (Number of Successful Outcomes / Total Number of Outcomes) * 100. 
SELECT  REGION , 100.0 * COUNT(
CASE
      WHEN delivery_status = 'Delivered' 
      THEN 1 END) / COUNT(*) AS success_rate 
FROM sales.petroleum.logistics
GROUP BY region ;


SELECT region , MAX(delivery_cost) As Expensive_routes
FROM sales.petroleum.logistics 
GROUP by region 
order by Expensive_routes DESC;


SELECT region, product_type, SUM(delivery_cost) AS total_delivery_cost
FROM  sales.petroleum.logistics
GROUP BY region, product_type
ORDER BY total_delivery_cost DESC;
//LIMIT 10;


SELECT SUM(opening_stock_liters + received_stock_liters - closing_stock_liters) AS total_discrepancy
FROM sales.petroleum.fuel;


SELECT DATE_TRUNC('month', date) AS month, SUM(delivery_cost) AS total_cost
FROM sales.petroleum.logistics
GROUP BY month
ORDER BY month;


SELECT region, SUM(delivery_cost) AS total_cost
FROM sales.petroleum.logistics
GROUP BY region
ORDER BY total_cost DESC;


SELECT AVG(delivery_cost / delivery_volume_liters) AS avg_cost_per_liter
FROM sales.petroleum.logistics;

 -0.148 → weak negative correlation


 
SELECT sales_channel, SUM(volume_sold_liters) AS total_volume
FROM sales.petroleum.sales
GROUP BY sales_channel
ORDER BY total_volume DESC;

SELECT s.product_type, AVG((s.unit_price * s.volume_sold_liters - l.delivery_cost) / (s.unit_price * s.volume_sold_liters)) AS profit_margin
FROM sales.petroleum.sales s
JOIN sales.petroleum.logistics l
ON s.region = l.region AND s.product_type = l.product_type AND s.date = l.date
GROUP BY s.product_type;


    
SELECT customer_type, COUNT(*) AS transactions, SUM(volume_sold_liters) AS total_volume, AVG(volume_sold_liters) AS avg_volume
FROM sales.petroleum.sales
GROUP BY customer_type;


SELECT region, AVG(unit_price) AS avg_unit_price
FROM sales.petroleum.sales
GROUP BY region;


SELECT truck_id, COUNT(*) AS delivery_count, AVG(delivery_volume_liters) AS avg_volume
FROM sales.petroleum.logistics
GROUP BY truck_id
ORDER BY delivery_count DESC
LIMIT 10;


WITH monthly_sales AS (
    SELECT region,
        DATE_TRUNC('month', date) AS month,
        SUM(volume_sold_liters) AS total_volume
    FROM sales.petroleum.sales
    GROUP BY region, month
),
ranked_sales AS (
    SELECT 
        region, month, total_volume,
        RANK() OVER (PARTITION BY region ORDER BY month ASC) AS month_rank_asc,
        RANK() OVER (PARTITION BY region ORDER BY month DESC) AS month_rank_desc
    FROM monthly_sales
),
first_last AS (
    SELECT 
        region,
        MAX(CASE WHEN month_rank_asc = 1 THEN total_volume END) AS first_month_volume,
        MAX(CASE WHEN month_rank_desc = 1 THEN total_volume END) AS last_month_volume
    FROM ranked_sales
    GROUP BY region
)
SELECT 
    region,
    first_month_volume,
    last_month_volume,
    CASE 
        WHEN last_month_volume < first_month_volume THEN 'Declining'
        ELSE 'Stable or Growing'
    END AS trend
FROM first_last;


WITH delivery_costs AS (
    SELECT region,SUM(delivery_cost) AS total_delivery_cost
    FROM sales.petroleum.logistics
    GROUP BY region
),
sales_revenue AS (
    SELECT region,SUM(unit_price * volume_sold_liters) AS total_revenue
    FROM sales.petroleum.sales
    GROUP BY region
)
SELECT d.region,d.total_delivery_cost,s.total_revenue,
    ROUND(d.total_delivery_cost / s.total_revenue, 4) AS cost_to_revenue_ratio
FROM delivery_costs d
JOIN sales_revenue s ON d.region = s.region;



SELECT
    CASE 
        WHEN MONTH(date) IN (12, 1, 2) THEN 'Summer'
        WHEN MONTH(date) IN (3, 4, 5) THEN 'Autumn'
        WHEN MONTH(date) IN (6, 7, 8) THEN 'Winter'
        WHEN MONTH(date) IN (9, 10, 11) THEN 'Spring'
    END AS season,
    SUM(volume_sold_liters) AS total_demand
FROM sales.petroleum.sales
GROUP BY season
ORDER BY total_demand DESC;



SELECT customer_type, SUM(volume_sold_liters) AS total_volume
FROM sales.petroleum.sales
GROUP BY customer_type
ORDER BY total_volume DESC
LIMIT 5;






