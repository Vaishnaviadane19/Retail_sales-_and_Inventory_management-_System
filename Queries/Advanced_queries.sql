USE retail_db;
--  Rank all products based on their total sales revenue.
select p.product_id,
       p.product_name,
	   sum(si.quantity*si.unit_price) as total_revenue,
      rank()over(order by sum(si.quantity*si.unit_price) desc) rn
       from products as p
		inner join sale_items as si
         on p.product_id=si.product_id
         group by p.product_id,p.product_name;
         
--  Rank products within each category based on total quantity sold.
select p.category_id, p.product_id,sum(si.quantity) as total_quantity,
rank()over(partition by p.category_id order by sum(si.quantity) desc)rn
from products as p
inner join sale_items as si
on p.product_id=si.product_id
group by p.product_id,p.category_id;

-- Find the top 3 products from every category based on revenue.

select*from
(select p.product_id,p.category_id,sum(si.quantity*si.unit_price) as revenue,
dense_rank()over(partition by p.category_id order by sum(si.quantity*si.unit_price) desc)rn
from products as p
inner join sale_items as si
on p.product_id=si.product_id
group by p.category_id,p.product_id) t
where rn<=3;

--  Find the top 3 customers from every customer segment based on total spending.
select *
from
(select c.customer_segment,c.customer_id,
sum(s.total_amount) as total_spending,
dense_rank()over(partition by c.customer_segment order by sum(s.total_amount) desc)rn
from customers as c
inner join sales as s
on c.customer_id=s.customer_id
group by c.customer_segment,c.customer_id ) t
where rn<=3;

--  Rank stores based on their total yearly revenue.
select st.store_id,sum(si.quantity*si.unit_price) as total_revenue,
rank()over(order by sum(si.quantity*si.unit_price) desc) rn
from stores as st
inner join sales as s
on st.store_id=s.store_id
inner join sale_items as si
on s.sale_id=si.sale_id
group by st.store_id;

-- Q06. Find the monthly revenue along with the previous month's revenue.
with monthly_sales as 
(select
year(s.sale_date) as yearly_revenue,
month(s.sale_date) as monthly_revenue,
sum(si.quantity*si.unit_price) as total_revenue
from sales as s
inner join sale_items as si
on s.sale_id=si.sale_id
group by 
      month(s.sale_date),
      year(s.sale_date)
      ) 
      select monthly_revenue,
             yearly_revenue,
             total_revenue,
             lag(total_revenue)over(order by yearly_revenue,monthly_revenue) 
             as previous_month_revenue
             from monthly_sales;

-- Q07. Find the monthly revenue along with the next month's revenue.
with monthly_sales as 
(select
year(s.sale_date) as yearly_revenue,
month(s.sale_date) as monthly_revenue,
sum(si.quantity*si.unit_price) as total_revenue
from sales as s
inner join sale_items as si
on s.sale_id=si.sale_id
group by 
      month(s.sale_date),
      year(s.sale_date)
      ) 
      select monthly_revenue,
             yearly_revenue,
             total_revenue,
             lead(total_revenue)over(order by yearly_revenue,monthly_revenue) 
             as next_month_revenue
             from monthly_sales;

-- Q08. Calculate the month-over-month revenue growth for each month.

-- Q09. Calculate the running total of sales revenue throughout each year.
 with sale_revenue as 
 (select 
	   year(s.sale_date) as yearly_sale,
       month(s.sale_date) as monthly_sale,
       round(sum(si.quantity*si.unit_price),2) as revenue
  from sales as s
  inner join sale_items as si
	 on s.sale_id=si.sale_id
  group by year(s.sale_date),
           month(s.sale_date)
    )
    select yearly_sale,
           monthly_sale,
           revenue,
		   sum(revenue)over(partition by yearly_sale order by monthly_sale) as running_total
           from sale_revenue;
           
