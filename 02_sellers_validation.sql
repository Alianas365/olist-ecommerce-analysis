/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Sellers

   Purpose:
      - Inspect the data and check for duplicate rows.
      - Check missing and blank values.
      - Check extra spaces and summarise sellers by state.
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
select *
From sellers;

/*==============================================================
   Checking Duplicates
==============================================================*/
With duplicate_cte As
(
Select *,
ROW_NUMBER() Over
(Partition by seller_id,
seller_zip_code_prefix,seller_city,
seller_state order by seller_id) As row_num
From sellers
)
Select *
From duplicate_cte
Where row_num > 1;

/*==============================================================
   Checking Null Values In all Columns
==============================================================*/
Select 
SUM(case when seller_id is null then 1 else 0 end) As seller_id_Nulls ,
SUM(case when seller_zip_code_prefix is null then 1 else 0 end) As seller_zip_code_prefix_Nulls ,
SUM(case when seller_city is null then 1 else 0 end) As seller_city_Nulls,
SUM(case when seller_state is null then 1 else 0 end) As seller_state_Nulls
From sellers;

/*==============================================================
  Check blank or whitespace-only text values
==============================================================*/
Select *
From sellers
Where TRIM(seller_city) = ''
or TRIM(seller_state) = '';

   SELECT
    COUNT(*) AS Extra_Spaces
FROM sellers
WHERE seller_city IS NOT NULL
  AND DATALENGTH(seller_city) <> DATALENGTH(TRIM(seller_city))
  Or seller_state Is Not Null
  And DATALENGTH(seller_state) <> DATALENGTH(TRIM(seller_state));

  Select  COUNT(Distinct seller_city) As Unique_Cities
  From sellers;

    Select  COUNT(Distinct seller_id) As Unique_Sellers
  From sellers;

    Select  COUNT(Distinct seller_state) As Unique_States
  From sellers;

  Select Top 5 seller_state,
  COUNT(seller_id) As State_Sellers
  From sellers
  Group by seller_state 
  order by  State_Sellers Desc;
