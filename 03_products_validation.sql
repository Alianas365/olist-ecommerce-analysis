/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Products

   Purpose:
      - Inspect the data and check for duplicate rows.
      - Check missing and blank values.
      - Check extra spaces, negative and zero values.
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
Select *
From products;

/*==============================================================
   Checking Duplicates
==============================================================*/
With duplicate_cte As
(Select * ,
ROW_NUMBER() Over
( Partition By product_id,	product_category_name,
product_name_lenght,	product_description_lenght,
product_photos_qty,	product_weight_g,
product_length_cm,	product_height_cm,	product_width_cm
order by product_id) As row_num
From products
)
Select *
From duplicate_cte
Where row_num > 1;

/*==============================================================
   Checking Null Values In all Columns
==============================================================*/
Select 
SUM(case when product_id is null then 1 else 0 end) As product_id_Nulls ,
SUM(case when product_category_name is null then 1 else 0 end) As product_category_name_Nulls ,
SUM(case when product_name_lenght is null then 1 else 0 end) As product_name_lenght_Nulls,
SUM(case when product_description_lenght is null then 1 else 0 end) As product_description_lenght_Nulls,
SUM(case when product_photos_qty is null then 1 else 0 end) As product_photos_qty_Nulls,
SUM(case when product_weight_g is null then 1 else 0 end) As product_weight_g_Nulls,
SUM(case when product_length_cm is null then 1 else 0 end) As product_length_cm_Nulls,
SUM(case when product_height_cm is null then 1 else 0 end) As product_height_cm_Nulls,
SUM(case when product_width_cm is null then 1 else 0 end) As product_width_cm_Nulls
from products;

SELECT
    COUNT(*) AS Rows_With_Missing_Info,
    COUNT(DISTINCT product_id) AS Unique_Products,
    COUNT(CASE WHEN product_category_name IS NULL THEN 1 END) AS Missing_Category,
    COUNT(CASE WHEN product_name_lenght IS NULL THEN 1 END) AS Missing_Name_Length,
    COUNT(CASE WHEN product_description_lenght IS NULL THEN 1 END) AS Missing_Description_Length,
    COUNT(CASE WHEN product_photos_qty IS NULL THEN 1 END) AS Missing_Photos
FROM dbo.products
WHERE product_category_name IS NULL
   OR product_name_lenght IS NULL
   OR product_description_lenght IS NULL
   OR product_photos_qty IS NULL;

   SELECT *
FROM dbo.products
WHERE product_weight_g IS NULL
   OR product_length_cm IS NULL
   OR product_height_cm IS NULL
   OR product_width_cm IS NULL;

   SELECT
    COUNT(*) AS Extra_Spaces
FROM dbo.products
WHERE product_category_name IS NOT NULL
  AND DATALENGTH(product_category_name) <> DATALENGTH(TRIM(product_category_name));

Select *
From products
Where TRIM(product_category_name) = '';

/*==============================================================
   Checking Negative Values & Zero Values
==============================================================*/
SELECT
    SUM(CASE WHEN product_name_lenght < 0 THEN 1 ELSE 0 END) AS Negative_Name_Length,
    SUM(CASE WHEN product_description_lenght < 0 THEN 1 ELSE 0 END) AS Negative_Description_Length,
    SUM(CASE WHEN product_photos_qty < 0 THEN 1 ELSE 0 END) AS Negative_Photos,
    SUM(CASE WHEN product_weight_g < 0 THEN 1 ELSE 0 END) AS Negative_Weight,
    SUM(CASE WHEN product_length_cm < 0 THEN 1 ELSE 0 END) AS Negative_Length,
    SUM(CASE WHEN product_height_cm < 0 THEN 1 ELSE 0 END) AS Negative_Height,
    SUM(CASE WHEN product_width_cm < 0 THEN 1 ELSE 0 END) AS Negative_Width
FROM dbo.products;

SELECT
    SUM(CASE WHEN product_name_lenght = 0 THEN 1 ELSE 0 END) AS Zero_Name_Length,
    SUM(CASE WHEN product_description_lenght = 0 THEN 1 ELSE 0 END) AS Zero_Description_Length,
    SUM(CASE WHEN product_photos_qty = 0 THEN 1 ELSE 0 END) AS Zero_Photos,
    SUM(CASE WHEN product_weight_g = 0 THEN 1 ELSE 0 END) AS Zero_Weight,
    SUM(CASE WHEN product_length_cm = 0 THEN 1 ELSE 0 END) AS Zero_Length,
    SUM(CASE WHEN product_height_cm = 0 THEN 1 ELSE 0 END) AS Zero_Height,
    SUM(CASE WHEN product_width_cm = 0 THEN 1 ELSE 0 END) AS Zero_Width
FROM dbo.products;

Select *
From products
Where product_weight_g = 0;
