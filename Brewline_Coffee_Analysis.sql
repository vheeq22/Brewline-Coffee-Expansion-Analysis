-- Data Quality Checks
USE brewline_coffee;

-- City Tables
SELECT * FROM city;
SELECT COUNT(*) AS total_city_records
FROM city;

-- Duplicate?
SELECT
    city_id,
    COUNT(*) AS occurrences
FROM city
GROUP BY city_id
HAVING COUNT(*) > 1;

-- Check for Missing Values
SELECT
    SUM(city_id IS NULL) AS missing_city_id,
    SUM(city_name IS NULL) AS missing_city_name,
    SUM(population IS NULL) AS missing_population,
    SUM(estimated_rent IS NULL) AS missing_estimated_rent,
    SUM(city_rank IS NULL) AS missing_city_rank
FROM city;

-- Customers Table
SELECT * FROM customers
LIMIT 10;
SELECT COUNT(*) AS total_customers
FROM customers;

-- Duplicate?
SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Check for Missing Values
SELECT
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(customer_name IS NULL) AS missing_customer_name,
    SUM(city_id IS NULL) AS missing_city_id
FROM customers;

-- Customers with invalid city IDs
SELECT
    c.customer_id,
    c.customer_name,
    c.city_id
FROM customers c
LEFT JOIN city ci
    ON c.city_id = ci.city_id
WHERE ci.city_id IS NULL;

-- Products Table
SELECT * FROM products;
SELECT COUNT(*) AS total_products
FROM products;

-- Duplicate products?
SELECT
    product_id,
    COUNT(*) AS occurrences
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Check for Missing Values
SELECT
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(product_name IS NULL) AS missing_product_name,
    SUM(price IS NULL) AS missing_price
FROM products;

-- Products with invalid prices?
SELECT *
FROM products
WHERE price <= 0
   OR price IS NULL;
   
-- Sales Table
SELECT * FROM sales;
SELECT COUNT(*) AS total_sales_records
FROM sales;

-- Check Date Range
SELECT
    MIN(sale_date) AS first_sale_date,
    MAX(sale_date) AS last_sale_date
FROM sales;

-- Duplicate?
SELECT
    sale_id,
    COUNT(*) AS occurrences
FROM sales
GROUP BY sale_id
HAVING COUNT(*) > 1;

-- Check for Missing Values
SELECT
    SUM(sale_id IS NULL) AS missing_sale_id,
    SUM(sale_date IS NULL) AS missing_sale_date,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(total IS NULL) AS missing_total,
    SUM(rating IS NULL) AS missing_rating
FROM sales;

-- Sales with invalid customer IDs
SELECT
    s.sale_id,
    s.customer_id
FROM sales s
LEFT JOIN customers c
    ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Sales with invalid product IDs
SELECT
    s.sale_id,
    s.product_id
FROM sales s
LEFT JOIN products p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Count records in every table
SELECT 'city' AS table_name, COUNT(*) AS total_records
FROM city
UNION ALL
SELECT 'customers', COUNT(*)
FROM customers
UNION ALL
SELECT 'products', COUNT(*)
FROM products
UNION ALL
SELECT 'sales', COUNT(*)
FROM sales;

-- City Validation
SELECT *
FROM city
WHERE population <= 0
   OR estimated_rent <= 0
   OR city_rank <= 0;
   
-- Customer validation
SELECT *
FROM customers
WHERE TRIM(customer_name) = ''
   OR city_id <= 0;
   
-- Product validation
SELECT *
FROM products
WHERE TRIM(product_name) = ''
   OR price <= 0;

-- Sales amount validation
SELECT *
FROM sales
WHERE total <= 0;

-- Rating validation
SELECT *
FROM sales
WHERE rating NOT BETWEEN 1 AND 5;

-- Date validation
SELECT *
FROM sales
WHERE sale_date < '2023-01-01'
   OR sale_date > '2024-10-01';

-- EXPLORATORY DATA ANALYSIS

-- 1. How is Brewline Coffee performing overall in terms of revenue, sales volume, customer reach, and customer satisfaction?
SELECT
    ROUND(SUM(total), 2) AS total_revenue,
    COUNT(sale_id) AS total_sales,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(AVG(total), 2) AS average_sale_value,
    ROUND(AVG(rating), 2) AS average_rating
FROM sales;

