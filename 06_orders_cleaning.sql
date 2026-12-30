/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Orders

   Purpose:
      - Create orders_cleaned from orders.
      - Flag invalid date sequences and delivered orders with no approval date.
*/

USE OlistDB;
GO

DROP TABLE IF EXISTS dbo.orders_cleaned;

SELECT *
INTO dbo.orders_cleaned
FROM dbo.orders;

SELECT COUNT(*) AS Total_Rows
FROM dbo.orders_cleaned;

ALTER TABLE dbo.orders_cleaned
ADD
    flag_invalid_carrier_date BIT,
    flag_invalid_delivery_date BIT,
    flag_missing_approval_delivered BIT;
GO

Select *
From orders_cleaned;

Update orders_cleaned
set flag_invalid_carrier_date =
Case when order_delivered_carrier_date < order_approved_at then 1 
else 0
End;

select flag_invalid_carrier_date, COUNT(*) As Total_Records
From orders_cleaned
Group by flag_invalid_carrier_date;

Update orders_cleaned
set flag_invalid_delivery_date =
Case when order_delivered_carrier_date > order_delivered_customer_date then 1 
else 0
End;

select flag_invalid_delivery_date, COUNT(*) As Total_Records
From orders_cleaned
Group by flag_invalid_delivery_date;

Update orders_cleaned
set flag_missing_approval_delivered =
Case when order_status = 'delivered' 
And order_approved_at is null then 1
else 0
End;

select flag_missing_approval_delivered, COUNT(*) As Total_Records
From orders_cleaned
Group by flag_missing_approval_delivered;

Select Count(*) As Total_records,
SUM(Cast(flag_invalid_carrier_date As INT)) As invalid_carrier_records,
SUM(Cast(flag_invalid_delivery_date AS Int)) As invalid_delivery_records,
SUM(Cast(flag_missing_approval_delivered As INt)) As missing_approval_records
From orders_cleaned;
