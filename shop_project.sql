CREATE DATABASE coffee_shop;

select * from coffee;

describe coffee;

-- modify data type (text - date)
alter table coffee
modify column transaction_date date;

update coffee
set transaction_date=str_to_date(transaction_date,'%Y-%m-%d');

-- -- modify time type (text - time)
update coffee
set transaction_time=str_to_date(transaction_time,'%H:%i :%s');

alter table coffee
modify column transaction_time time;

-- change the column name

alter table coffee
change column ï»¿transaction_id transaction_id int;

-- TOTAL SALES

select round(sum(transaction_qty * unit_price),0) as total_sales
from coffee
where 
month(transaction_date)= 3 ;-- March

-- TOTAL SALES KPI - MOM DIFFERENCE AND MOM GROWTH

SELECT 
    MONTH(transaction_date) AS month, -- no of month
    ROUND(SUM(unit_price * transaction_qty)) AS total_sales,  -- total sales 
    (SUM(unit_price * transaction_qty) - LAG(SUM(unit_price * transaction_qty), 1) -- month sales  diff
    OVER (ORDER BY MONTH(transaction_date))) / LAG(SUM(unit_price * transaction_qty), 1)  -- pre. month sales division
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage  -- percentage
FROM 
    coffee
WHERE 
    MONTH(transaction_date) IN (1, 2) -- for months of jan and feb
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);

-- TOTAL ORDERS

SELECT COUNT(transaction_id) as Total_Orders
FROM coffee
WHERE MONTH (transaction_date)= 2; -- for month of (CM-Feb)

-- TOTAL ORDERS KPI - MOM DIFFERENCE AND MOM GROWTH

SELECT 
    MONTH(transaction_date) AS month,
    ROUND(COUNT(transaction_id)) AS total_orders,
    (COUNT(transaction_id) - LAG(COUNT(transaction_id), 1) 
    OVER (ORDER BY MONTH(transaction_date))) / LAG(COUNT(transaction_id), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
FROM 
    coffee
WHERE 
    MONTH(transaction_date) IN (1, 2) -- for Jan and Feb
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);
    
-- TOTAL QUANTITY SOLD

SELECT SUM(transaction_qty) as Total_Quantity_Sold
FROM coffee
WHERE MONTH(transaction_date) = 2; -- for month of (CM-Feb)

-- TOTAL QUANTITY SOLD KPI - MOM DIFFERENCE AND MOM GROWTH

