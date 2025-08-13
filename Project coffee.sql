  

use Pizza

select * from [dbo].[Coffee_data]

-- DataType convert to data formet
UPDATE coffee_data
SET transaction_date = CONVERT(DATE, transaction_date, 105)  -- 105 is for dd-mm-yy format


alter table coffee_data
modify column transaction_data = date;
 

-- # ########### Total Sales Analysis *********
-- Check Total Sales 
select cast(sum(unit_price * transaction_qty) as decimal(10,2))[Total_Sales]
from coffee_data


select CONCAT(round(sum(unit_price * transaction_qty) / 1000, 1), 'k') [Total_Sales]
from coffee_data


--Selected Month/CM - May= 5
-- PM - April - 4 


--Simple Month-over-Month Sales
-- Calculate the difference in sales between the selected month and the previous month.

SELECT 
    MONTH(transaction_date) AS current_month,  -- Number of months
    Round(SUM(unit_price * transaction_qty) * 100, 2) AS current_sales, -- Total Sales by Current Month
    Round(LAG(SUM(unit_price * transaction_qty)) OVER(ORDER BY MONTH(transaction_date))* 100, 2) AS previous_month_sales, -- Total Sales by Previous Month
    Round(SUM(unit_price * transaction_qty) - LAG(SUM(unit_price * transaction_qty)) OVER(ORDER BY MONTH(transaction_date)) * 100, 2) AS sales_difference,  -- Sales Difference.
    ROUND((SUM(unit_price * transaction_qty) - LAG(SUM(unit_price * transaction_qty)) OVER(ORDER BY MONTH(transaction_date))) / 
        LAG(SUM(unit_price * transaction_qty)) OVER(ORDER BY MONTH(transaction_date)) * 100, 2) AS growth_percent  --- It is growth percentage of Months
FROM coffee_data
--WHERE MONTH(transaction_date) IN (4, 5) 
GROUP BY MONTH(transaction_date)
ORDER BY current_month;



--##################### Total Order Analysis..

-- Calculate the total number of orders for each respective month.
select count(*)[Total_Orders] from coffee_data

select count(*)[Total_Orders] from coffee_data
where month(transaction_date) = 5   -- May month total Orders


-- Determine the month-on-month increase or decrease in the number of orders.

SELECT 
    MONTH(transaction_date) [Months],
    COUNT(*) [Total_Orders],
    LAG(COUNT(*)) OVER(ORDER BY MONTH(transaction_date)) [Previous Month Orders],
    COUNT(*) - LAG(COUNT(*)) OVER(ORDER BY MONTH(transaction_date)) [Orders_Difference],
    (COUNT(*) - LAG(COUNT(*), 1) OVER(ORDER BY MONTH(transaction_date))) * 100.0 / 
    LAG(COUNT(*), 1) OVER(ORDER BY MONTH(transaction_date)) [Growth_Per]
FROM coffee_data
GROUP BY MONTH(transaction_date)


-- Matrics by any specific date.

select 
	count(*)[Total_Orders],
	sum(transaction_qty)[Total_Qty],
	CAST(sum(unit_price * transaction_qty)as decimal(10,2)) [Total_sales],
	cast(sum(unit_price * transaction_qty) / sum(transaction_qty)as deciMAL(10,2))[Avg Price per order]
from coffee_data
where transaction_date = '2023-05-18' -- Any specific Date.
	

-- Sales Analysis by Weekdays and Weekends.

Select 
	case when datepart(dw, transaction_date) in (1, 7) then 'Weekends'
	else 'Weekdays'
	end as day_type,
		count(*)[Total_Orders],
		sum(transaction_qty)[Total_Qty],
		CAST(sum(unit_price * transaction_qty)as decimal(10,2)) [Total_sales],
		cast(sum(unit_price * transaction_qty) / sum(transaction_qty)as deciMAL(10,2))[Avg Price per order],
		cast((sum(unit_price * transaction_qty) * 100 / sum(sum(unit_price * transaction_qty)) over()) as decimal(10,2))[Sales_Per]
from coffee_data
group by 
	case when datepart(dw, transaction_date) in (1, 7) then 'Weekends'
			else 'Weekdays'
			end


