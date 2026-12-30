/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Order_Items

   Purpose:
      - Inspect the data and check for duplicate rows.
      - Check missing and blank values.
      - Check negative and zero values, shipping dates and item numbering.
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
select *
From order_items;

/*==============================================================
   Checking Duplicates
==============================================================*/
With duplicate_cte As
( 
Select * ,
ROW_NUMBER() Over
(Partition by order_id, order_item_id,
product_id,seller_id,shipping_limit_date,price,freight_value
Order by order_id) As row_num
from order_items 
)
Select *
FROM duplicate_cte
WHERE row_num > 1;

/*==============================================================
   Checking Null Values In all Columns
==============================================================*/
Select 
SUM(case when order_id is null then 1 else 0 end) As order_id_Nulls ,
SUM(case when order_item_id is null then 1 else 0 end) As order_item_id_Nulls ,
SUM(case when product_id is null then 1 else 0 end) As product_id_Nulls,
SUM(case when seller_id is null then 1 else 0 end) As seller_id_Nulls,
SUM(case when shipping_limit_date is null then 1 else 0 end) As Shipping_limit_date_Nulls,
SUM(case when price is null then 1 else 0 end) As price_Nulls,
SUM(case when freight_value is null then 1 else 0 end) As freight_value_Nulls
from order_items;

/*==============================================================
   Checking Negative Values & Zero Values
==============================================================*/
Select 
SUM(Case When price < 0 Then 1 Else 0 End) As Negative_Price,
SUM(Case When freight_value < 0 Then 1 Else 0 End) As Negative_Freight
From order_items;

Select 
SUM(Case When price = 0 Then 1 Else 0 End) As Zero_Price,
SUM(Case When freight_value = 0 Then 1 Else 0 End) As Zero_Freight
From order_items;

/*==============================================================
  Investigate Zero freights
==============================================================*/
Select Top 20 
order_id,
order_item_id,
product_id,
seller_id,
price,
freight_value
From order_items
Where freight_value = 0;

Select seller_id,
COUNT(*) As Zero_Freight_Items
From order_items
Where freight_value = 0
Group by seller_id
Order by seller_id;

/*==============================================================
   Checking Date Range
==============================================================*/
Select
MIN(shipping_limit_date) As Min_Shipping_Limit_Date,
MAX(shipping_limit_date) As Max_Shipping_Limit_Date,
COUNT(*) As Total_Rows
From order_items;

Select 
Count(*) As Invalid_Shipping_Dates
From order_items Oi
Join orders O
On O.order_id = Oi.order_id
Where Oi.shipping_limit_date < O.order_purchase_timestamp;  

/*==============================================================
  Checking Price & Freight Values
==============================================================*/
SELECT
    MIN(price) AS Min_Price,
    MAX(price) AS Max_Price,
    AVG(price) AS Avg_Price,
    MIN(freight_value) AS Min_Freight,
    MAX(freight_value) AS Max_Freight,
    AVG(freight_value) AS Avg_Freight
FROM order_items;

SELECT TOP 10
    oi.order_id,
    oi.seller_id,
    oi.product_id,
    p.product_category_name,
    oi.price,
    oi.freight_value
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
ORDER BY oi.price DESC;

SELECT
    order_id,
    COUNT(*) AS Item_Count,
    MIN(order_item_id) AS Min_Item_ID,
    MAX(order_item_id) AS Max_Item_ID
FROM order_items
GROUP BY order_id
HAVING MIN(order_item_id) <> 1
    OR MAX(order_item_id) <> COUNT(*);
