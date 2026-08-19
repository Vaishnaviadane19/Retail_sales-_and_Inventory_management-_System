
-- Retail Sales & Inventory Analytics System
create database retail_db;
use retail_db;
DROP TABLE IF EXISTS returns, purchase_order_items, purchase_orders, inventory, sale_items, sales, employees, customers, products, suppliers, categories, stores;

CREATE TABLE stores (
 store_id INT PRIMARY KEY,
 store_name VARCHAR(100) NOT NULL,
 city VARCHAR(100),
 state VARCHAR(100),
 store_type VARCHAR(50),
 opening_date DATE,
 status VARCHAR(20)
);
drop table stores;

CREATE TABLE categories (
 category_id INT PRIMARY KEY,
 category_name VARCHAR(100) NOT NULL,
 department VARCHAR(100)
);
drop table categories;

CREATE TABLE suppliers (
 supplier_id INT PRIMARY KEY,
 supplier_name VARCHAR(150) NOT NULL,
 email VARCHAR(150),
 phone VARCHAR(30),
 city VARCHAR(100),
 state VARCHAR(100),
 registered_date DATE,
 status VARCHAR(20)
);

CREATE TABLE products (
 product_id INT PRIMARY KEY,
 product_name VARCHAR(200) NOT NULL,
 category_id INT NOT NULL,
 supplier_id INT NOT NULL,
 unit VARCHAR(30),
 cost_price DECIMAL(12,2),
 selling_price DECIMAL(12,2),
 reorder_level INT,
 status VARCHAR(20),
 CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
 CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);
drop table products;

CREATE TABLE customers (
 customer_id INT PRIMARY KEY,
 first_name VARCHAR(80) NOT NULL,
 last_name VARCHAR(80),
 email VARCHAR(150),
 phone VARCHAR(30),
 city VARCHAR(100),
 state VARCHAR(100),
 registration_date DATE,
 customer_segment VARCHAR(50)
);
drop table customers;

CREATE TABLE employees (
 employee_id INT PRIMARY KEY,
 first_name VARCHAR(80) NOT NULL,
 last_name VARCHAR(80),
 store_id INT NOT NULL,
 job_role VARCHAR(80),
 salary DECIMAL(12,2),
 joining_date DATE,
 experience_years DECIMAL(4,1),
 CONSTRAINT fk_employees_store FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE sales (
 sale_id INT PRIMARY KEY,
 sale_date DATE NOT NULL,
 store_id INT NOT NULL,
 customer_id INT,
 employee_id INT NOT NULL,
 subtotal DECIMAL(14,2),
 discount_amount DECIMAL(14,2),
 tax_amount DECIMAL(14,2),
 total_amount DECIMAL(14,2),
 payment_method VARCHAR(30),
 sale_status VARCHAR(30),
 CONSTRAINT fk_sales_store FOREIGN KEY (store_id) REFERENCES stores(store_id),
 CONSTRAINT fk_sales_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
 CONSTRAINT fk_sales_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);


CREATE TABLE sale_items (
 sale_id INT NOT NULL,
 line_no INT NOT NULL,
 product_id INT NOT NULL,
 quantity INT NOT NULL,
 unit_price DECIMAL(12,2),
 discount_amount DECIMAL(12,2),
 line_total DECIMAL(14,2),
 PRIMARY KEY (sale_id, line_no),
 CONSTRAINT fk_sale_items_sale FOREIGN KEY (sale_id) REFERENCES sales(sale_id),
 CONSTRAINT fk_sale_items_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE inventory (
 store_id INT NOT NULL,
 product_id INT NOT NULL,
 stock_quantity INT NOT NULL,
 reorder_level INT,
 reserved_quantity INT,
 last_updated DATE,
 PRIMARY KEY (store_id, product_id),
 CONSTRAINT fk_inventory_store FOREIGN KEY (store_id) REFERENCES stores(store_id),
 CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE purchase_orders (
 purchase_order_id INT PRIMARY KEY,
 order_date DATE NOT NULL,
 supplier_id INT NOT NULL,
 store_id INT NOT NULL,
 expected_delivery_date DATE,
 status VARCHAR(30),
 CONSTRAINT fk_po_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
 CONSTRAINT fk_po_store FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE purchase_order_items (
 purchase_order_id INT NOT NULL,
 line_no INT NOT NULL,
 product_id INT NOT NULL,
 quantity INT NOT NULL,
 unit_cost DECIMAL(12,2),
 line_total DECIMAL(14,2),
 PRIMARY KEY (purchase_order_id, line_no),
 CONSTRAINT fk_poi_order FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(purchase_order_id),
 CONSTRAINT fk_poi_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE returns (
 return_id INT PRIMARY KEY,
 sale_id INT NOT NULL,
 product_id INT NOT NULL,
 quantity INT NOT NULL,
 refund_amount DECIMAL(14,2),
 return_date DATE,
 reason VARCHAR(150),
 resolution VARCHAR(50),
 CONSTRAINT fk_returns_sale FOREIGN KEY (sale_id) REFERENCES sales(sale_id),
 CONSTRAINT fk_returns_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Helpful indexes for analytics and joins
CREATE INDEX idx_sales_date ON sales(sale_date);
CREATE INDEX idx_sales_store ON sales(store_id);
CREATE INDEX idx_sales_customer ON sales(customer_id);
CREATE INDEX idx_sale_items_product ON sale_items(product_id);
CREATE INDEX idx_inventory_product ON inventory(product_id);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_supplier ON products(supplier_id);
CREATE INDEX idx_returns_sale ON returns(sale_id);
select*from products;



select*from purchase_orders;

SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';
USE retail_db;

LOAD DATA LOCAL INFILE 'D:\SQL\SQL Project1\Retail_data\customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    state,
    registration_date
);
select count(*)from customers;
select count(*) from stores;
select count(*) from categories;
select count(*) from suppliers;
select count(*) from products;
select count(*) from employees;
select count(*) from sales;
select count(*) from sale_items;
select count(*) from purchase_orders;
select count(*) from purchase_order_items;
select count(*) from Inventory;
select count(*) from returns;

SET GLOBAL LOCAL_INFILE=ON;
LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/sales.csv'
INTO TABLE sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    sale_id	,
    sale_date,
	store_id,customer_id,employee_id,subtotal,	discount_amount,
    tax_amount,	total_amount,payment_method	,sale_status
);

show variables like 'secure_file_priv';
show variables like 'local_infile';


