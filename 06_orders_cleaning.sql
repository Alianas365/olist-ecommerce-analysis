/*
   Project : OlistDB
   Script  : Data Cleaning & Validation
   Table   : Orders

   Purpose:
      - Create orders_cleaned from orders.
      - Flag invalid date sequences.
      - Flag missing dates in delivered orders.
*/

USE OlistDB;
GO

DROP TABLE IF EXISTS dbo.orders_cleaned;
GO

SELECT *
INTO dbo.orders_cleaned
FROM dbo.orders;
GO

ALTER TABLE dbo.orders_cleaned
ADD
    flag_invalid_carrier_date BIT NULL,
    flag_invalid_delivery_date BIT NULL,
    flag_missing_approval_delivered BIT NOT NULL DEFAULT 0,
    flag_missing_carrier_delivered BIT NOT NULL DEFAULT 0,
    flag_missing_customer_delivery_delivered BIT NOT NULL DEFAULT 0;
GO

/* Invalid carrier date: carrier date must not be before approval date */
UPDATE dbo.orders_cleaned
SET flag_invalid_carrier_date =
    CASE
        WHEN order_approved_at IS NULL
          OR order_delivered_carrier_date IS NULL THEN NULL
        WHEN order_delivered_carrier_date < order_approved_at THEN 1
        ELSE 0
    END;

/* Invalid delivery date: customer delivery must not be before carrier date */
UPDATE dbo.orders_cleaned
SET flag_invalid_delivery_date =
    CASE
        WHEN order_delivered_carrier_date IS NULL
          OR order_delivered_customer_date IS NULL THEN NULL
        WHEN order_delivered_customer_date < order_delivered_carrier_date THEN 1
        ELSE 0
    END;

/* Missing dates among delivered orders */
UPDATE dbo.orders_cleaned
SET
    flag_missing_approval_delivered =
        CASE
            WHEN order_status = 'delivered'
             AND order_approved_at IS NULL THEN 1
            ELSE 0
        END,

    flag_missing_carrier_delivered =
        CASE
            WHEN order_status = 'delivered'
             AND order_delivered_carrier_date IS NULL THEN 1
            ELSE 0
        END,

    flag_missing_customer_delivery_delivered =
        CASE
            WHEN order_status = 'delivered'
             AND order_delivered_customer_date IS NULL THEN 1
            ELSE 0
        END;
GO

/* Validation summary */
SELECT
    COUNT(*) AS Total_Orders,
    SUM(CAST(flag_invalid_carrier_date AS INT)) AS Invalid_Carrier_Date_Rows,
    SUM(CAST(flag_invalid_delivery_date AS INT)) AS Invalid_Delivery_Date_Rows,
    SUM(CAST(flag_missing_approval_delivered AS INT)) AS Missing_Approval_Delivered,
    SUM(CAST(flag_missing_carrier_delivered AS INT)) AS Missing_Carrier_Delivered,
    SUM(CAST(flag_missing_customer_delivery_delivered AS INT)) AS Missing_Customer_Delivery_Delivered
FROM dbo.orders_cleaned;

/* Invalid date flags: NULL means the comparison could not be evaluated */
SELECT
    flag_invalid_carrier_date,
    COUNT(*) AS Total_Records
FROM dbo.orders_cleaned
GROUP BY flag_invalid_carrier_date;

SELECT
    flag_invalid_delivery_date,
    COUNT(*) AS Total_Records
FROM dbo.orders_cleaned
GROUP BY flag_invalid_delivery_date;

/* Delivered orders with missing dates */
SELECT
    order_status,
    flag_missing_approval_delivered,
    flag_missing_carrier_delivered,
    flag_missing_customer_delivery_delivered,
    COUNT(*) AS Total_Orders
FROM dbo.orders_cleaned
WHERE order_status = 'delivered'
GROUP BY
    order_status,
    flag_missing_approval_delivered,
    flag_missing_carrier_delivered,
    flag_missing_customer_delivery_delivered;
GO
