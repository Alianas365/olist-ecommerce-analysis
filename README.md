# Olist Brazilian E-Commerce Analysis

## The question

Do late deliveries lower customer review scores on Olist's Brazilian marketplace, and how large is the late-delivery problem?

**Answer:** delivered-late orders average **2.27** review stars against **4.29** for early deliveries, and **6.8%** of delivered orders (6,534 of 96,478) arrived after the estimated delivery date.

The rest of the analysis supports that question: sales trend, categories, geography, payments, sellers and data quality.

---

## Dataset

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle, 100,000 orders placed at Olist Store between 2016 and 2018, plus a geolocation file.
- **License:** CC BY-NC-SA 4.0. Attribution: "Brazilian E-Commerce Public Dataset by Olist", Olist, Kaggle. The license is non-commercial and share-alike, so this project and anything built on it must carry the same terms.
- **Files:** nine CSV files. The data is anonymized commercial data; store names in review text were replaced with fictional house names by the publisher.

Tables used:

| Table | Used in SQL | Used in Python |
| --- | --- | --- |
| `customers` | yes | yes |
| `sellers` | yes | yes |
| `products` | yes | yes |
| `product_category_name_translation` | yes | yes |
| `orders` | yes | yes |
| `order_items` | yes | yes |
| `order_payments` | yes | yes |
| `order_reviews` | yes | yes |
| `geolocation` | no | yes |

The raw CSV files are not included in this repository (`.gitignore` excludes `*.csv` and `*.zip`).

---

## Row counts

Counts as loaded from the original CSV files. These are the numbers the notebook's quality report prints at load time; the SQL scripts read the same files, so the row counts match.

| Table | Rows | Columns | Duplicate full rows | Missing cells |
| --- | ---: | ---: | ---: | ---: |
| `customers` | 99,441 | 5 | 0 | 0 |
| `geolocation` | 1,000,163 | 5 | 261,831 | 0 |
| `order_items` | 112,650 | 7 | 0 | 0 |
| `order_payments` | 103,886 | 5 | 0 | 0 |
| `order_reviews` | 99,224 | 7 | 0 | 145,903 |
| `orders` | 99,441 | 8 | 0 | 4,908 |
| `product_category_name_translation` | 71 | 2 | 0 | 0 |
| `products` | 32,951 | 9 | 0 | 2,448 |
| `sellers` | 3,095 | 4 | 0 | 0 |

The geolocation duplicates are exact duplicate rows and are left in place; a deduplicated copy (738,332 rows) is only built if a lookup needs unique coordinates. Missing cells are concentrated in optional fields: `orders` misses 160 approval timestamps, 1,783 carrier timestamps and 2,965 customer delivery timestamps; `order_reviews` misses 87,656 comment titles and 58,247 comment messages; `products` misses 610 category names and 2 weight and dimension rows.

---

## Key findings

1. **Late orders score far lower.** Delivered-late orders average 2.27 stars over 6,409 reviews, against 4.29 over 88,653 early reviews and 4.03 over 1,291 on-time reviews.
2. **Late delivery is uncommon but not rare.** 6,534 of 96,478 delivered orders (6.8%) arrived after the estimated date. Among those, the average delay is 10.6 days, the longest is 188 days, and 345 arrived more than 30 days late.
3. **The estimated date is generous.** 88,644 delivered orders (91.9%) arrived before the estimated date and 1,292 (1.3%) arrived on it, so late means well past an already padded promise.
4. **Revenue grows fast.** Item revenue is 13,494,400.74 over 98,199 orders and 112,101 order items, at an average item price of 120.38. Revenue for January to August 2018 was 138% higher than for the same months of 2017.
5. **November 2017 is the peak month** at 1,003,862.14, up 52% on October 2017 (660,179.62).
6. **Sales are concentrated.** São Paulo, Rio de Janeiro and Minas Gerais generate 63% of revenue, with São Paulo alone at 38%. The top five categories generate about 40% of revenue, led by `health_beauty` at 1,255,695.13. Credit cards carry 78.5% of payment value.

---

## Definitions and scope

**Revenue.** Revenue is `SUM(price)` from `order_items`. It excludes freight, which is reported separately (2,241,126.29 in the eligible population). It is not profit, and it is not net of returns: returns are not separately identified or deducted anywhere in this project. Do not read these figures as net revenue.

**Sales population.** Every sales figure comes from one definition, `dbo.vw_sales` in `10_exploratory_analysis.sql`: `order_items` joined to `orders_cleaned`, excluding orders with status `canceled` or `unavailable`. That leaves 112,101 order items across 98,199 distinct orders. The notebook builds the same population as the `sales` DataFrame and reconciles it against the SQL figures with a zero difference on row counts, distinct orders and order counts.

**Delivery status.** Actual delivery is compared to the estimated delivery date as calendar dates, not timestamps (`CAST(... AS date)` in SQL, `.dt.normalize()` in Python). Delivered orders fall into three groups: early (actual date before estimated), on time (same date), and late (actual date after estimated). The late-versus-review figures cover delivered orders only; 8 delivered orders have no delivery timestamp and are reported separately rather than dropped.

**Reviews.** Review figures count review rows, not unique `review_id` values. `review_id` is not unique in this dataset: 814 duplicate key combinations exist and 789 `review_id` values are linked to more than one order. Rows are kept rather than deduplicated, so a review count is a count of rows. The average score across all 99,224 rows is 4.09.