-- 2. How has Brewline Coffee's revenue performed month over month, and are there noticeable growth or decline patterns over time?
SELECT
    YEAR(sale_date) AS sales_year,
    MONTH(sale_date) AS sales_month,
    MONTHNAME(sale_date) AS month_name,
    ROUND(SUM(total), 2) AS monthly_revenue,
    COUNT(sale_id) AS total_sales,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(AVG(total), 2) AS average_sale_value
FROM sales
GROUP BY
    YEAR(sale_date),
    MONTH(sale_date),
    MONTHNAME(sale_date)
ORDER BY
    sales_year,
    sales_month;

-- 3. By what percentage did Brewline's revenue increase or decrease from one month to the next, and when were the biggest changes recorded?
WITH monthly_sales AS (
    SELECT
        YEAR(sale_date) AS sales_year,
        MONTH(sale_date) AS sales_month,
        MONTHNAME(sale_date) AS month_name,
        SUM(total) AS monthly_revenue
    FROM sales
    GROUP BY
        YEAR(sale_date),
        MONTH(sale_date),
        MONTHNAME(sale_date)
),

monthly_comparison AS (
    SELECT
        sales_year,
        sales_month,
        month_name,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY sales_year, sales_month
        ) AS previous_month_revenue
    FROM monthly_sales
)

SELECT
    sales_year,
    month_name,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        monthly_revenue - previous_month_revenue,
        2
    ) AS revenue_difference,
    ROUND(
        (
            (monthly_revenue - previous_month_revenue)
            / previous_month_revenue
        ) * 100,
        2
    ) AS revenue_growth_percentage

FROM monthly_comparison
ORDER BY sales_year, sales_month;

-- 4. Are revenue changes driven primarily by changes in the number of transactions, the number of active customers, or the average amount customers spend per sale?
WITH monthly_activity AS (
    SELECT
        YEAR(sale_date) AS sales_year,
        MONTH(sale_date) AS sales_month,
        MONTHNAME(sale_date) AS month_name,
        COUNT(sale_id) AS total_sales,
        COUNT(DISTINCT customer_id) AS unique_customers,
        ROUND(AVG(total), 2) AS average_sale_value,
        ROUND(SUM(total), 2) AS monthly_revenue
    FROM sales
    GROUP BY
        YEAR(sale_date),
        MONTH(sale_date),
        MONTHNAME(sale_date)
),

activity_comparison AS (
    SELECT
        *,
        LAG(total_sales) OVER (
            ORDER BY sales_year, sales_month
        ) AS previous_month_sales,
        LAG(unique_customers) OVER (
            ORDER BY sales_year, sales_month
        ) AS previous_month_customers,
        LAG(average_sale_value) OVER (
            ORDER BY sales_year, sales_month
        ) AS previous_month_average_sale
    FROM monthly_activity
)

SELECT
    sales_year,
    month_name,
    total_sales,
    previous_month_sales,
    total_sales - previous_month_sales AS sales_difference,
    unique_customers,
    previous_month_customers,
    unique_customers - previous_month_customers AS customer_difference,
    average_sale_value,
    previous_month_average_sale

FROM activity_comparison
ORDER BY sales_year, sales_month;

-- 5. Which cities are contributing the most to Brewline's revenue, and which cities offer potential opportunities for business expansion?
SELECT
    ci.city_id,
    ci.city_name,
    ci.population,
    ci.estimated_rent,
    ci.city_rank,
    COUNT(s.sale_id) AS total_sales,
    COUNT(DISTINCT s.customer_id) AS unique_customers,
    ROUND(COALESCE(SUM(s.total), 0), 2) AS total_revenue,
    ROUND(AVG(s.total), 2) AS average_sale_value,
    ROUND(
        COALESCE(SUM(s.total), 0) /
        NULLIF(COUNT(DISTINCT s.customer_id), 0),
        2
    ) AS revenue_per_customer
FROM city ci
LEFT JOIN customers c
    ON ci.city_id = c.city_id
LEFT JOIN sales s
    ON c.customer_id = s.customer_id
GROUP BY
    ci.city_id,
    ci.city_name,
    ci.population,
    ci.estimated_rent,
    ci.city_rank
ORDER BY total_revenue DESC;

-- 5.2. Which cities have the strongest customer presence relative to their population, and which large markets appear underserved?
SELECT
    ci.city_name,
    ci.population,
    COUNT(DISTINCT c.customer_id) AS unique_customers,
    COUNT(s.sale_id) AS total_sales,
    ROUND(SUM(s.total), 2) AS total_revenue,
    ROUND(
        COUNT(DISTINCT c.customer_id) /
        ci.population * 100000,
        2
    ) AS customers_per_100k_population,
    ROUND(
        SUM(s.total) /
        ci.population * 100000,
        2
    ) AS revenue_per_100k_population,
    ROUND(
        COUNT(s.sale_id) /
        NULLIF(COUNT(DISTINCT c.customer_id), 0),
        2
    ) AS sales_per_customer