-- Metricx of Store_location 
select store_location,
		count(transaction_id)[Total_Orders],
		concat(round(sum(unit_price * transaction_qty) /1000, 2 ),'k') [Total_Sales],
		cast((sum(unit_price * transaction_qty) * 100 / sum(sum(unit_price * transaction_qty)) over()) as decimal(10, 2)) [ Sales_Per]
from Coffee_data 
where month(transaction_date) = 6  -- use where for specific month.
group by store_location
order by Total_Sales desc


-- Avg Sales by specific month.
select avg(unit_price * transaction_qty) [Avg_Sales]
from Coffee_data
where  month(transaction_date) = 2


-- New Method
select
	concat(round(avg(total_sales) / 1000, 2), 'k') as Avg_sales
from 
	(
	select transaction_date,
	sum(transaction_qty * unit_price) [Total_Sales]
from Coffee_data
	where month(transaction_date) = 5
	group by transaction_date
	) as  Internal_query



--Daily Sales for a month
select 
	Day(transaction_date)[Day_of_Month],
	cast(sum(unit_price * transaction_qty)as decimal(10,2)) [Total_Sales]
from Coffee_data
where month(transaction_date) = 4
group by transaction_date
order by Day_of_Month 



-- Comparing daily sales with Avg sales - If greater than "Abouve Avg" and lesser the  "Below Avg".
select 
	day_of_month,
	case
		when total_sales > avg_sales then 'Above_Avg'
		when total_sales < avg_sales then 'Below_Avg'
		Else 'Equel Avg'
	end as Sales_Status,
	Total_Sales
From 
	(	
	select 
		day(transaction_date) as Day_of_Month,
		cast(sum(transaction_qty * unit_price) as decimal(10,2)) [Total_Sales],
		Avg(sum(transaction_qty * unit_price)) over() [Avg_Sales]
		From Coffee_data
		group by day(transaction_date)
	) as Sales_data
order by Day_of_Month



-- Sales Analysis by Product_Category.
select 
	product_type,
	count(transaction_id)[Total_Orders],
	cast(sum(transaction_qty * unit_price )as decimal(10, 2)) [Total_Sales],
	cast(avg(sum(transaction_qty * unit_price )) over() as decimal(10,2)) [Sales_Avg],
	cast(avg(transaction_qty* unit_price)as decimal(10,2))[Avg_Sales],
	cast((sum(transaction_qty * unit_price ) *100 / sum(sum(transaction_qty * unit_price)) over()) as decimal(10,3)) [Sales_Percentage]
from Coffee_data
where month(transaction_date) = 5 and product_category = 'Coffee'  -- use multiple conditions
group by product_type
order by sum(transaction_qty * unit_price) desc



-- Check what Time max. sales and orders.
select 
	case
		when datepart(HOUR, transaction_time) < 12 then 'Morning_Orders'
		when datepart(HOUR,transaction_time) < 17 then 'Evening_Orders'
		else 'Night_Orders'
	end as Time_period,
		count(transaction_id)[Total_Orders],
		cast(sum(transaction_qty * unit_price )as decimal(10, 2)) [Total_Sales],
		cast(avg(sum(transaction_qty * unit_price )) over() as decimal(10,2)) [Sales_Avg],
		cast(avg(transaction_qty* unit_price)as decimal(10,2))[Avg_Sales],
		cast((sum(transaction_qty * unit_price ) *100 / sum(sum(transaction_qty * unit_price)) over()) as decimal(10,3)) [Sales_Percentage]
from Coffee_data
group by 
		case
		when datepart(HOUR, transaction_time) < 12 then 'Morning_Orders'
		when datepart(HOUR, transaction_time) < 17 then 'Evening_Orders'
		else 'Night_Orders'
	end 
order by Total_Sales desc


-- All hours

select 
	datepart(hour, transaction_time) [Hours],
	count(transaction_id) [Total_Orders],
	concat(round(sum(unit_price * transaction_qty) / 1000 , 2), 'k') [Total_Sales],
	concat(cast((sum(transaction_qty * unit_price) * 100 / sum(sum(transaction_qty * unit_price)) over()) as decimal(10,2)), '%')[Sales_Per]
from Coffee_data
group by datepart(hour, transaction_time)
order by Total_Orders desc