**Dates.** The data runs from September 2016 to September 2018. The first and last months are partial, so the monthly chart covers January 2017 to August 2018 only.

**Causation.** Every delivery and review result here is an association. Late orders score lower; the data does not show that lateness caused the lower score, because orders that go wrong can differ from orders that go well in other ways too.

**Script 09 window.** The delivery-versus-review query in `09_order_reviews_cleaning.sql` is restricted to `review_creation_date` in March 2018. The figures in this README come from `10_exploratory_analysis.sql` and the notebook, which use all delivered orders.

**Currency.** Monetary values are as they appear in the source CSV files. The dataset has no currency column.

---

## Project structure

| File | What it does |
| --- | --- |
| `01_customers_validation.sql` | Duplicate, null, blank and ID checks on `customers`. |
| `02_sellers_validation.sql` | Duplicate, null, blank and extra-space checks on `sellers`, sellers by state. |
| `03_products_validation.sql` | Duplicate, null, blank, negative and zero checks on `products`. |
| `04_category_translation_validation.sql` | Duplicate and blank checks on the translation table, and a check that the CSV header was not imported as a row. |
| `05_orders_validation.sql` | Order status distribution, missing timestamps by status, and impossible date sequences (delivered before purchase, carrier after delivery, approval before purchase). |
| `06_orders_cleaning.sql` | Creates `orders_cleaned` and adds three flags: invalid carrier date, invalid delivery date, delivered with no approval date. Flags only; no rows are removed. |
| `07_order_items_validation.sql` | Duplicate, null, negative, zero-price and zero-freight checks, shipping dates, item numbering. |
| `08_order_payments_validation.sql` | Duplicate, null, negative and zero checks on payments, payment types, installments. |
| `09_order_reviews_cleaning.sql` | Creates `order_reviews_cleaned` (trimmed text, blanks as NULL), score distribution, and a delivery-versus-review comparison for March 2018. |
| `10_exploratory_analysis.sql` | Creates `vw_sales` and runs the analysis: headline figures, monthly trend, categories, payments, states, order status, delivery performance and delay buckets, reviews, top sellers. |
| `Olist_Python_Analysis.ipynb` | The same workflow in Python: load, quality report, cleaning, validation, feature engineering, EDA, and the SQL-versus-Python reconciliation. |
| `requirements.txt` | Python packages. |
Olist_Ecommerce_Analysis.pbix | Three-page interactive Power BI dashboard
All SQL scripts run against a database called `OlistDB` and start with `USE OlistDB;`.

---
## Power BI Dashboard

Built a three-page interactive Power BI dashboard:

1. **Executive Overview:** Revenue, orders, average order value, monthly trends, and geographic and category performance.
2. **Delivery & Customer Experience:** Delivery status, late delivery rate, delivery duration, and review scores.
3. **Product & Seller Performance:** Category revenue, average item price, and top seller performance.

The dashboard includes DAX measures, KPI cards, interactive slicers, and drill-down analysis.
### Dashboard Preview

#### Executive Overview
![Executive Overview](Images/Executive_Overview.png)

#### Delivery & Customer Experience
![Delivery & Customer Experience](Images/Delivery_Customer_Experience.png)

#### Product & Seller Performance
![Product & Seller Performance](Images/Product_Seller_Performance.png)

## How to reproduce

### SQL Server

Requires SQL Server 2017 or later, because the scripts use `TRIM`, `DROP TABLE IF EXISTS` and `CREATE OR ALTER VIEW`.

1. Create a database named `OlistDB`.
2. Import eight of the nine CSV files as tables with these exact names: `customers`, `sellers`, `products`, `orders`, `order_items`, `order_payments`, `order_reviews`, `product_category_name_translation`. The geolocation file is not used in SQL.
3. Import `product_category_name_translation.csv` without a header row, so its columns land as `column1` (Portuguese name) and `column2` (English name). The scripts address those two columns by name.
4. Run the scripts in numeric order. The order matters in two places: `06` must run before `09` and `10`, because both read `orders_cleaned`; and `09` must run before `10`, because `10` reads `order_reviews_cleaned`.

Scripts `01` to `05` and `07` to `08` only read data. Scripts `06`, `09` and `10` create objects (`orders_cleaned`, `order_reviews_cleaned`, `vw_sales`).

### Python

1. Download the nine CSV files and put them in the same folder as the notebook.
2. `pip install -r requirements.txt`
3. Open the notebook and choose **Restart & Run All**.

The loading cell reads every `.csv` file in the working directory and derives table names from the file names, so keep that folder free of unrelated CSV files.

The SQL reference values used in the notebook's reconciliation cell are typed in by hand. If the data or the SQL logic changes, they have to be updated too.

---

## What is next

- **Power BI dashboard** on top of the same sales population, so the SQL and Python results have a visual layer.
- **Repeat purchase rate.** `customer_unique_id` is present in `customers` and is not used anywhere yet. Counting customers with more than one distinct order is the way to measure how many buyers come back; total orders minus unique customers is not a repeat rate.
- **Review score by delivery-delay bucket.** The delay buckets (1–7, 8–14, 15–30, more than 30 days) exist in `10_exploratory_analysis.sql` but have never been joined to review scores. That join would turn "late orders score lower" into "the longer the delay, the lower the score".

---

## Tools

SQL Server (T-SQL) for validation, cleaning and analysis; Python (pandas, matplotlib, seaborn) for the same workflow and for reconciling the two.
