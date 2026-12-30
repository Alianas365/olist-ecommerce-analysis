/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Customers

   Purpose:
      - Inspect the data and check for duplicate rows.
      - Check missing and blank values.
      - Check repeated IDs, states and zip code range.
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
Select *
From Customers;

/*==============================================================
   Checking Duplicates
==============================================================*/
With duplicate_cte As
( 
Select * ,
ROW_NUMBER() Over
(Partition by customer_id, customer_unique_id,
customer_zip_code_prefix,customer_city,customer_state
Order by customer_id) As row_num
from Customers 
)
Select *
FROM duplicate_cte
WHERE row_num > 1;

/*==============================================================
   Checking Null Values In all Columns
==============================================================*/
Select 
SUM(case when customer_id is null then 1 else 0 end) As customer_id_nulls,
SUM(case when customer_unique_id is null then 1 else 0 end) As customer_unique_id_nulls,
SUM(case when customer_zip_code_prefix is null then 1 else 0 end) As customer_zip_code_prefix_nulls,
SUM(case when customer_city is null then 1 else 0 end) As customer_city_nulls,
SUM(case when customer_state is null then 1 else 0 end) As customer_state_nulls
from Customers;

/*==============================================================
 Check blank or whitespace-only text values
  Expected result: no rows
==============================================================*/
Select *
From Customers
Where TRIM(customer_id) = ''
or TRIM(customer_unique_id) = ''
or TRIM(customer_city) = ''
or TRIM(customer_state) = '';

Select customer_id,COUNT(*) As occurrences
From Customers
Group by customer_id
Having COUNT(*) > 1;

Select customer_unique_id,COUNT(*) As occurrences
From Customers
Group by customer_unique_id
Having COUNT(*) > 1;

Select MAX(occurrences) as Max_occurrences
From(
Select customer_unique_id,COUNT(*) As occurrences
From Customers
Group by customer_unique_id
) AS customer_counts;

Select Distinct customer_state
From Customers;

SELECT
    MIN(customer_zip_code_prefix) AS Min_Zip,
    MAX(customer_zip_code_prefix) AS Max_Zip,
    COUNT(DISTINCT customer_zip_code_prefix) AS Unique_Zip_Codes
FROM Customers;
