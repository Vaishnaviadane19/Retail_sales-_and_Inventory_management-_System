USE retail_db;
-- V1. Create a Product Sales Summary View
-- Create a view that shows for every product:
-- product_id
-- product_name
-- category_id
-- total_quantity_sold
-- total_revenue
-- average selling price
create view product_summary as
select p.product_id,
       p.product_name,
	   p.category_id,
       sum(si.quantity)as total_quantity_sold,
       sum(si.quantity*si.unit_price) as total_revenue,
       round(sum(si.quantity*si.unit_price)/sum(si.quantity) ,2) as avg_selling_price
from products as p
   inner join sale_items as si
     on p.product_id=si.product_id
     group by p.product_id,
       p.product_name,
	   p.category_id;
select*from
product_summary
order by total_revenue desc
limit 5;

-- V2. Create a Customer Purchase Summary View
-- Create a view showing:
-- customer_id
-- customer name
-- total orders
-- total spending
-- average order value
-- first purchase date
-- latest purchase date
create view customer_purchase_summary as
select c.customer_id,
       concat(c.first_name, " ",c.last_name) as customer_name,
	   count(s.sale_id) as total_orders,
       sum(s.total_amount) as total_spending,
       round( sum(s.total_amount)/count( s.sale_id),2) as average_order_value,
       max(s.sale_date) as last_purchase_date,
       min(s.sale_date) as first_purchase_date
from customers as c
 inner join sales as s
  on c.customer_id=s.customer_id
group by c.customer_id,
         c.first_name,
         c.last_name;
select*
from customer_purchase_summary;

-- V3. Create an Inventory Monitoring View
-- Create a view showing:
-- product_id
-- product_name
-- store_id
-- current stock
-- reorder level
-- stock status
-- Classify products as:
-- OUT OF STOCK
-- LOW STOCK
-- NORMAL STOCK
-- using CASE.
create view inventory_summary as
select p.product_id,
	   p.product_name,
       i.store_id,
       i.stock_quantity as current_stock,
       i.reorder_level,
	   case
           when i.stock_quantity < i.reorder_level then
              'Low stock'
		  when  i.stock_quantity =0 then
              'Out of Stock'
		 else 'Normal stock'
		 end as stock_status
from products as p
  inner join inventory as i
   on p.product_id=i.product_id;
select*
from inventory_summary;


       