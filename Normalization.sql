--retail order processing system
CREATE Database RetailOrderSystem;
Use RetailOrderSystem;

CREATE SCHEMA retail;

CREATE TABLE DenormalizedOrders(
Order_ID INT,
Order_Date DATE,
Customer_Id INT,
Customer_Name Varchar(100),
Customer_Email Varchar(100),
Customer_Phone Varchar(100),
Customer_Address Varchar(100),
Item_Id int,
Product_Id int,
Product_Name varchar(100),
Category_Id int,
Category_Name varchar(100),
Quantity int,
Unit_Price Decimal(10,2),
Subtotal Decimal(10,2)
);
select * from DenormalizedOrders;

--Inserting values
INSERT INTO DenormalizedOrders VALUES
(1001, '2023-01-15', 501, 'John Smith', 'john@example.com', '555-0101', 
 '123 Main St, Anytown', 1, 101, 'Wireless Headphones', 5, 'Electronics', 2, 59.99, 119.98),
(1001, '2023-01-15', 501, 'John Smith', 'john@example.com', '555-0101', 
 '123 Main St, Anytown', 2, 203, 'Coffee Mug', 12, 'Kitchenware', 1, 12.50, 12.50),
(1002, '2023-01-16', 502, 'Sarah Johnson', 'sarah@example.com', '555-0102', 
 '456 Oak Ave, Somewhere', 1, 105, 'Bluetooth Speaker', 5, 'Electronics', 1, 89.99, 89.99),
(1003, '2023-01-17', 501, 'John Smith', 'john@example.com', '555-0101', 
 '123 Main St, Anytown', 1, 203, 'Coffee Mug', 12, 'Kitchenware', 3, 12.50, 37.50);
--1.Customer information repeated for eachorders and items
--2.Product information repeated for each order
--3.category information is repeated for each products
--4.subtotal is calculated field(voilated 1NF)
--5.Difficult to maintain - chaning a product name requires multiple updates

--for converting it into 1NF we have to:
--step1: remove calculated fields(subtotal)
--step2: each row is uniquely identified

CREATE TABLE Orders_INF(
Order_ID INT,
Order_Date DATE,
Customer_Id INT,
Customer_Name Varchar(100),
Customer_Email Varchar(100),
Customer_Phone Varchar(100),
Customer_Address Varchar(100),
Item_Id int,
Product_Id int,
Product_Name varchar(100),
Category_Id int,
Category_Name varchar(100),
Quantity int,
Unit_Price Decimal(10,2),
PRIMARY KEY (order_id,item_id)--composite key
);

INSERT INTO Orders_INF
SELECT Order_Id,Order_Date,Customer_Id,
Customer_Name,Customer_Email,Customer_Phone,
Customer_Address,Item_Id,Product_Id,Product_Name,Category_Id,
Category_Name,Quantity,Unit_Price FROM DenormalizedOrders;

Select *from Orders_INF;

--2NF
--It should be in 1NF
--All non key attributes full dependent on the entire primary key

-- Creating tables for entities 
-- Customer Table 
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100),
    phone NVARCHAR(20),
    address NVARCHAR(200)
);



-- Categories table
    CREATE TABLE Categories (
    category_id INT PRIMARY KEY,
    category_name NVARCHAR(50) NOT NULL
);

-- Products Table 
    CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name NVARCHAR(100) NOT NULL,
    category_id INT FOREIGN KEY REFERENCES Categories(category_id),
    unit_price DECIMAL(10,2)
);

-- Order table 
    CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INT FOREIGN KEY REFERENCES Customers(customer_id)
);
-- Orders item table 
    CREATE TABLE OrderItems (
    order_id INT,
    item_id INT,
    product_id INT FOREIGN KEY REFERENCES Products(product_id),
    quantity INT NOT NULL,
    PRIMARY KEY (order_id, item_id)
);

--Inserting values in above table

    INSERT INTO Customers
SELECT DISTINCT Customer_Id, Customer_Name, Customer_Email, 
                Customer_Phone, Customer_Address
FROM Orders_INF;

INSERT INTO Categories
SELECT DISTINCT Category_Id, Category_Name
FROM Orders_INF;

INSERT INTO Products
SELECT DISTINCT Product_Id, Product_Name, Category_Id, Unit_Price
FROM Orders_INF;
    
    INSERT INTO Orders
SELECT DISTINCT Order_Id, Order_Date, Customer_Id
FROM Orders_INF;

INSERT INTO OrderItems
SELECT Order_Id, Item_Id, Product_Id, Quantity
FROM Orders_INF;


 Select * FROM Customers;
 Select * FROM Categories;
 Select * FROM Products;
 Select * FROM Orders;
 Select * FROM OrderItems;

 -- for converting above table into 3NF 
 -- they should be in 2NF
 -- No transitive dpendencies)

 -- Create table for Product inventory 
 -- Create table for Customer Status 