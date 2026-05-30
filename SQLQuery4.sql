-- Q1: What data type would you use for a product's weight (e.g., 2.5 kg)?

weight decimal(5,3)  12345.999

-- Q2: In the sales.stores table, the zip_code is VARCHAR(5). Why not use INT?

zip_code uses VARCHAR(5) because zip codes may contain leading zeros and are not used for mathematical calculations.

-- Q3: Look at sales.orders.order_status. The comment says 1=Pending,2=Processing,3=Rejected,4=Completed.
--     Is TINYINT a good choice? Why not use INT?

select * from [sales].[orders]
--yes, tinyint is a good choice

-- Q4: If you add a CHECK constraint that rating must be BETWEEN 1 AND 5, what happens if you try to INSERT rating = 0?

the database will reject the insert operation and return an error because 0 does not satisfy the condition BETWEEN 1 AND 5.

-- Q5: Why does sales.staffs have UNIQUE constraint on email but not on phone?

sales.staffs has a UNIQUE constraint on email because each staff member should have a different email address for identification and login purposes.

Phone numbers do not have a UNIQUE constraint because multiple staff members may share the same phone number, such as a home phone or office contact number.

-- SECTION B: DDL (CREATE, ALTER, DROP)

-- Q6: Create a new table called sales.loyalty_programs with the following columns:
--     - program_id (INT, auto-increment starting 1, PRIMARY KEY)
--     - program_name (VARCHAR(100), NOT NULL, UNIQUE)
--     - discount_rate (DECIMAL(3,2), NOT NULL, DEFAULT 0.05, CHECK between 0.00 and 0.50)
--     - start_date (DATE, NOT NULL, DEFAULT GETDATE())
--     - end_date (DATE, NULL)

-- Q6: Create table

CREATE TABLE sales.loyalty_programs (
    program_id INT IDENTITY(1,1) PRIMARY KEY,

    program_name VARCHAR(100) NOT NULL UNIQUE,

    discount_rate DECIMAL(3,2) NOT NULL
        DEFAULT 0.05
        CHECK (discount_rate BETWEEN 0.00 AND 0.50),

    start_date DATE NOT NULL DEFAULT GETDATE(),

    end_date DATE NULL
);


-- Q7: Add new column in customers table

ALTER TABLE sales.customers
ADD loyalty_program_id INT NULL;


-- Q8: Add Foreign Key Constraint

ALTER TABLE sales.customers
ADD CONSTRAINT FK_customers_loyalty_program
FOREIGN KEY (loyalty_program_id)
REFERENCES sales.loyalty_programs(program_id);

-- Q7: Add a new column 'loyalty_program_id' (INT, NULL) to the sales.customers table.

    alter table sales.customers
    add [loyalty_program_id] INT null;




-- Q8: Add a FOREIGN KEY constraint to sales.customers.loyalty_program_id that references 
--     sales.loyalty_programs.program_id.

ALTER TABLE sales.customers
ADD CONSTRAINT FK_customers_loyalty_program
FOREIGN KEY (loyalty_program_id)
REFERENCES sales.loyalty_programs(program_id);

-- Q9: Change the data type of sales.customers.zip_code from VARCHAR(5) to VARCHAR(10).

    ALTER TABLE sales.customers
    ALTER COLUMN zip_code VARCHAR(10);

