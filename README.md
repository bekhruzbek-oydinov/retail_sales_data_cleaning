# Retail Store Sales Data Cleaning — PostgreSQL

## Overview
This repository documents an independent, end-to-end data cleaning project executed in **PostgreSQL**. The objective was to profile, standardize, and reconstruct missing transactional records from a raw retail sales dataset (`retail_store_sales.csv`, 12,575 rows) without following a step-by-step video tutorial.

---

## Dataset
The dataset contains retail point-of-sale transactions across multiple product categories and payment channels, capturing:
- `transaction_id`
- `customer_id`
- `category`
- `item`
- `price_per_unit`
- `quantity`
- `total_spent`
- `payment_method`
- `location`
- `transaction_date`
- `discount_applied`

*Source:* [Retail Store Sales: Dirty for Data Cleaning (Kaggle)](https://www.kaggle.com/datasets/ahmedmohamed2003/retail-store-sales-dirty-for-data-cleaning)

---

## Tools & Technologies
- **PostgreSQL** — Relational database engine used for staging, querying, and data cleaning
- **SQL** — Analytical profiling, mathematical imputation, string manipulation, and DDL/DML operations
- **DBeaver** — Database administration and query execution environment
- **Git / GitHub** — Version control and project documentation

---

## Data Cleaning Process
All transformations were performed on a dedicated staging copy (`ret_sales`) created via `CREATE TABLE ret_sales AS TABLE retail_store_sales;` to keep the raw import intact:

1. **Duplicate Detection:**
   - Audited `transaction_id` uniqueness and composite transaction attributes (`transaction_id`, `total_spent`, `transaction_date`) using `GROUP BY` and `HAVING COUNT(*) > 1`. Confirmed zero duplicate records existed.
2. **Category & String Standardization:**
   - Audited distinct values in `category` and normalized casing and whitespace using `INITCAP(TRIM(category))` (e.g., standardizing `'Computers and electric accessories'` to `'Computers And Electric Accessories'`).
   - Audited `payment_method`, `location`, and `transaction_date` using `SELECT DISTINCT` to verify clean categorical domains.
3. **Mathematical Imputation of `price_per_unit`:**
   - Audited the relationship between `price_per_unit`, `quantity`, `total_spent`, and `discount_applied` to verify that `total_spent = price_per_unit * quantity` held consistently regardless of whether a discount was applied.
   - Confirmed that missing `quantity` and `total_spent` values occurred symmetrically on the same rows, while 5 rows had missing `price_per_unit` alongside valid `quantity` and `total_spent`.
   - Imputed those missing unit prices using `total_spent / quantity`.
4. **SKU Pattern Discovery & Reconstruction of Missing `item` Values:**
   - Investigated missing values in `item` (`IS NULL` or `''`) and analyzed the naming structure (`Item_<tier>_<CATEGORY_CODE>`, e.g., `Item_10_PAT`, `Item_17_MILK`).
   - Discovered that each numeric tier maps linearly to `price_per_unit` across every product category via the pricing progression $\text{tier} = \frac{\text{price\_per\_unit} - 3.5}{1.5}$.
   - Reconstructed missing `item` codes by combining the derived price tier with category-specific suffix mappings (`CEA`, `EHE`, `FOOD`, `MILK`, and 3-letter uppercase prefixes for single-word categories).
5. **Handling Missing Values in `discount_applied`:**
   - Prevented silent boolean coercion on import by storing `discount_applied` as text during ingestion so blank CSV cells were preserved as `NULL` rather than defaulted to `False`.
   - Standardized all records into explicit categorical labels (`'Yes'`, `'No'`, `'Unknown'`) using `CASE WHEN` and verified exact bucket counts (`Yes`: 4,219, `No`: 4,157, `Unknown`: 4,199).
6. **Date Type Enforcement:**
   - Converted `transaction_date` from raw text to PostgreSQL's native `DATE` type using `ALTER TABLE ... ALTER COLUMN transaction_date TYPE DATE USING transaction_date::DATE`.

---

## Key SQL Techniques
- **Staging Isolation:** `CREATE TABLE ... AS TABLE`
- **Duplicate Auditing:** `GROUP BY`, `HAVING COUNT(*) > 1`
- **String Standardization:** `INITCAP()`, `TRIM()`, `UPPER()`, `LEFT()`, concatenation (`||`)
- **Conditional Logic:** `CASE WHEN ... THEN ... ELSE ... END`
- **Mathematical Imputation:** `UPDATE ... SET` with arithmetic expressions (`total_spent / quantity` and `(price_per_unit - 3.5) / 1.5`)
- **Null & Empty Filtering:** `IS NULL`, `IS NOT NULL`, `= ''`, `LIKE`
- **Schema Enforcement:** `ALTER TABLE ... ALTER COLUMN ... TYPE DATE USING ...::DATE`
