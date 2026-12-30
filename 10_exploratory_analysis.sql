/*
    Project : Olist Brazilian E-commerce
    File    : Exploratory Data Analysis (EDA)
    Database: OlistDB

    Tables:
    Customers, Products, Order_Reviews, Orders, Order_Items,
    Order_Payments, Sellers, Product_Category_Name_Translation

    Purpose:
    Explore overall sales performance, product categories,
    regional performance, payment methods, delivery performance,
    customer reviews, seller performance, and monthly sales trends.

    Notes:
    Revenue in this SQL analysis is calculated as SUM(price),
    excluding canceled and unavailable orders.
    It represents item sales value and excludes freight.
    Returns are NOT separately identified or deducted in these queries.
    Do not describe these results as net revenue or net of returns.
    This file does not currently include a discount analysis.
*/

USE OlistDB;
GO

/* One definition of a sale, used by all revenue queries */
CREATE OR ALTER VIEW dbo.vw_sales AS
SELECT
    oi.order_id, oi.order_item_id, oi.product_id, oi.seller_id,
    oi.price, oi.freight_value,
    o.customer_id, o.order_purchase_timestamp
FROM dbo.order_items oi
JOIN dbo.orders_cleaned o
    ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable');
GO

/* Headline figures */
SELECT
    SUM(price) AS Total_Revenue,
    SUM(freight_value) AS Total_Freight_Value,
    COUNT(DISTINCT order_id) AS Total_Orders,
    COUNT(*) AS Total_Order_Items,
    AVG(price) AS Average_Price
FROM dbo.vw_sales;

/* Monthly trend (first and last months of the data are partial) */
SELECT
    YEAR(order_purchase_timestamp) AS Year_Of_Purchase,
    MONTH(order_purchase_timestamp) AS Month_Of_Purchase,
    COUNT(DISTINCT order_id) AS Total_Orders,
    SUM(price) AS Total_Revenue,
    SUM(price) * 1.0 / COUNT(DISTINCT order_id) AS Average_Order_Value
FROM dbo.vw_sales
GROUP BY YEAR(order_purchase_timestamp), MONTH(order_purchase_timestamp)
ORDER BY Year_Of_Purchase, Month_Of_Purchase;

/* Product categories */
SELECT
    COALESCE(t.column2, p.product_category_name, 'Unknown') AS Category,
    COUNT(DISTINCT s.order_id) AS Total_Orders,
    SUM(s.price) AS Total_Revenue,
    SUM(s.price) * 1.0 / COUNT(DISTINCT s.order_id) AS Average_Order_Revenue
FROM dbo.vw_sales s
LEFT JOIN dbo.products p
    ON s.product_id = p.product_id
LEFT JOIN dbo.product_category_name_translation t
    ON p.product_category_name = t.column1
GROUP BY COALESCE(t.column2, p.product_category_name, 'Unknown')
ORDER BY Average_Order_Revenue DESC;

/* Payment methods */
SELECT payment_type AS Payment_Type,
COUNT(*) AS Total_Payments,
SUM(payment_value) As Total_Payment_Value,
AVG(payment_value) As Avg_Payment_Value
From order_payments op
Where Exists (Select 1 From orders_cleaned o
              Where o.order_id = op.order_id
              And o.order_status Not In ('canceled', 'unavailable'))
Group By payment_type
Order By Total_Payment_Value Desc;
  
/* Regional performance */
SELECT
    c.customer_state,
    COUNT(DISTINCT s.order_id) AS Total_Orders,
    SUM(s.price) AS Total_Revenue,
    SUM(s.price) * 1.0 / COUNT(DISTINCT s.order_id) AS Average_Order_Revenue
FROM dbo.vw_sales s
JOIN dbo.customers c
    ON c.customer_id = s.customer_id
GROUP BY c.customer_state
ORDER BY Total_Revenue DESC;

/* Order status */
With Status_Count As
(
Select  order_status,
Count(*) As Total_Orders
From orders_cleaned
group by order_status
)
Select order_status,
Total_Orders,
Cast(Total_Orders * 100.0 / 
SUM(Total_orders) OVER() As decimal(5,2)) AS Status_Percentage
From Status_Count;

