/* Practice Journey with BikeStores
Phase 1: Data Understanding & Cleaning
Problem:

Identify missing values (e.g., phone/email in customers).

Detect duplicates (same customer entered twice).

Standardize formats (zip codes, phone numbers).

Why:  
Data cleaning . Ye ETL pipeline skills dikhata hai.
*/

--  Step 1: Identify Missing Values
-- Find : null values are available in phone
select * from sales.customers
WHERE phone IS NULL OR email IS NULL;

-- update nulls in phone columns
UPDATE sales.customers
SET phone = 'unknown'
WHERE phone IS NULL;

-- Step 2: Detect Duplicates
-- Problem: Same customer multiple times enter ho sakta hai (same email, different ID).
-- Find : No duplicates
SELECT customer_id,COUNT(*) as duplicate_count
FROM sales.customers
GROUP BY customer_id
HAVING COUNT(*)>1;

-- Step 3: Standardize Formats
-- Problem: Zip codes aur phone numbers inconsistent ho sakte hain.
-- Find : phone numbers have unique symbols which is fine
SELECT * FROM sales.customers
WHERE LEN(zip_code) <> 5 or phone NOT LIKE '[0-9]%' or email NOT LIKE '%@%';

SELECT * FROM sales.customers


/*Sales by Category
Problem: Kaunse product category sabse zyada sales generate kar rahi hai?*/

SELECT * FROM production.products
SELECT * FROM production.categories
SELECT * FROM sales.customers
SELECT * FROM sales.order_items


SELECT c.category_name, SUM(oi.list_price * oi.quantity) as total_sales
from sales.order_items oi
JOIN production.products p on oi.product_id = p.product_id
JOIN production.categories c on p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_sales DESC;

-- Step 2: Monthly_Sales Trend Over Time
SELECT 
year(order_date) as year , 
MONTH(order_date) as month, 
SUM(oi.quantity * oi.list_price) as monthly_sales
FROM sales.orders o 
JOIN sales.order_items oi on oi.order_id = o.order_id
GROUP BY year(order_date)  , MONTH(order_date) 
ORDER BY year, month

-- Step 3: Customer Distribution
-- Problem: Customers ka spread kis city/state me zyada hai?
SELECT state, count(*) as customer_count FROM sales.customers
GROUP BY state
ORDER BY customer_count desc;
-- Business Logic: Regional targeting for marketing campaigns.


-- Store Performance
--Problem: Kaunse store sabse zyada sales kar raha hai?
-- to find 
-- store name , store_sales3
select * from sales.stores;
select * from sales.orders;

SELECT s.store_name,sum(oi.list_price * oi.quantity) as store_sales
FROM sales.orders o 
JOIN sales.order_items oi on oi.order_id = o.order_id
JOIN sales.stores s on s.store_id = o.store_id
GROUP BY s.store_name
ORDER BY store_sales DESC

-- 1. Top Customers by Lifetime Value
-- Problem: Kaunse customers ne sabse zyada kharcha kiya hai?
select * from sales.customers;

SELECT c.customer_id,c.first_name,c.last_name,sum(oi.quantity * oi.list_price * (1-oi.discount)) as total_buy
from sales.customers c
JOIN sales.orders o on o.customer_id = c.customer_id
JOIN sales.order_items oi on oi.order_id = o.order_id
GROUP BY c.customer_id,c.first_name,c.last_name
ORDER BY total_buy desc

--2. Discount Impact on Sales
-- Problem: Kya discount dene se sales badh rahi hai ya revenue kam ho raha hai?
SELECT oi.discount, sum(oi.list_price * oi.quantity) as gross_sales,
sum(oi.list_price * oi.quantity * (1 - oi.discount)) as net_sales
FROM sales.order_items oi
GROUP BY oi.discount
ORDER BY net_sales desc

-- 3. Staff Performance
-- Problem: Kaunse staff ne sabse zyada orders handle kiye?
-- sales.staff,sales.order_items,sales.orders

