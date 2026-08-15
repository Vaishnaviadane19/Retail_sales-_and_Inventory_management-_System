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

-- . Find the monthly revenue along with the previous month's revenue.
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

--  Find the monthly revenue along with the next month's revenue.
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

-- Calculate the running total of sales revenue throughout each year.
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
           
-- . Calculate the running total of revenue for every store.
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
           
--  Find the first purchase date of every customer.
select *from
(select  distinct c.customer_id,
        c.first_name,
       first_value(s.sale_date)over(partition by c.customer_id order  by s.sale_date asc) 
                                   as first_val
from customers as c
inner join sales as s
on c.customer_id=s.customer_id)t;

--  Find the most recent purchase date of every customer.
select *from
(select  distinct c.customer_id,
        c.first_name,
       first_value(s.sale_date)over(partition by c.customer_id order  by s.sale_date desc) 
                                   as first_val
from customers as c
inner join sales as s
on c.customer_id=s.customer_id)t;

-- . Find customers whose latest purchase occurred more than 180 days ago.
select *from
(select  distinct c.customer_id,
        c.first_name,
       first_value(s.sale_date)over(partition by c.customer_id order  by s.sale_date desc) 
								as latest_purchase_date
from customers as c
inner join sales as s
on c.customer_id=s.customer_id)t
where datediff(curdate() ,latest_purchase_date) >180;
     
-- . Find products whose sales increased compared with the previous month.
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

--  Find the month in which each product achieved its highest sales.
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
       
-- . Find the top-selling product for every month.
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
--  Find the top-performing store for every month.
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
              
--  Find each store's percentage contribution to total company revenue.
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
       
-- Find each category's percentage contribution to total revenue.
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

--  Find customers contributing to the top 80% of total revenue.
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
                round(total_revenue/
                 sum(total_revenue)over() *100,2) as percentage_contri
                 from cal )t
                 where percentage_contri <= 80;

--  Find products contributing to the top 80% of total sales revenue.
select *
from(
with cal as
(select p.product_id,
       sum(si.quantity*si.unit_price) as total_revenue
       from products as p
	inner join sale_items as si
       on p.product_id=si.product_id
	group by p.product_id)
         select product_id,
                total_revenue,
                round(total_revenue/
                 sum(total_revenue)over() *100,2) as percentage_contri
                 from cal )t
                 where percentage_contri <= 80;
--  Identify products whose sales are above their category's average sales.
 select*
 from
 (with t as(select p.product_id,
                  p.category_id,
        sum(si.quantity*si.unit_price) total_sale
        from products as p
	inner join sale_items as si
       on p.product_id=si.product_id
       group by p.product_id,
                p.category_id)
                select product_id,
					   total_sale,
                       avg(total_sale)over(partition by category_id ) as avg_category_sale
                       from t) t1
                       
                       where total_sale  > avg_category_sale;

--  Find products whose selling price is above their category's average selling price.
select*
from
(with t as (select p.product_id,
                  p.category_id,
       sum(si.quantity*si.unit_price) as total_selling
       from products as p
	inner join sale_items as si
      on p.product_id=si.product_id
      group by p.product_id,
			   p.category_id)
                 select category_id,
                         product_id,
						total_selling,
                         avg(total_selling)over(partition by category_id) avg_selling
                         from t) t1
                         where total_selling > avg_selling;
       
--  Find products with high sales quantity but low inventory.
 select p.product_id,
		i.stock_quantity,
       sum(si.quantity) as sale_quantity
	from products as p
    inner join sale_items as si
        on p.product_id=si.product_id
	inner join inventory as i
       on p.product_id=i.product_id
        group by p.product_id,
                 i.stock_quantity
                        having sale_quantity > stock_quantity;
                        
--  Find products with low sales quantity but high inventory.
select p.product_id,
		i.stock_quantity as stock_quantity,
       sum(si.quantity) as sale_quantity
	from products as p
    inner join sale_items as si
        on p.product_id=si.product_id
	inner join inventory as i
       on p.product_id=i.product_id
        group by p.product_id,
                 i.stock_quantity
                        having sale_quantity < stock_quantity;
                        
--  Identify potentially overstocked products based on inventory and sales activity.
 with product_data as (select p.product_id,
		i.stock_quantity as stock,
       sum(si.quantity) as sale_quantity
	from products as p
    inner join sale_items as si
        on p.product_id=si.product_id
	inner join inventory as i
       on p.product_id=i.product_id
        group by p.product_id,
                 i.stock_quantity
                       )
                       select *from (
                       select product_id,
                              stock,
                              sale_quantity,
                              avg(stock)over() as avg_stock,
                              avg(sale_quantity)over() as avg_quantity
                              from product_data)t
                              where sale_quantity <avg_quantity and
                                    stock > avg_stock;
                       

