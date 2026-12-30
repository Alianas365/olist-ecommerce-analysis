/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Order_Payments

   Purpose:
      - Inspect the data and check for duplicate rows.
      - Check missing and blank values.
      - Check negative and zero values, payment types and installments.
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
Select *
From order_payments;

/*==============================================================
   Checking Duplicates
==============================================================*/
With duplicate_cte As
(Select *,
Row_Number() Over
(Partition by order_id,payment_sequential,
payment_type,payment_installments,payment_value
order by order_id) As row_num
From order_payments
)
Select * 
From duplicate_cte
Where row_num > 1;

/*==============================================================
   Checking Null Values In all Columns
==============================================================*/
Select 
SUM(Case When order_id Is Null Then 1 Else 0 End) As Order_Id_Nulls,
SUM(Case When payment_sequential Is Null Then 1 Else 0 End) As payment_sequential_Nulls,
SUM(Case When payment_type Is Null Then 1 Else 0 End) As payment_type_Nulls,
SUM(Case When payment_installments Is Null Then 1 Else 0 End) As payment_installments_Nulls,
SUM(Case When payment_value Is Null Then 1 Else 0 End) As payment_Value_Nulls
From order_payments;

/*==============================================================
  Check blank or whitespace-only text values
==============================================================*/
Select *
From order_payments
Where
Trim(order_id) = ''
Or Trim(payment_type) = '';

/*==============================================================
   Checking Negative Values & Zero Values
==============================================================*/
Select 
SUM(Case When payment_sequential < 0 Then 1 Else 0 End) As Negative_Payment_sequential,
SUM(Case When payment_installments < 0 Then 1 Else 0 End) As Negative_Payment_Installments,
SUM(Case When payment_value < 0 Then 1 Else 0 End) As Negative_Payment_Value
From order_payments;

Select 
SUM(Case When payment_sequential = 0 Then 1 Else 0 End) As Zero_Payment_sequential,
SUM(Case When payment_installments = 0 Then 1 Else 0 End) As Zero_Payment_Installments,
SUM(Case When payment_value = 0 Then 1 Else 0 End) As Zero_Payment_Value
From order_payments;

/*==============================================================
  Investigate Zero Values
==============================================================*/
Select *
From order_payments
Where payment_value = 0;

SELECT
    payment_type,
    payment_sequential,
    payment_installments,
    COUNT(*) AS Record_Count
FROM order_payments
WHERE payment_type = 'not_defined'
GROUP BY
    payment_type,
    payment_sequential,
    payment_installments;

    SELECT
    op.order_id,
    op.payment_type,
    op.payment_value,
    o.order_status
FROM order_payments op
LEFT JOIN orders o
    ON op.order_id = o.order_id
WHERE op.payment_type = 'not_defined';

SELECT
    op.order_id,
    op.payment_type,
    op.payment_installments,
    op.payment_value,
    o.order_status
FROM order_payments op
LEFT JOIN orders o
    ON op.order_id = o.order_id
WHERE op.payment_installments = 0;

SELECT
    MIN(payment_installments) AS Min_Installments,
    MAX(payment_installments) AS Max_Installments,
    AVG(CAST(payment_installments AS DECIMAL(10,2))) AS Avg_Installments,
    COUNT(DISTINCT payment_installments) AS Unique_Installment_Values
FROM order_payments;

SELECT
    payment_installments,
    COUNT(*) AS Record_Count
FROM order_payments
GROUP BY payment_installments
ORDER BY payment_installments;

SELECT
    payment_type,
    COUNT(*) AS Record_Count,
    SUM(payment_value) AS Total_Payment_Value
FROM order_payments
GROUP BY payment_type
ORDER BY Record_Count DESC;

SELECT
    payment_type,
    payment_installments,
    COUNT(*) AS Record_Count
FROM order_payments
GROUP BY
    payment_type,
    payment_installments
ORDER BY
    payment_type,
    payment_installments;