SELECT s.staff_id,s.first_name,s.last_name , count(o.order_id) as order_handled , sum(oi.list_price * oi.list_price) as total_sales
from sales.staffs s
JOIN sales.orders o on o.staff_id = s.staff_id
JOIN sales.order_items oi on o.order_id = oi.order_id
GROUP BY s.staff_id,s.first_name,s.last_name
ORDER BY order_handled DESC, total_sales desc

-- 4. Product Stock Analysis
-- Problem: Kaunse products ka stock kam hai aur demand zyada hai?
 -- it means oorder items ke jo stocks hai agar vo production.stocks se jyda hai it means ki demand jyda hai or stocks kam so check it


 -- 2. Repeat vs New Customers
 -- Problem: Kitne customers repeat orders karte hain vs kitne ek hi order karte hain?

SELECT customer_id, count(order_id)  as order_count
from sales.orders
GROUP BY customer_id
ORDER BY order_count desc

-- 3. Top 5 Selling Products
-- Problem: Kaunse products sabse zyada bik rahe hain?
-- observation : product_id, product_name, count(product_id) desc
SELECT TOP 5 p.product_id,p.product_name,SUM(oi.quantity) as total_quantity
from sales.order_items oi
JOIN production.products p on p.product_id = oi.product_id
GROUP BY p.product_id,p.product_name
ORDER BY total_quantity DESC


-- 4. Profitability by Category
-- Problem: Kaunse category sabse profitable hai (after discount)?
SELECT c.category_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS net_sales,
       SUM(oi.quantity * oi.list_price) - SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS discount_loss
FROM sales.order_items oi
JOIN production.products p ON oi.product_id = p.product_id
JOIN production.categories c ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY net_sales DESC;

-- 5. Delivery Performance
-- Problem: Orders ka average delivery time kitna hai?
-- OBSERVATION ; DAY FROM ORDER DATE , DELIVERY DATE AS DELIVERY DAY
SELECT AVG(DATEDIFF(day,order_date,shipped_date)) as avg_delivery_day 
FROM sales.orders
WHERE shipped_date IS NOT NULL

--6. Cancelled/Rejected Orders Analysis
-- Problem: Kitne orders reject hue aur kaunse store me zyada rejection hai?
-- observation : store name , count(rejected_orders =3 )

SELECT s.store_name,count(o.order_status) as rejected_orders
from sales.orders o
JOIN sales.stores s on s.store_id  = o.store_id
WHERE o.order_status = 3 OR o.order_status = 4
GROUP BY s.store_name
ORDER BY rejected_orders DESC


SELECT  * FROM sales.orders


--------------------------------------------------------------- phase 3 ----------------------------------------------------------
-- BUSINESS KPI 
-- 🔎 KPI 1: Total Sales  :
/*
company ne kitna revenue generate kiya.
*/
SELECT SUM(oi.list_price * oi.quantity) gross_sales 
FROM sales.order_items oi;

SELECT SUM(oi.list_price * oi.quantity - (1-oi.discount)) net_sales 
FROM sales.order_items oi;


select * from sales.order_items

-- KPI 2: Month‑over‑Month (MoM) Growth
/*Har month ki sales ko previous month ke comparison me dekhna.*/
-- year , month , saath me chahiye datetruc method , lag use karenge 

-- gross sales over the month
SELECT DATETRUNC(month,o.order_date) AS order_month_year,
SUM(oi.list_price * oi.quantity) as gross_sales,
COUNT(oi.quantity) AS total_quantity
FROM sales.order_items oi
JOIN sales.orders o ON oi.order_id = o.order_id
JOIN sales.customers c ON c.customer_id  = o.customer_id
GROUP BY DATETRUNC(month,o.order_date)
ORDER BY DATETRUNC(month,o.order_date) ASC