-- Q10. Calculate the running total of revenue for every store.
with sale_revenue as 
 (select 
	   year(s.sale_date) as yearly_sale,
       month(s.sale_date) as monthly_sale,
       round(sum(si.quantity*si.unit_price),2) as revenue
  from sales as s
  inner join sale_items as si
	 on s.sale_id=si.sale_id
  group by year(s.sale_date),
           month(s.sale_date)
    )
    select yearly_sale,
           monthly_sale,
           revenue,
		   sum(revenue)over(partition by yearly_sale order by monthly_sale) as running_total
           from sale_revenue;
           
-- Q11. Find the first purchase date of every customer.
select *from
(select  distinct c.customer_id,
        c.first_name,
       first_value(s.sale_date)over(partition by c.customer_id order  by s.sale_date asc) 
                                   as first_val
from customers as c
inner join sales as s
on c.customer_id=s.customer_id)t;

-- Q12. Find the most recent purchase date of every customer.
select *from
(select  distinct c.customer_id,
        c.first_name,
       first_value(s.sale_date)over(partition by c.customer_id order  by s.sale_date desc) 
                                   as first_val
from customers as c
inner join sales as s
on c.customer_id=s.customer_id)t;

-- Q13. Find customers whose latest purchase occurred more than 180 days ago.
select *from
(select  distinct c.customer_id,
        c.first_name,
       first_value(s.sale_date)over(partition by c.customer_id order  by s.sale_date desc) 
								as latest_purchase_date
from customers as c
inner join sales as s
on c.customer_id=s.customer_id)t
where datediff(curdate() ,latest_purchase_date) >180;

-- Q14. Find customers who made purchases in at least 3 consecutive months
     
-- Q15. Find products whose sales increased compared with the previous month.
 with current_sale as (select 
	   p.product_id,
	   year(s.sale_date) as yearly_sale,
       month(s.sale_date) as monthly_sale,
       round(sum(si.quantity*si.unit_price),2) as monthly_revenue
  from products as p
  inner join sale_items as si
	 on p.product_id=si.product_id
  inner join sales as s
     on s.sale_id=si.sale_id
  group by  p.product_id,
		    year(s.sale_date),
           month(s.sale_date)
    )
    SELECT
    product_id,
    yearly_sale,
    monthly_sale,
    monthly_revenue,
    previous_month
FROM (
    select 
		    product_id,
            yearly_sale,
           monthly_sale,
           monthly_revenue,
         lag(monthly_revenue)over(partition by product_id
         order by yearly_sale,monthly_sale) as previous_month
         from current_sale 
         )t
where monthly_revenue > previous_month;
-- Q16. Find the month in which each product achieved its highest sales.
select*
from
(with cal as
 (select 
       p.product_id,
       month(s.sale_date) as month,
       year(s.sale_date) as year,
       sum(si.quantity*si.unit_price) as monthly_sale
       from products as p
       inner join sale_items as si
       on p.product_id=si.product_id
       inner join sales as s
       on si.sale_id=s.sale_id
       group by p.product_id,month(s.sale_date),
       year(s.sale_date) )
       select 
               product_id,
               month,
              year,
              monthly_sale,
              rank()over(partition by product_id order by monthly_sale desc) as rn
              from cal ) t
              where rn =1;
       
-- Q17. Find the top-selling product for every month.
select*
from
(with cal as 
(select 
       p.product_id,
       month(s.sale_date) as month,
       year(s.sale_date) as year,
       sum(si.quantity) as top_sale
    from products as p
	inner join sale_items as si
       on p.product_id=si.product_id
	inner join sales as s
       on si.sale_id=s.sale_id
	group by p.product_id,month(s.sale_date),
       year(s.sale_date) )
       select 
			   product_id,
               month,
               year,
               top_sale,
              rank()over(partition by year,month
              order by top_sale desc) as rn
              from cal ) t
              where rn =1;
