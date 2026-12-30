/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Order_Reviews

   Purpose:
      - Check duplicates, repeated IDs and missing values.
      - Create order_reviews_cleaned (trimmed text, blanks as NULL).
      - Analyse scores and their link to delivery delays.
      - Requires orders_cleaned (run 06 first).
*/

USE OlistDB;
GO

/*==============================================================
   Inspect the working table
==============================================================*/
Select *
From order_reviews;

/*==============================================================
   Checking Duplicates
==============================================================*/
With duplicate_cte As
(Select *,
Row_Number() Over
(Partition by review_id,order_id,
review_score,review_comment_title,review_comment_message,
review_creation_date,review_answer_timestamp
order by review_id) As row_num
From order_reviews
)
Select * 
From duplicate_cte
Where row_num > 1;

/* Repeated review_id or order_id */
Select review_id, COUNT(*) As Occurrences
From order_reviews
Group By review_id
Having COUNT(*) > 1;

Select order_id, COUNT(*) As Occurrences
From order_reviews
Group By order_id
Having COUNT(*) > 1;

/*==============================================================
   Checking Null Values In all Columns
==============================================================*/
Select 
SUM(case when review_id is null then 1 else 0 end) As review_id_Nulls ,
SUM(case when order_id is null then 1 else 0 end) As order_id_Nulls ,
SUM(case when review_score is null then 1 else 0 end) As review_score_Nulls,
SUM(case when review_comment_title is null then 1 else 0 end) As review_comment_title_Nulls,
SUM(case when review_comment_message is null then 1 else 0 end) As review_comment_message_Nulls,
SUM(case when review_creation_date is null then 1 else 0 end) As review_creation_date_Nulls,
SUM(case when review_answer_timestamp is null then 1 else 0 end) As review_answer_timestamp_Nulls
from order_reviews;

/*==============================================================
  Check blank or whitespace-only text values
==============================================================*/
SELECT
    SUM(CASE
        WHEN TRIM(review_comment_title) = '' 
        THEN 1 ELSE 0
    END) AS Blank_Review_Titles,
    SUM(CASE
        WHEN Trim (review_comment_message) = ''
        THEN 1 ELSE 0
    END) AS Blank_Review_Messages
FROM order_reviews;

SELECT
    SUM(CASE
        WHEN DATALENGTH(review_comment_title) <> DATALENGTH(TRIM(review_comment_title))
        THEN 1 ELSE 0
    END) AS Titles_With_Extra_Spaces,
    SUM(CASE
        WHEN DATALENGTH(review_comment_message) <> DATALENGTH(TRIM(review_comment_message))
        THEN 1 ELSE 0
    END) AS Messages_With_Extra_Spaces
FROM order_reviews;

/* Create the cleaned table: trim text and turn blanks into NULL */
DROP TABLE IF EXISTS dbo.order_reviews_cleaned;

SELECT
    review_id,
    order_id,
    review_score,

    NULLIF(TRIM(review_comment_title), '')
        AS review_comment_title,

    NULLIF(TRIM(review_comment_message), '')
        AS review_comment_message,

    review_creation_date,
    review_answer_timestamp

INTO dbo.order_reviews_cleaned
FROM dbo.order_reviews;

SELECT
    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN review_comment_title IS NULL
        THEN 1 ELSE 0
    END) AS Null_Titles,

    SUM(CASE
        WHEN review_comment_message IS NULL
        THEN 1 ELSE 0
    END) AS Null_Messages,

    SUM(CASE
        WHEN DATALENGTH(review_comment_title) <> DATALENGTH(TRIM(review_comment_title))
        THEN 1 ELSE 0
    END) AS Titles_With_Extra_Spaces,

    SUM(CASE
        WHEN DATALENGTH(review_comment_message) <> DATALENGTH(TRIM(review_comment_message))
        THEN 1 ELSE 0
    END) AS Messages_With_Extra_Spaces

FROM dbo.order_reviews_cleaned;

Select
MIN(review_score) As Min_Review_Score,
MAx(review_score) As Max_Review_Score,
COUNT (Distinct review_score) As Unique_Score
From order_reviews_cleaned;

SELECT
    MIN(review_creation_date) AS Min_Creation_Date,
    MAX(review_creation_date) AS Max_Creation_Date,
    MIN(review_answer_timestamp) AS Min_Answer_Date,
    MAX(review_answer_timestamp) AS Max_Answer_Date,
    SUM(CASE
        WHEN review_answer_timestamp < review_creation_date
        THEN 1 ELSE 0
    END) AS Invalid_Date_Sequence
FROM order_reviews_cleaned;

SELECT
    review_score,
    COUNT(*) AS Review_Count,
    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS Review_Percentage
FROM order_reviews_cleaned
GROUP BY review_score
ORDER BY review_score;

Select 
AVG(Cast(review_score As Decimal (10,2))) As Average_Review_Score,
COUNT(*) As Total_Reviews
From order_reviews_cleaned;

SELECT
    YEAR(review_creation_date) AS Review_Year,
    MONTH(review_creation_date) AS Review_Month,
    COUNT(*) AS Total_Reviews,
    CAST(
        AVG(CAST(review_score AS DECIMAL(10,2)))
        AS DECIMAL(4,2)
    ) AS Average_Score
FROM dbo.order_reviews_cleaned
GROUP BY
    YEAR(review_creation_date),
    MONTH(review_creation_date)
ORDER BY
    Review_Year,
    Review_Month;

    SELECT
    review_score,
    COUNT(*) AS Review_Count,
    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS Review_Percentage
FROM dbo.order_reviews_cleaned
WHERE review_creation_date >= '20180301'
  AND review_creation_date < '20180401'
GROUP BY review_score
ORDER BY review_score;

/* Delivery versus review score — March 2018
   Delivered orders only.
   Missing delivery dates are reported separately.
*/

WITH Delivery_Review_Base AS
(
    SELECT
        r.order_id,
        r.review_score,
        CASE
            WHEN o.order_delivered_customer_date IS NULL
              OR o.order_estimated_delivery_date IS NULL
                THEN 'Missing Delivery Date'

            WHEN CAST(o.order_delivered_customer_date AS DATE)
               > CAST(o.order_estimated_delivery_date AS DATE)
                THEN 'Late Delivery'

            ELSE 'On-Time Delivery'
        END AS Delivery_Status
    FROM dbo.order_reviews_cleaned r
    INNER JOIN dbo.orders_cleaned o
        ON r.order_id = o.order_id
    WHERE r.review_creation_date >= '20180301'
      AND r.review_creation_date < '20180401'
      AND o.order_status = 'delivered'
)

SELECT
    Delivery_Status,
    COUNT(*) AS Review_Count,
    CAST(
        AVG(CAST(review_score AS DECIMAL(10,2)))
        AS DECIMAL(4,2)
    ) AS Average_Review_Score
FROM Delivery_Review_Base
GROUP BY Delivery_Status
ORDER BY Review_Count DESC;