-- cummulative analysis - Running Total, moving average
-- Running Total
SELECT 
order_month_sales,
gross_sales,
SUM(gross_sales) OVER (ORDER BY order_month_sales ASC) as running_gross_sales,  -- work from unbounded to current view total
AVG(gross_sales) over (ORDER BY order_month_sales) as moving_avg -- for moving average
FROM 
(
SELECT DATETRUNC(month,o.order_date) AS order_month_sales,
SUM(oi.list_price * oi.quantity) as gross_sales,
COUNT(oi.quantity) AS total_quantity
FROM sales.order_items oi
JOIN sales.orders o ON oi.order_id = o.order_id
JOIN sales.customers c ON c.customer_id  = o.customer_id
WHERE o.order_date IS NOT NULL
GROUP BY DATETRUNC(month,o.order_date)
) t

------------------------------ PERFORMANCE ANALYSIS -------------------------------------------------------------
-- YOY analysis of products by comparing their sales to both the avg sales performance and previous year sales


WITH yearly_product_sales AS (
SELECT 
YEAR(o.order_date) as current_year , p.product_name as product_name,
SUM(oi.list_price  * oi.quantity) as current_gross_sales FROM 
sales.order_items oi
LEFT JOIN production.products p ON oi.product_id = p.product_id
LEFT JOIN sales.orders o on oi.order_id = o.order_id
WHERE o.order_date IS NOT NULL
GROUP BY YEAR(o.order_date) ,p.product_name
)
SELECT 
current_year,
product_name,
current_gross_sales,
AVG(current_gross_sales) OVER (PARTITION BY product_name) as avg_sales,
current_gross_sales -AVG(current_gross_sales) OVER (PARTITION BY product_name) as diff_avg_sales,
CASE
    WHEN current_gross_sales -AVG(current_gross_sales) OVER (PARTITION BY product_name) < 0 THEN 'BELOW AVG'
    WHEN current_gross_sales -AVG(current_gross_sales) OVER (PARTITION BY product_name) > 0 THEN 'ABOVE AVG'
    ELSE 'NO CHANGE'
END avg_change,
LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_year) AS py_gross_sales,
current_gross_sales - LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_year) AS py_diff,
CASE
    WHEN current_gross_sales - LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_year) >0 THEN 'INCREASED' 
    WHEN current_gross_sales - LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_year) <0 THEN 'DECREASED'
    ELSE 'NO CHANGE'
END py_change

FROM yearly_product_sales
ORDER BY product_name, current_year


-- MOM ANALYSIS for Short period analysis

WITH monthly_product_sales AS (
SELECT 
DATETRUNC(month,o.order_date) as current_month , p.product_name as product_name,
SUM(oi.list_price  * oi.quantity) as current_gross_sales FROM 
sales.order_items oi
LEFT JOIN production.products p ON oi.product_id = p.product_id
LEFT JOIN sales.orders o on oi.order_id = o.order_id
WHERE o.order_date IS NOT NULL
GROUP BY DATETRUNC(month,o.order_date) ,p.product_name
)
SELECT 
current_month,
product_name,
current_gross_sales,
AVG(current_gross_sales) OVER (PARTITION BY product_name) as avg_sales,
current_gross_sales -AVG(current_gross_sales) OVER (PARTITION BY product_name) as diff_avg_sales,
CASE
    WHEN current_gross_sales -AVG(current_gross_sales) OVER (PARTITION BY product_name) < 0 THEN 'BELOW AVG'
    WHEN current_gross_sales -AVG(current_gross_sales) OVER (PARTITION BY product_name) > 0 THEN 'ABOVE AVG'
    ELSE 'NO CHANGE'
END avg_change,
LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_month) AS py_gross_sales,
current_gross_sales - LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_month) AS py_diff,
CASE
    WHEN current_gross_sales - LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_month) >0 THEN 'INCREASED' 
    WHEN current_gross_sales - LAG(current_gross_sales) OVER (PARTITION BY product_name ORDER BY current_month) <0 THEN 'DECREASED'
    ELSE 'NO CHANGE'
END py_change

FROM monthly_product_sales
ORDER BY product_name, current_month