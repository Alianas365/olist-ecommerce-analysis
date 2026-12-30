/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : product_category_name_translation

   Purpose:
      - Inspect the data and check for duplicate rows.
      - Check missing and blank values.
      - Check extra spaces and repeated names.
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
Select *
From product_category_name_translation;

/*==============================================================
   Column names
   column1 = Portuguese category name, column2 = English name.
   If this returns a row, the CSV header was imported as data.
==============================================================*/
Select *
From product_category_name_translation
Where column1 Like '%product_category_name%';

/*==============================================================
   Checking Duplicates
==============================================================*/
with duplicate_cte as
(
Select *, ROW_NUMBER() Over 
( Partition by column1, column2
order by column1) As row_num
From product_category_name_translation
)
Select *
From duplicate_cte
Where row_num > 1;

/*==============================================================
   Checking Null Values In all Columns
==============================================================*/
Select 
SUM(case when column1 is null then 1 else 0 end) As column1_Nulls ,
SUM(case when column2 is null then 1 else 0 end) As column2_Nulls 
From product_category_name_translation;

/*==============================================================
  Check blank or whitespace-only text values
==============================================================*/
Select *
From product_category_name_translation
Where TRIM(column1) = ''
or TRIM(column2) = '';

   SELECT
    COUNT(*) AS Extra_Spaces
FROM product_category_name_translation
WHERE column1 IS NOT NULL
  AND DATALENGTH(column1) <> DATALENGTH(TRIM(column1))
  Or column2 Is Not Null
  And DATALENGTH(column2) <> DATALENGTH(TRIM(column2));

  Select column1,
  COUNT(*) As Translation_Count
  From product_category_name_translation
  Group by column1
  Having COUNT(*) > 1;

  Select column2,
  COUNT(*) As Translation_Count
  From product_category_name_translation
  Group By column2
  Having Count(*) > 1;