--  Calculate inventory turnover for each product.
with data as (select p.product_id,
       round(sum(si.quantity*si.unit_price),2) as total_quantity_sold,
       sum(i.stock_quantity) as current_stock
from products as p
   inner join sale_items as  si
      on p.product_id=si.product_id
	inner join inventory as i
      on p.product_id=i.product_id
	group by p.product_id)
    select product_id,
           total_quantity_sold,
           current_stock,
           round(total_quantity_sold /
                 avg(current_stock)over(partition by product_id),2) as inventory_turnover
                 from data;
                 
--  Find products that require immediate replenishment based on stock and sales activity.
with product_data as (select p.product_id,
		p.category_id,
		i.stock_quantity as stock,
       sum(si.quantity) as sale_quantity,
       i.reorder_level 
	from products as p
    inner join sale_items as si
        on p.product_id=si.product_id
	inner join inventory as i
       on p.product_id=i.product_id
        group by p.product_id,
                 p.category_id,
                 i.stock_quantity,
                 i.reorder_level
                       )
                       select *from (
                       select product_id,
                              stock,
                              sale_quantity,
                              reorder_level,
                              avg(stock)over() as avg_stock,
                              avg(sale_quantity)over(partition by category_id) as avg_quantity
                              from product_data)t
                              where sale_quantity > avg_quantity and
                                    stock < reorder_level;
                                    
-- find the percentage of customers who made at least 2 purchases
with t as (select 
       c.customer_id ,
	   count(s.sale_id) total_purchases
       from customers as c
inner join sales as s
    on c.customer_id=s.customer_id
    group by c.customer_id
    having count(s.sale_id) >=2)
    ,
      total_cust as (select count(*) as repeat_customers,
            (select count(*) from customers) as total_customers
            from t
            )
            select 
					repeat_customers,
                    total_customers,
                    round(repeat_customers/total_customers*100 ,2)
                    as repeat_percentage
                    from total_cust;
                    
--  Customer purchase gap
-- For every customer, calculate the number of days between each purchase and their previous purchase. 
-- Then find the longest gap for each customer.
with calculation as (select c.customer_id,
                    s.sale_date as purchase_date
from customers as c
inner join sales as s
	   on c.customer_id=s.customer_id
group by c.customer_id,
         s.sale_date),
previous_purchase as (
		select  
        customer_id,
		purchase_date,
		lag(purchase_date)over(partition by customer_id 
			order by purchase_date asc) 
			as previous_purchase_date
			from calculation ),
gaps as(
select
customer_id,
datediff( purchase_date,previous_purchase_date) as purchase_gap
from previous_purchase
)
select customer_id,
       max(purchase_gap) as longest_gap
       from gaps
       group by customer_id;

--  Create a consolidated monthly sales report containing revenue, 
-- quantity sold, number of orders, average order value, and month-over-month growth.
with data as (select p.product_id,
      month(s.sale_date) as month,
      year(s.sale_date) as year,
      sum(si.quantity*si.unit_price) as monthly_revenue,
      sum(si.quantity) as total_quantity_sold,
      count(distinct s.sale_id) as number_of_order
      from products as p
inner join sale_items as si
   on p.product_id=si.product_id
inner join sales as s
  on s.sale_id=si.sale_id
   group by product_id,
          year(s.sale_date),
          month(s.sale_date)
  order by year,month),
             previous_month as( select product_id,
					month,year,
                    monthly_revenue,
                    total_quantity_sold,
                    number_of_order,
                    round(avg(monthly_revenue/number_of_order)over(),2) as avg_order_value,
                    lag(monthly_revenue)over(order by year,month) previous_revenue
                    from data)
                    select
                           year,
                           month,
                           monthly_revenue,
                           previous_revenue,
                           round(
                           (monthly_revenue-previous_revenue)/previous_revenue *100,2)as mom_growth
                           from previous_month;
                           
--  Create a product performance report containing sales quantity, revenue,
--  return quantity, return rate, current stock, inventory value, and product ranking.
with data as (select p.product_id,
	   sum(si.quantity) as sale_quantity,
       sum(si.quantity*si.unit_price) as sale_revenue,
       sum(r.quantity) as return_quantity,
       sum(p.cost_price*i.stock_quantity) as inventory_value,
       i.stock_quantity as current_stock
from products as p
    inner join sale_items as si
     on p.product_id=si.product_id
	inner join inventory as i
	on p.product_id=i.product_id
    inner join returns as r
    on p.product_id=r.product_id
group by p.product_id,i.stock_quantity 
)
                     select product_id,
                            sale_quantity,
                            sale_revenue,
                            return_quantity,
                            inventory_value,
                            round((sale_quantity/return_quantity) *100,2) as return_rate,
                            rank()over(partition by product_id) rn
                            from data;
    