FROM city ci
LEFT JOIN customers c
    ON ci.city_id = c.city_id
LEFT JOIN sales s
    ON c.customer_id = s.customer_id
GROUP BY
    ci.city_id,
    ci.city_name,
    ci.population
ORDER BY customers_per_100k_population DESC;

-- 5.3. Which cities combine attractive revenue performance with relatively lower estimated rent?
SELECT
    ci.city_name,
    ci.estimated_rent,
    ROUND(COALESCE(SUM(s.total), 0), 2) AS total_revenue,
    ROUND(
        COALESCE(SUM(s.total), 0) /
        NULLIF(ci.estimated_rent, 0),
        2
    ) AS revenue_to_rent_ratio,
    ROUND(
        COALESCE(SUM(s.total), 0) - ci.estimated_rent,
        2
    ) AS revenue_minus_rent
FROM city ci
LEFT JOIN customers c
    ON ci.city_id = c.city_id
LEFT JOIN sales s
    ON c.customer_id = s.customer_id
GROUP BY
    ci.city_id,
    ci.city_name,
    ci.estimated_rent
ORDER BY revenue_to_rent_ratio DESC;

-- 6. Product performance analysis
SELECT
    p.product_id,
    p.product_name,
    p.price,
    COUNT(s.sale_id) AS total_sales,
    ROUND(SUM(s.total), 2) AS total_revenue,
    ROUND(AVG(s.total), 2) AS average_sale_value,
    ROUND(AVG(s.rating), 2) AS average_rating
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.price
ORDER BY total_revenue DESC;

-- 7. Customer purchasing behaviour
SELECT
    c.customer_id,
    c.customer_name,
    ci.city_name,
    COUNT(s.sale_id) AS total_purchases,
    ROUND(SUM(s.total), 2) AS total_spent,
    ROUND(AVG(s.total), 2) AS average_purchase_value,
    ROUND(AVG(s.rating), 2) AS average_rating
FROM customers c
JOIN sales s
    ON c.customer_id = s.customer_id
JOIN city ci
    ON c.city_id = ci.city_id
GROUP BY
    c.customer_id,
    c.customer_name,
    ci.city_name
ORDER BY total_spent DESC
LIMIT 10;

-- 8. Customer purchase frequency
SELECT
    purchase_frequency,
    COUNT(*) AS number_of_customers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(DISTINCT customer_id) FROM sales),
        2
    ) AS customer_percentage
FROM (
    SELECT
        customer_id,
        COUNT(sale_id) AS purchase_frequency
    FROM sales
    GROUP BY customer_id
) AS customer_purchases
GROUP BY purchase_frequency
ORDER BY purchase_frequency;

-- 9. Customer segmentation
WITH customer_summary AS (
    SELECT
        c.customer_id,
        COUNT(s.sale_id) AS total_purchases,
        SUM(s.total) AS total_spent
    FROM customers c
    JOIN sales s
        ON c.customer_id = s.customer_id
    GROUP BY c.customer_id
),

customer_segments AS (
    SELECT
        customer_id,
        total_purchases,
        total_spent,
        CASE
            WHEN total_purchases BETWEEN 3 AND 10
                THEN 'Occasional'
            WHEN total_purchases BETWEEN 11 AND 20
                THEN 'Regular'
            WHEN total_purchases BETWEEN 21 AND 30
                THEN 'Frequent'
            ELSE 'Very Frequent'
        END AS customer_segment
    FROM customer_summary
)

SELECT
    customer_segment,
    COUNT(customer_id) AS number_of_customers,
    SUM(total_purchases) AS total_purchases,
    ROUND(SUM(total_spent), 2) AS total_revenue,
    ROUND(AVG(total_spent), 2) AS average_customer_spend,
    ROUND(
        SUM(total_spent) * 100.0 /
        (SELECT SUM(total_spent) FROM customer_summary),
        2
    ) AS revenue_contribution_percentage
FROM customer_segments
GROUP BY customer_segment
ORDER BY
    CASE customer_segment
        WHEN 'Occasional' THEN 1
        WHEN 'Regular' THEN 2
        WHEN 'Frequent' THEN 3
        WHEN 'Very Frequent' THEN 4
    END;