/* Delivery performance (dates compared without time) */
With Delivery_Analysis As 
(
Select order_id,
Case When CAST(order_delivered_customer_date AS date) < CAST(order_estimated_delivery_date AS date) Then 'Delivered_Early'
When CAST(order_delivered_customer_date AS date) = CAST(order_estimated_delivery_date AS date) Then  'Delivered_ON_Time'
When CAST(order_delivered_customer_date AS date) > CAST(order_estimated_delivery_date AS date) Then  'Delivered_Late'
ELSE 'No_Delivery_Date'
End As Delivery_Status
From orders_cleaned
Where order_status = 'delivered'
)
Select Delivery_Status ,
Count(*) As Total_Orders
From Delivery_Analysis
Group By Delivery_Status
Order By Total_Orders DEsc;

Select
Max(DATEDIFF(DAY, order_estimated_delivery_date, order_delivered_customer_date)) As Max_Delayed_Days,
CAST(AVG(CAST(DATEDIFF(DAY, order_estimated_delivery_date, order_delivered_customer_date) AS DECIMAL(10,2))) AS DECIMAL(10,2)) As Average_Delayed_Days
From orders_cleaned
WHERE order_status = 'delivered'
      AND CAST(order_estimated_delivery_date AS date) < CAST(order_delivered_customer_date AS date);

WITH Delay_Analysis AS
(
    SELECT
        order_id,
        DATEDIFF(
            DAY,
            order_estimated_delivery_date,
            order_delivered_customer_date
        ) AS Delay_Days
    FROM orders_cleaned
    WHERE order_status = 'delivered'
      AND CAST(order_estimated_delivery_date AS date) < CAST(order_delivered_customer_date AS date)
)

SELECT
    CASE
        WHEN Delay_Days BETWEEN 1 AND 7 THEN '1-7 Days'
        WHEN Delay_Days BETWEEN 8 AND 14 THEN '8-14 Days'
        WHEN Delay_Days BETWEEN 15 AND 30 THEN '15-30 Days'
        ELSE 'More than 30 Days'
    END AS Delay_Category,

    COUNT(*) AS Total_Orders

FROM Delay_Analysis
GROUP BY
    CASE
        WHEN Delay_Days BETWEEN 1 AND 7 THEN '1-7 Days'
        WHEN Delay_Days BETWEEN 8 AND 14 THEN '8-14 Days'
        WHEN Delay_Days BETWEEN 15 AND 30 THEN '15-30 Days'
        ELSE 'More than 30 Days'
    END
ORDER BY MIN(Delay_Days);

/* Customer reviews */
Select Count(*) As Total_Reviews,
MIN(review_score) As Lowest_Score,
MAX(review_score) As Highest_Score,
CAST(AVG(CAST(review_score AS DECIMAL(10,2))) AS DECIMAL(4,2)) As Average_Score
From order_reviews_cleaned;

Select review_score,
Count(*) As Review_Count,
COUNT(*) * 100.0 / (SELECT COUNT(*) FROM order_reviews_cleaned) As Review_Percentage
From order_reviews_cleaned
Group by review_score
Order by review_score DESC;

With Delivery_reviews As
(
Select O.order_id,
review_score,
order_estimated_delivery_date,
order_delivered_customer_date,
Case When CAST(order_delivered_customer_date AS date) < CAST(order_estimated_delivery_date AS date) Then 'Delivered_Early'
When CAST(order_delivered_customer_date AS date) = CAST(order_estimated_delivery_date AS date) Then  'Delivered_ON_Time'
When CAST(order_delivered_customer_date AS date) > CAST(order_estimated_delivery_date AS date) Then  'Delivered_Late'
ELSE 'No_Delivery_Date'
End As Delivery_Status
From orders_cleaned O
Join order_reviews_cleaned RV
On Rv.order_id  = O.order_id
Where O.order_status = 'delivered'
)
Select Delivery_Status,
Count(*) As Total_Reviews,
CAST(AVG(CAST(review_score AS DECIMAL(10,2))) AS DECIMAL(4,2)) As Average_Score
From Delivery_reviews
Group by Delivery_Status;

/* Top 10 sellers */
SELECT TOP 10
    seller_id,
    COUNT(DISTINCT order_id) AS Total_Orders,
    COUNT(*) AS Total_Items,
    SUM(price) AS Total_Revenue,
    SUM(price) * 1.0 / COUNT(DISTINCT order_id) AS Average_Revenue_Per_Order
FROM dbo.vw_sales
GROUP BY seller_id
ORDER BY Total_Revenue DESC;
