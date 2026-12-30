# Olist Brazilian E-Commerce Analysis

Data cleaning, validation and exploratory analysis of the Brazilian E-Commerce Public Dataset by Olist (Kaggle), done in SQL Server and Python.

## Structure
- `Olist_Python_Analysis.ipynb`: Python workflow and business insights
- `sql/`: SQL Server validation, cleaning and analysis scripts
- `requirements.txt`: Python packages

The CSV files are not included.

## Python
1. Download the nine CSV files and place them in the same folder as the notebook.
2. `pip install -r requirements.txt`
3. Open the notebook and choose **Restart & Run All**.

## SQL Server
1. Create a database named `OlistDB`.
2. Import the CSV files as `customers`, `sellers`, `products`, `orders`, `order_items`, `order_payments`, `order_reviews` and `product_category_name_translation`. The scripts expect the translation table columns to be `column1` (Portuguese) and `column2` (English), with no header row in the data.
3. Run the scripts in `sql/` in numeric order. `06` creates `orders_cleaned`, `09` creates `order_reviews_cleaned`, and `10` needs both.

## Definitions and assumptions
- Revenue is `SUM(price)` and excludes freight. It is not profit and is not net of returns.
- Canceled and unavailable orders are excluded from sales and payment analyses.
- Delivery status compares calendar dates.
- Review-by-delivery-status results cover delivered orders only.
- Repeated `review_id` values are kept.
- Date-sequence flags in `orders_cleaned` do not exclude any rows.
- The SQL reference values in the notebook are typed in by hand. Update them if the data or SQL logic changes.
- The first and last months of the data are partial.

## Key findings
See section 6 of the notebook.
