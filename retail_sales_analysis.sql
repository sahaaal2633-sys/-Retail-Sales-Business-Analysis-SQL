
/*
========================================================
PROJECT: Retail Sales & Business Performance Analysis
DATABASE: MySQL 8.0
DATASET: 125,751 retail transaction records

OBJECTIVES:
1. Analyse overall business performance.
2. Calculate sales, costs, profit and profit margin.
3. Evaluate product division and category performance.
4. Analyse monthly sales trends and growth.
5. Compare store performance.
6. Analyse sales types and suppliers.
7. Investigate product returns.
8. Identify top-selling and most profitable products.
========================================================
*/

USE retail_sales_analysis;


-- ======================================================
-- 1. OVERALL BUSINESS PERFORMANCE
-- ======================================================

SELECT
    SUM(sales_amount) AS total_sales,
    SUM(cogs) AS total_cogs,
    SUM(profit) AS total_profit,
    SUM(qty_sold) AS total_quantity_sold,
    COUNT(*) AS total_records
FROM retail_sales;


-- ======================================================
-- 2. OVERALL PROFIT MARGIN
-- ======================================================

SELECT
    SUM(profit) AS total_profit,
    SUM(sales_amount) AS total_sales,
    ROUND(
        SUM(profit) / NULLIF(SUM(sales_amount), 0) * 100,
        2
    ) AS profit_margin_percentage
FROM retail_sales;


-- ======================================================
-- 3. SALES AND PROFIT BY PRODUCT DIVISION
-- ======================================================

SELECT
    product_division,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        SUM(profit) / NULLIF(SUM(sales_amount), 0) * 100,
        2
    ) AS profit_margin_percentage
FROM retail_sales
GROUP BY product_division
ORDER BY total_sales DESC;


-- ======================================================
-- 4. MONTHLY SALES TREND
-- ======================================================

SELECT
    DATE_FORMAT(transaction_month, '%b-%Y') AS sales_month,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM retail_sales
GROUP BY transaction_month
ORDER BY transaction_month;


-- ======================================================
-- 5. STORE PERFORMANCE ANALYSIS
-- ======================================================

SELECT
    store,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(*) AS total_records
FROM retail_sales
GROUP BY store
ORDER BY total_sales DESC;


-- ======================================================
-- 6. PRODUCT CATEGORY PERFORMANCE
-- ======================================================

SELECT
    product_category,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(qty_sold) AS total_quantity
FROM retail_sales
GROUP BY product_category
ORDER BY total_sales DESC;


-- ======================================================
-- 7. SALES TYPE ANALYSIS
-- ======================================================

SELECT
    sales_type,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(*) AS total_records,
    ROUND(
        SUM(profit) / NULLIF(SUM(sales_amount), 0) * 100,
        2
    ) AS profit_margin_percentage
FROM retail_sales
GROUP BY sales_type
ORDER BY total_sales DESC;


-- ======================================================
-- 8. RETURN ANALYSIS
-- ======================================================

SELECT
    return_status,
    COUNT(*) AS total_records,
    SUM(qty_sold) AS total_quantity,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM retail_sales
GROUP BY return_status;


-- ======================================================
-- 9. OVERALL RETURN RATE
-- ======================================================

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN is_return = 1 THEN 1 ELSE 0 END)
        AS returned_records,
    ROUND(
        SUM(CASE WHEN is_return = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS return_rate_percentage
FROM retail_sales;


-- ======================================================
-- 10. RETURN RATE BY PRODUCT DIVISION
-- ======================================================

SELECT
    product_division,
    COUNT(*) AS total_records,
    SUM(CASE WHEN is_return = 1 THEN 1 ELSE 0 END)
        AS returned_records,
    ROUND(
        SUM(CASE WHEN is_return = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS return_rate_percentage
FROM retail_sales
GROUP BY product_division
ORDER BY return_rate_percentage DESC;


-- ======================================================
-- 11. TOP 10 SUPPLIERS BY SALES
-- ======================================================

SELECT
    supplier,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(*) AS total_records
FROM retail_sales
GROUP BY supplier
ORDER BY total_sales DESC
LIMIT 10;


-- ======================================================
-- 12. SALES CHANNEL ANALYSIS
-- ======================================================

SELECT
    sales_channel,
    COUNT(*) AS total_records,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM retail_sales
GROUP BY sales_channel;


-- ======================================================
-- 13. TOP 10 BEST-SELLING PRODUCTS
-- ======================================================

SELECT
    product_no,
    product_description,
    SUM(qty_sold) AS total_quantity_sold,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM retail_sales
WHERE is_return = 0
GROUP BY product_no, product_description
ORDER BY total_quantity_sold DESC
LIMIT 10;


-- ======================================================
-- 14. TOP 10 MOST PROFITABLE PRODUCTS
-- ======================================================

SELECT
    product_no,
    product_description,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(qty_sold) AS total_quantity_sold
FROM retail_sales
WHERE is_return = 0
GROUP BY product_no, product_description
ORDER BY total_profit DESC
LIMIT 10;


-- ======================================================
-- 15. TOP 10 STORES BY PROFIT MARGIN
-- ======================================================

SELECT
    store,
    ROUND(SUM(sales_amount), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        SUM(profit) / NULLIF(SUM(sales_amount), 0) * 100,
        2
    ) AS profit_margin_percentage
FROM retail_sales
GROUP BY store
HAVING SUM(sales_amount) > 0
ORDER BY profit_margin_percentage DESC
LIMIT 10;


-- ======================================================
-- 16. MONTH-OVER-MONTH SALES GROWTH
-- ======================================================

WITH monthly_sales AS (
    SELECT
        transaction_month,
        SUM(sales_amount) AS total_sales
    FROM retail_sales
    GROUP BY transaction_month
),
sales_growth AS (
    SELECT
        transaction_month,
        total_sales,
        LAG(total_sales) OVER (
            ORDER BY transaction_month
        ) AS previous_month_sales
    FROM monthly_sales
)
SELECT
    DATE_FORMAT(transaction_month, '%b-%Y') AS sales_month,
    ROUND(total_sales, 2) AS current_month_sales,
    ROUND(previous_month_sales, 2) AS previous_month_sales,
    ROUND(
        (total_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0) * 100,
        2
    ) AS growth_percentage
FROM sales_growth
ORDER BY transaction_month;