-- 10. Revenue contribution by city and customer segment
WITH customer_summary AS (
    SELECT
        c.customer_id,
        c.city_id,
        COUNT(s.sale_id) AS total_purchases,
        SUM(s.total) AS total_spent
    FROM customers c
    JOIN sales s
        ON c.customer_id = s.customer_id
    GROUP BY
        c.customer_id,
        c.city_id
),

customer_segments AS (
    SELECT
        customer_id,
        city_id,
        total_purchases,
        total_spent,
        CASE
            WHEN total_purchases BETWEEN 3 AND 10
                THEN 'Occasional'
            WHEN total_purchases BETWEEN 11 AND 20
                THEN 'Regular'
            WHEN total_purchases BETWEEN 21 AND 30
                THEN 'Frequent'
            ELSE 'Very Frequent'
        END AS customer_segment
    FROM customer_summary
)

SELECT
    ci.city_name,
    cs.customer_segment,
    COUNT(cs.customer_id) AS number_of_customers,
    SUM(cs.total_purchases) AS total_purchases,
    ROUND(SUM(cs.total_spent), 2) AS total_revenue,
    ROUND(AVG(cs.total_spent), 2) AS average_customer_spend
FROM customer_segments cs
JOIN city ci
    ON cs.city_id = ci.city_id
GROUP BY
    ci.city_name,
    cs.customer_segment
ORDER BY
    ci.city_name,
    CASE cs.customer_segment
        WHEN 'Occasional' THEN 1
        WHEN 'Regular' THEN 2
        WHEN 'Frequent' THEN 3
        WHEN 'Very Frequent' THEN 4
    END;
    
    -- 11. Customer satisfaction by city
    SELECT
    ci.city_name,
    COUNT(s.sale_id) AS total_rated_transactions,
    ROUND(AVG(s.rating), 2) AS average_rating,
    SUM(CASE
        WHEN s.rating <= 3 THEN 1
        ELSE 0
    END) AS low_rated_transactions,
    ROUND(
        SUM(CASE
            WHEN s.rating <= 3 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(s.sale_id),
        2
    ) AS low_rating_percentage
FROM city ci
JOIN customers c
    ON ci.city_id = c.city_id
JOIN sales s
    ON c.customer_id = s.customer_id
GROUP BY
    ci.city_id,
    ci.city_name
ORDER BY average_rating DESC;

-- 12. Product satisfaction analysis
SELECT
    p.product_id,
    p.product_name,
    COUNT(s.sale_id) AS total_sales,
    ROUND(SUM(s.total), 2) AS total_revenue,
    ROUND(AVG(s.rating), 2) AS average_rating,
    SUM(
        CASE
            WHEN s.rating <= 3 THEN 1
            ELSE 0
        END
    ) AS low_rated_transactions,
    ROUND(
        SUM(
            CASE
                WHEN s.rating <= 3 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(s.sale_id),
        2
    ) AS low_rating_percentage
FROM products p
JOIN sales s
    ON p.product_id = s.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY average_rating ASC;

-- 13. Monthly customer acquisition and repeat activity
-- Are Brewline's monthly sales coming from newly purchasing customers or customers who have purchased before?
WITH first_purchase AS (
    SELECT
        customer_id,
        MIN(sale_date) AS first_purchase_date
    FROM sales
    GROUP BY customer_id
),
monthly_customers AS (
    SELECT
        YEAR(s.sale_date) AS sales_year,
        MONTH(s.sale_date) AS sales_month,
        MONTHNAME(s.sale_date) AS month_name,
        COUNT(DISTINCT s.customer_id) AS active_customers,
        COUNT(DISTINCT CASE
            WHEN DATE_FORMAT(s.sale_date, '%Y-%m') =
                 DATE_FORMAT(fp.first_purchase_date, '%Y-%m')
            THEN s.customer_id
        END) AS new_customers
    FROM sales s
    JOIN first_purchase fp
        ON s.customer_id = fp.customer_id
    GROUP BY
        YEAR(s.sale_date),
        MONTH(s.sale_date),
        MONTHNAME(s.sale_date)
)
SELECT
    sales_year,
    month_name,
    active_customers,
    new_customers,
    active_customers - new_customers AS returning_customers,
    ROUND(
        new_customers * 100.0 / active_customers,
        2
    ) AS new_customer_percentage
FROM monthly_customers
ORDER BY sales_year, sales_month;








