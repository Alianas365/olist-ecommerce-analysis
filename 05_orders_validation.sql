/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Orders

   Purpose:
      - Check duplicate and missing order IDs.
      - Check order statuses, missing dates and date sequence problems.
      - Read only: no data is changed.
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
select *
from orders;

/*==============================================================
   Data Validation
==============================================================*/
select order_id , count(*) as order_count
from orders
group by order_id
having count(*) > 1;

select *
from orders
where order_id is Null;

select COUNT(*) As Invalid_Dates
From orders
Where order_delivered_customer_date < order_purchase_timestamp;

select order_status,
COUNT(*) As total_orders
from orders
group by order_status
order by order_status;

select order_status,
COUNT(*) As total_orders,
SUM(Case 
when order_delivered_customer_date is null then 1 else 0 End) As missing_delivery_date
from orders
group by order_status
order by total_orders DESC;

select order_status,
COUNT(*) As Inconsistnet_orders
from orders
where order_status <> 'delivered'
And order_delivered_customer_date is not Null
Group by order_status;

select order_id,
order_purchase_timestamp,
order_delivered_customer_date,
order_delivered_carrier_date
from orders
where order_status <> 'delivered'
And order_delivered_customer_date is not Null;

select order_status,
order_delivered_carrier_date,
order_delivered_customer_date
From orders
where order_delivered_carrier_date > order_delivered_customer_date;

select order_id,
order_delivered_carrier_date,
order_delivered_customer_date,
DATEDIFF(hour,
order_delivered_carrier_date,
order_delivered_customer_date) as Hour_diffrence
from orders
where order_delivered_carrier_date > order_delivered_customer_date
order by Hour_diffrence;

SELECT order_status,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS null_approved_date,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS null_carrier_date,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS null_customer_date
FROM orders
group by order_status
order by total_orders;

SELECT
    order_id,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM orders
WHERE order_status = 'delivered'
AND order_approved_at IS NULL;

SELECT
    YEAR(order_purchase_timestamp) AS purchase_year,
    MONTH(order_purchase_timestamp) AS purchase_month,
    COUNT(*) AS missing_approval_orders
FROM orders
WHERE order_approved_at IS NULL 
GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp)
ORDER BY
    purchase_year,
    purchase_month;

    SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(CASE
        WHEN order_delivered_customer_date IS NOT NULL
        THEN 1 ELSE 0
    END) AS has_delivery_date
FROM orders
WHERE order_approved_at IS NULL
AND order_purchase_timestamp >= '2018-08-01'
AND order_purchase_timestamp < '2018-09-01'
GROUP BY order_status
ORDER BY total_orders DESC;

select order_status,
COUNT(*) As total_orders
from orders
where order_approved_at is null
group by order_status
order by total_orders;

select order_status,
COUNT(*) As total_orders,
SUM(Case 
when order_delivered_carrier_date is null then 1 else 0 End) As null_carrier_date
from orders
group by order_status
order by total_orders DESC;

select YEAR(order_purchase_timestamp) as order_year,
Month(order_purchase_timestamp) as order_month,
COUNT(*) as total_orders
from orders
where order_approved_at is null
and order_status = 'delivered'
group by 
YEAR(order_purchase_timestamp) ,
Month(order_purchase_timestamp) 
order by order_year, order_month;

SELECT
    COUNT(*) AS total_orders,
    SUM(CASE
        WHEN order_estimated_delivery_date IS NULL
        THEN 1 ELSE 0
    END) AS null_estimated_date
FROM orders;

select 
COUNT(*) As invalid_estimated_dates
from orders
where order_estimated_delivery_date < order_purchase_timestamp;

SELECT
    COUNT(*) AS invalid_approval_dates
FROM orders
WHERE order_approved_at < order_purchase_timestamp;

SELECT order_status,
COUNT(*) AS invalid_carrier_dates
FROM orders
WHERE order_delivered_carrier_date < order_approved_at
group by order_status
order by invalid_carrier_dates;

SELECT
    MIN(DATEDIFF(HOUR, order_approved_at, order_delivered_carrier_date)) AS min_hours,
    MAX(DATEDIFF(HOUR, order_approved_at, order_delivered_carrier_date)) AS max_hours,
    AVG(CAST(DATEDIFF(HOUR, order_approved_at, order_delivered_carrier_date) AS FLOAT)) AS avg_hours
FROM orders
WHERE order_delivered_carrier_date < order_approved_at;