-- Q18. Find the top-performing store for every month.
select*
from
(with cal as
 (select 
       st.store_id,
       month(s.sale_date) as month,
       year(s.sale_date) as year,
       sum(si.quantity*si.unit_price) as total_revenue
       from stores as st
	inner join sales as s
       on st.store_id=s.store_id
	inner join sale_items as si
       on s.sale_id=si.sale_id
	group by st.store_id,
       month(s.sale_date),
       year(s.sale_date) )
       select 
			   store_id,
               month,
               year,
               total_revenue,
              rank()over(partition by year,month 
              order by total_revenue desc) as rn
              from cal ) t
              where rn =1;
-- Q19. Find each store's percentage contribution to total company revenue.
with cal as
(select st.store_id,
       sum(si.quantity*si.unit_price) as total_revenue
       from stores as st
	inner join sales as s
       on st.store_id=s.store_id
	inner join sale_items as si
      on s.sale_id=si.sale_id
	group by st.store_id)
         select store_id,
                total_revenue,
                round(total_revenue/
                 sum(total_revenue)over() *100,2) as percentage_contri
                 from cal;
       
-- Q20. Find each category's percentage contribution to total revenue.
with cal as
(select c.category_id,
       sum(si.quantity*si.unit_price) as total_revenue
       from categories as c
	inner join products as p
       on c.category_id=p.category_id
	inner join sale_items as si
      on p.product_id=si.product_id
	group by c.category_id)
         select category_id,
                total_revenue,
                round(total_revenue/
                 sum(total_revenue)over() *100,2) as percentage_contri
                 from cal;

-- Q21. Find customers contributing to the top 80% of total revenue.
select *
from(
with cal as
(select c.customer_id,
       sum(si.quantity*si.unit_price) as total_revenue
       from customers as c
	inner join sales as s
       on c.customer_id=s.customer_id
	inner join sale_items as si
      on s.sale_id=si.sale_id
	group by c.customer_id)
         select customer_id,
                total_revenue,
                round(sumtotal_revenue/
                 sum(total_revenue)over() *100,2) as percentage_contri
                 from cal )t
                 where percentage_contri <= 80;

-- Q22. Find products contributing to the top 80% of total sales revenue.

-- Q23. Identify products whose sales are above their category's average sales.

-- Q24. Identify stores whose revenue is above their state's average store revenue.

-- Q25. Find products whose selling price is above their category's average selling price.

-- Q26. Find products with high sales quantity but low inventory.

-- Q27. Find products with low sales quantity but high inventory.

-- Q28. Identify potentially overstocked products based on inventory and sales activity.

-- Q29. Identify potentially slow-moving products based on recent sales activity.

-- Q30. Calculate inventory turnover for each product.

-- Q31. Find products that require immediate replenishment based on stock and sales activity.

-- Q32. Find stores with the highest inventory value.

-- Q33. Find the total inventory value for every store.

-- Q34. Find the top 10 products by inventory value.

-- Q35. Calculate the return rate for every product.

-- Q36. Find products with a return rate higher than the overall average return rate.

-- Q37. Find customers who have returned products but have never made another purchase afterward.

-- Q38. Find the average number of days between two purchases for each customer.

-- Q39. Find customers whose spending increased every month for at least 3 consecutive months.

-- Q40. Find the longest gap between purchases for each customer.

-- Q41. Find the best-performing product in every store.

-- Q42. Find products that are among the top 10 sellers in more than one store.

-- Q43. Find stores whose monthly revenue has consistently increased for three consecutive months.

-- Q44. Find the category with the highest month-over-month growth.

-- Q45. Find the percentage of customers who are repeat buyers.

-- Q46. Find the percentage of total sales revenue generated by the top 10 customers.

-- Q47. Find customers who purchased products from every major product category.

-- Q48. Find suppliers whose products have both high sales and high return rates.

-- Q49. Create a consolidated monthly sales report containing revenue, quantity sold, number of orders, average order value, and month-over-month growth.

-- Q50. Create a product performance report containing sales quantity, revenue, return quantity, return rate, current stock, inventory value, and product ranking.