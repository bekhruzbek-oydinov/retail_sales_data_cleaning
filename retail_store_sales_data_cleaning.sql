SELECT *
FROM retail_store_sales rss;

-- 1. STAGING

CREATE TABLE ret_sales AS TABLE retail_store_sales;

SELECT *
FROM ret_sales rs;

-- 2. DUPLICATE CHECK

SELECT rs.transaction_id , rs.total_spent , rs.transaction_date, COUNT(*)
FROM ret_sales rs
GROUP BY rs.transaction_id , rs.total_spent , rs.transaction_date
HAVING COUNT(*) > 1;

-- 3. STANDARDIZING DATA

SELECT DISTINCT rs.category
FROM ret_sales rs
ORDER BY 1;

UPDATE ret_sales rs 
SET category = INITCAP(TRIM(category));

SELECT DISTINCT item, category
FROM ret_sales rs
ORDER BY 1;

SELECT item, COUNT(*)
FROM ret_sales rs 
GROUP BY item
ORDER BY 1;

SELECT DISTINCT payment_method
FROM ret_sales rs;

SELECT DISTINCT location
FROM ret_sales rs;

SELECT DISTINCT transaction_date
FROM ret_sales rs
ORDER BY 1;

-- 4. HANDLING NULLS AND MISSING VALUES

SELECT *
FROM ret_sales rs 
WHERE rs.price_per_unit IS NULL AND quantity IS NOT NULL AND total_spent IS NOT NULL;

UPDATE ret_sales rs 
SET price_per_unit = rs.total_spent / rs.quantity
WHERE price_per_unit IS NULL AND quantity IS NOT NULL AND total_spent IS NOT NULL;

SELECT *
FROM ret_sales rs 
WHERE rs.quantity IS NOT NULL AND rs.total_spent IS NULL;

SELECT DISTINCT item, price_per_unit
FROM ret_sales rs 
ORDER BY item;

SELECT DISTINCT item, price_per_unit, category,
	'Item_' || 
	(price_per_unit - 3.5) / 1.5 || 
	'_' || 
	CASE WHEN category = 'Computers And Electric Accessories' THEN 'CEA'
		WHEN category = 'Electric Household Essentials' THEN 'EHE' 
		WHEN category = 'Food' THEN UPPER(category) 
		WHEN category = 'Milk Products' THEN 'MILK' 
		ELSE LEFT(UPPER(category), 3) END AS new_item
FROM ret_sales
WHERE item = '' OR item IS NULL;

UPDATE ret_sales rs
SET item = 'Item_' || 
	(price_per_unit - 3.5) / 1.5 || 
	'_' || 
	CASE WHEN category = 'Computers And Electric Accessories' THEN 'CEA'
		WHEN category = 'Electric Household Essentials' THEN 'EHE' 
		WHEN category = 'Food' THEN UPPER(category) 
		WHEN category = 'Milk Products' THEN 'MILK' 
		ELSE LEFT(UPPER(category), 3) END
WHERE item = '' OR item IS NULL;

SELECT *
FROM ret_sales rs
WHERE item LIKE '%.%';

SELECT DISTINCT discount_applied
FROM ret_sales rs;

UPDATE ret_sales rs
SET discount_applied = CASE WHEN discount_applied = 'True' THEN 'Yes'
							WHEN discount_applied = 'False' THEN 'No'
							ELSE 'Unknown' END; 

SELECT discount_applied, COUNT(*)
FROM ret_sales
GROUP BY discount_applied;

-- 5. CHANGING THE DATA TYPE

ALTER TABLE ret_sales 
ALTER COLUMN transaction_date TYPE DATE
USING transaction_date::DATE;

SELECT * FROM ret_sales LIMIT 20;