-- Q10: Drop the column 'birth_date' from sales.customers (first add it if it doesn't exist, then drop it).

   alter table sales.customers
   add birth_date date null;


   alter table sales.customers
   drop column  birth_date

   -- Q11: Create a new table production.product_reviews with appropriate columns and constraints:
--      - review_id (PK, auto-increment)
--      - product_id (FK to production.products)
--      - customer_id (FK to sales.customers)
--      - rating (TINYINT, 1-5)
--      - review_text (VARCHAR(1000))
--      - review_date (DATE, default today)


   CREATE TABLE production.product_reviews (
    review_id INT IDENTITY(1,1) PRIMARY KEY,

    product_id INT NOT NULL,

    customer_id INT NOT NULL,

    rating TINYINT NOT NULL
        CHECK (rating BETWEEN 1 AND 5),

    review_text VARCHAR(1000) NULL,

    review_date DATE NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT FK_product_reviews_product
        FOREIGN KEY (product_id)
        REFERENCES production.products(product_id),

    CONSTRAINT FK_product_reviews_customer
        FOREIGN KEY (customer_id)
        REFERENCES sales.customers(customer_id)
);

-- Q12: Insert a new brand called 'Santa Cruz' into production.brands.

SELECT *
FROM production.brands;
        SELECT * FROM production.brands;
-- Q13: Insert three new categories at once: 'Mountain', 'Road', 'Hybrid'.

 SELECT * FROM production.categories;
 INSERT INTO production.categories
 (category_name)
 VALUES ('Mountain'), ('Road'), ('Hybrid')

 -- Q14: Insert a new product with the following details:
--      product_name = 'Santa Cruz Bronson'
--      brand_id = (the brand_id of 'Santa Cruz' from Q12)
--      category_id = (category_id of 'Mountain' from Q13)
--      model_year = 2025
--      list_price = 4299.99

INSERT INTO production.products (
    product_name,
    brand_id,
    category_id,
    model_year,
    list_price
)
VALUES (
    'Santa Cruz Bronson',
    (
        SELECT TOP 1 brand_id
        FROM production.brands
        WHERE brand_name = 'Santa Cruz'
    ),
    (
        SELECT TOP 1 category_id
        FROM production.categories
        WHERE category_name = 'Mountain'
    ),
    2025,
    4299.99
);

-- Q15: Copy all customers from California (state = 'CA') into a new table called sales.ca_customers_backup.
--      (Create the table first with the same structure as sales.customers)

SELECT *
INTO sales.ca_customers_backup
FROM sales.customers
WHERE 1 = 0;
SELECT *
INTO sales.ca_customers_backup
FROM sales.customers
WHERE state = 'CA';

-- Q16: Update the phone number of customer with customer_id = 10 to '(555) 123-4567'.
UPDATE sales.customers
SET phone = '(555) 123-4567'
WHERE customer_id = 10;

SELECT
    customer_id,
    first_name,
    last_name,
    phone
FROM sales.customers
WHERE customer_id = 10;

-- Q17: Increase the list price of all products in the 'Road' category by 8%.

UPDATE p
SET p.list_price = p.list_price * 1.08
FROM production.products p
JOIN production.categories c
    ON p.category_id = c.category_id
WHERE c.category_name = 'Road';

-- Q18: Mark all orders that have status = 4 (Completed) and shipped_date IS NULL 
--      to set shipped_date = order_date + 3 days.
UPDATE sales.orders
SET shipped_date = DATEADD(day, 3, order_date)
WHERE order_status = 4
  AND shipped_date IS NULL;

-- Q19: Set the manager_id of all staffs working at store_id = 1 to staff_id = 5 
--      (assume staff_id 5 is the manager of that store).

UPDATE sales.staffs
SET manager_id = 5
WHERE store_id = 1;

-- Q20: Update the discount for order_items where order_id = 100 and item_id = 2 to 0.15 (15%).

UPDATE sales.order_items
SET discount = 0.15
WHERE order_id = 100
  AND item_id = 2;

  - --Q21: Delete the brand 'Santa Cruz' you inserted in Q12.

  DELETE FROM production.brands
WHERE brand_name = 'Santa Cruz';

-- Q22: Delete all order_items that have quantity = 0.

Delete from sales.order_items
where quantity =0;


-- Q23: Delete all customers who have never placed an order (use subquery with NOT EXISTS).

DELETE FROM sales.customers
WHERE NOT EXISTS (
    SELECT 1
    FROM sales.orders o
    WHERE o.customer_id = sales.customers.customer_id
);
-- Q24: Delete all products that have list_price > 10000 and model_year < 2020.

Delete from production.products
where list_price>10000 and model_year<2020

-- Q25: Delete the loyalty_programs table you created in Q6 (clean up).

DROP TABLE sales.loyalty_programs;
-- ================================================================================
-- SECTION F: COMBINED & CHALLENGE QUESTIONS
-- ================================================================================

-- Q26: Write a single transaction that:
--      1. Creates a new store called 'Downtown LA'
--      2. Adds 3 new staff members to that store
--      3. Inserts 100 units of product_id = 1 into stocks for that store
--      (ROLLBACK if any step fails)


    INSERT INTO sales.stores
    (store_name, phone, email, street, city, state, zip_code)
    VALUES
    ('Downtown LA', NULL, NULL, NULL, 'Los Angeles', 'CA', '90001');

    DECLARE @store_id INT = SCOPE_IDENTITY();

    INSERT INTO sales.staffs
    (first_name, last_name, email, active, store_id, manager_id)
    VALUES
    ('John', 'Smith', 'john@store.com', 1, @store_id, NULL),
    ('Sara', 'Jones', 'sara@store.com', 1, @store_id, NULL),
    ('Mike', 'Brown', 'mike@store.com', 1, @store_id, NULL);

    INSERT INTO production.stocks
    (store_id, product_id, quantity)
    VALUES
    (@store_id, 1, 100);

    

-- Q27: Change the schema of sales.order_items: add a new column 'tax_amount' DECIMAL(8,2) DEFAULT 0.00,
--      then update it to be (list_price * quantity * discount * 0.08) for all existing rows.
ALTER TABLE sales.order_items
ADD tax_amount DECIMAL(8,2) DEFAULT 0.00;

UPDATE sales.order_items
SET tax_amount =
    list_price * quantity * discount * 0.08;

-- Q28: Identify and delete duplicate email addresses in sales.customers (keeping the smallest customer_id).

DELETE c1
FROM sales.customers c1
WHERE EXISTS (
    SELECT 1
    FROM sales.customers c2
    WHERE c1.email = c2.email
      AND c1.customer_id > c2.customer_id
);

-- Q29: Archive all orders from year 2020 or older: 
--      Insert them into a new table sales.orders_archive, then delete from sales.orders.

SELECT *
INTO sales.orders_archive
FROM sales.orders
WHERE 1 = 0;

INSERT INTO sales.orders_archive
SELECT *
FROM sales.orders
WHERE YEAR(order_date) <= 2020;

DELETE FROM sales.orders
WHERE YEAR(order_date) <= 2020;


-- Q30: Add a CHECK constraint to production.products ensuring list_price >= 0 AND model_year BETWEEN 1900 AND YEAR(GETDATE())+1.

ALTER TABLE production.products
ADD CONSTRAINT CK_products_price_year
CHECK (
    list_price >= 0
    AND model_year BETWEEN 1900 AND YEAR(GETDATE()) + 1
);