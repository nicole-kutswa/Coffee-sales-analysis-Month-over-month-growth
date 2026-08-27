use sales_analysis;
DESCRIBE coffee_shop_sales;

WITH MonthlySales AS (
    SELECT 
        store,
        DATE_FORMAT(date, '%Y-%m-01') AS sales_month,
        DATE_FORMAT(date, '%M') AS month,
        SUM(sales) AS total_sales
    FROM coffee_shop_sales
    GROUP BY store, DATE_FORMAT(date, '%Y-%m-01'), DATE_FORMAT(date, '%M')
),
SalesWithLag AS (
    SELECT 
        store,
        month,
        sales_month,
        total_sales,
        LAG(total_sales, 1) OVER (
            PARTITION BY store 
            ORDER BY sales_month
        ) AS previous_month_sales
    FROM MonthlySales
)
SELECT 
    store,
    month,
    ROUND(total_sales - previous_month_sales, 2) AS `Sales vs last month`
FROM SalesWithLag
WHERE previous_month_sales IS NOT NULL
ORDER BY store, sales_month;