SELECT 
    MONTH(transaction_date) AS month,
    ROUND(SUM(transaction_qty)) AS total_quantity_sold,
    (SUM(transaction_qty) - LAG(SUM(transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date))) / LAG(SUM(transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
FROM 
    coffee
WHERE 
    MONTH(transaction_date) IN (1, 2)   -- for Jan and Feb
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);

-- CALENDAR TABLE – DAILY SALES, QUANTITY and TOTAL ORDERS

SELECT
    concat(round(SUM(unit_price * transaction_qty)/1000,2),'k') AS total_sales,
    SUM(transaction_qty) AS total_quantity_sold,
    COUNT(transaction_id) AS total_orders
FROM 
    coffee
WHERE 
    transaction_date = '2023-02-18'; -- For 18 Feb 2023

-- Weekends : Sat(7) & Sun(1)
    
select 
case
	when dayofweek(transaction_date) in (1,7) then 'weekens'
	else 'Weekday'
end as day_types,
concat(round(SUM(unit_price * transaction_qty)/1000,2),'K') as total_sales
from coffee
where 
 MONTH(transaction_date) = 1  -- Filter for Jan
    GROUP BY 
        case
	when dayofweek(transaction_date) in (1,7) then 'weekens'
	else 'Weekday'
end;

-- SALES BY STORE LOCATION

SELECT 
	store_location,
	concat(round(SUM(unit_price * transaction_qty)/1000,2),'k') as Total_Sales
FROM coffee
WHERE
	MONTH(transaction_date) =2
GROUP BY store_location
ORDER BY 	
SUM(unit_price * transaction_qty) DESC;

-- SALES TREND OVER PERIOD

SELECT concat(round(AVG(total_sales)/1000,2),'k') AS average_sales
FROM (
    SELECT 
        SUM(unit_price * transaction_qty) AS total_sales
    FROM 
        coffee
	WHERE 
        MONTH(transaction_date) = 2  -- Filter for Feb
    GROUP BY 
        transaction_date
) AS internal_query;

-- DAILY SALES FOR MONTH SELECTED

SELECT 
    DAY(transaction_date) AS day_of_month,
    ROUND(SUM(unit_price * transaction_qty),1) AS total_sales
FROM 
    coffee
WHERE 
    MONTH(transaction_date) = 2  -- Filter for Feb
GROUP BY 
    DAY(transaction_date)
ORDER BY 
    DAY(transaction_date);

-- COMPARING DAILY SALES WITH AVERAGE SALES – IF GREATER THAN “ABOVE AVERAGE” and LESSER THAN “BELOW AVERAGE”

SELECT 
    day_of_month,
    CASE 
        WHEN total_sales > avg_sales THEN 'Above Average'
        WHEN total_sales < avg_sales THEN 'Below Average'
        ELSE 'Average'
    END AS sales_status,
    total_sales
FROM (
    SELECT 
        DAY(transaction_date) AS day_of_month,
        SUM(unit_price * transaction_qty) AS total_sales,
        AVG(SUM(unit_price * transaction_qty)) OVER () AS avg_sales
    FROM 
        coffee
    WHERE 
        MONTH(transaction_date) = 2  -- Filter for 
    GROUP BY 
        DAY(transaction_date)
) AS sales_data
ORDER BY 
    day_of_month;

-- SALES BY PRODUCT CATEGORY

SELECT 
	product_category,
	ROUND(SUM(unit_price * transaction_qty),1) as Total_Sales
FROM coffee
WHERE
	MONTH(transaction_date) = 2 
GROUP BY product_category
ORDER BY SUM(unit_price * transaction_qty) DESC;
 
-- SALES BY PRODUCTS (TOP 10)

SELECT 
	product_type,
	ROUND(SUM(unit_price * transaction_qty),1) as Total_Sales
FROM coffee
WHERE
	MONTH(transaction_date) = 1 and product_category = 'Bakery'
GROUP BY product_type
ORDER BY SUM(unit_price * transaction_qty) DESC
LIMIT 10;

-- Sales for month , day and hours

SELECT 
	ROUND(SUM(unit_price * transaction_qty),1) as Total_Sales,
    ROUND(SUM(transaction_qty),1) as Total_Quantity_sold,
    count(*)
FROM coffee
WHERE
	MONTH(transaction_date) = 1 -- Jan
    and dayofweek(transaction_date) = 2 -- Monday
    and hour(transaction_time) = 8; -- Hour

-- Hour sales
    
SELECT 
	hour(transaction_time),
	ROUND(SUM(unit_price * transaction_qty),1) as Total_Sales
FROM coffee
WHERE
	MONTH(transaction_date) = 1 -- Jan
    group by hour(transaction_time)
    order by hour(transaction_time) ;
    
-- Day Sales

SELECT 
	case 
		when dayofweek(transaction_date) = 2 then 'Monday'
        when dayofweek(transaction_date) = 3 then 'Thuesday'
        when dayofweek(transaction_date) = 4 then 'Wednesday'
        when dayofweek(transaction_date) = 5 then 'Thrusday'
        when dayofweek(transaction_date) = 6 then 'Friday'
        when dayofweek(transaction_date) = 7 then 'Saturday'
        else 'Sunday'
	end as day_of_week,
    ROUND(SUM(unit_price * transaction_qty),1) as Total_Sales
FROM coffee
WHERE
	MONTH(transaction_date) = 1 -- Jan
group by
	case 
		when dayofweek(transaction_date) = 2 then 'Monday'
        when dayofweek(transaction_date) = 3 then 'Thuesday'
        when dayofweek(transaction_date) = 4 then 'Wednesday'
        when dayofweek(transaction_date) = 5 then 'Thrusday'
        when dayofweek(transaction_date) = 6 then 'Friday'
        when dayofweek(transaction_date) = 7 then 'Saturday'
        else 'Sunday'
	end;
