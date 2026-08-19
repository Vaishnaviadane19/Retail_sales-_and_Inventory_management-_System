use retail_db;
-- Get Customer Purchase History
delimiter //
create procedure purchase_history(in P_customer_id int)
begin
select
   s.sale_id as order_id,
   s.sale_date as order_date,
   count(distinct si.product_id) as products,
   sum(si.quantity) as quantity,
   s.total_amount as order_amount
from sales as s
inner join sale_items as si
    on s.sale_id=si.sale_id
    where s.customer_id=p_customer_id
group by s.sale_id,
             s.sale_date,
             s.total_amount;
end //
delimiter ;
drop procedure purchase_history;
call purchase_history(5);
select*from sales;

-- SP2. Get Product Sales Between Two Dates
-- Parameters:
-- product_id
-- start_date
-- end_date
-- Return:
-- quantity sold
-- revenue
-- number of orders
delimiter //
create procedure specific_period_sale(in P_product_id int,
                               p_start_date date,p_last_date date)
begin
select p.product_id,
    sum(si.quantity) as quantity_sold,
    sum(si.quantity*si.unit_price) as revenue,
    count( distinct s.sale_id) as number_of_orders
from products as p
  inner join sale_items as si
  on p.product_id=si.product_id
  inner join sales as s
  on si.sale_id=s.sale_id
WHERE si.product_id = p_product_id
      AND s.sale_date BETWEEN p_start_date AND p_last_date
 group by p.product_id;
 end //
 delimiter ;
 drop procedure specific_period_sale;
 call specific_period_sale(1, '2026-01-01','2026-03-31');
 
 -- SP3. Generate Monthly Sales Report
-- Parameters:
-- year
-- month
-- Return:
-- total revenue
-- quantity sold
-- number of orders
-- average order value
delimiter //
create procedure monthly_sale_report( in P_year int ,
                                          P_month int )
begin
select  
year(s.sale_date),
month(s.sale_date),
 sum(si.quantity*si.unit_price) as total_revenue,
 sum(si.quantity) as total_quantity_sold,
 count(distinct s.sale_id) as number_of_orders,
 round(sum(si.quantity*si.unit_price)/count(distinct s.sale_id),2) as avg_order_val
from sales as s
inner join sale_items as si
  on s.sale_id=si.sale_id
 where year(s.sale_date)=P_year and
 month(s.sale_date)=P_month
 group by s.sale_id;
 end //
 delimiter ;
 drop procedure monthly_sale_report;
 call monthly_sale_report(2026,6);
 
 -- Create a procedure that accepts: that accepts store_id and disply products wo needs replenishmnets
 delimiter //
 create procedure replenishment_products(in P_store_id int)
 begin
 select i.product_id,
        i.stock_quantity as current_stock,
        i.reorder_level,
        sum(si.quantity) as quantity_sold
		
        from inventory as i
	left join sale_items as si
    on si.product_id=i.product_id
    where P_store_id=i.store_id
    group by i.product_id,
    i.stock_quantity,i.reorder_level
    having i.stock_quantity < i.reorder_level;
end //
delimiter ;
call replenishment_products(1);
    
        
        
    


   
   