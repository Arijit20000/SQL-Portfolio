CREATE SCHEMA ECOMMERCE_SCHEMA;

CREATE TABLE ECOMMERCE_SCHEMA.CUSTOMERS(
    CUSTOMER_ID VARCHAR(100) PRIMARY KEY,
    CUSTOMER_NAME VARCHAR(50),
    CUSTOMER_ZIP_CODE_PREFIX INTEGER,
    CUSTOMER_CITY VARCHAR(70) ,
    CUSTOMER_STATE VARCHAR(50)
)

COPY ecommerce_schema.customers(CUSTOMER_ID,CUSTOMER_NAME,CUSTOMER_ZIP_CODE_PREFIX,CUSTOMER_CITY,CUSTOMER_STATE)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 2 Resources\Datasets\ecommerce\customers.csv'
DELIMITER ','
CSV HEADER;

-- SELECT * FROM ecommerce_schema.customers;


CREATE TABLE ecommerce_schema.PRODUCTS(
    PRODUCT_ID VARCHAR(60) PRIMARY KEY,
    PRODUCT_CATEGORY_NAME VARCHAR(100),
    PRODUCT_PRICE INTEGER,
    PRODUCT_WEIGHT_G INTEGER,
    PRODUCT_LENGTH_CM INTEGER,
    PRODUCT_HEIGHT_CM INTEGER,
    PRODUCT_WIDTH_CM INTEGER
);

COPY ecommerce_schema.products(PRODUCT_ID,PRODUCT_CATEGORY_NAME,PRODUCT_PRICE,PRODUCT_WEIGHT_G,PRODUCT_LENGTH_CM,PRODUCT_HEIGHT_CM,PRODUCT_WIDTH_CM)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 2 Resources\Datasets\ecommerce\products.csv'
DELIMITER ','
CSV HEADER;

-- SELECT * FROM ecommerce_schema.products;


CREATE TABLE ecommerce_schema.SUPPLIERS(
    SUPPLIER_ID VARCHAR(60) PRIMARY KEY,
    SUPPLIER_ZIP_CODE_PREFIX INTEGER,
    SUPPLIER_CITY VARCHAR(50),
    SUPPLIER_STATE VARCHAR(50)
)

COPY ecommerce_schema.suppliers(SUPPLIER_ID,SUPPLIER_ZIP_CODE_PREFIX,SUPPLIER_CITY,SUPPLIER_STATE)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 2 Resources\Datasets\ecommerce\suppliers.csv'
DELIMITER ','
CSV HEADER;

-- SELECT * FROM ecommerce_schema.suppliers;


CREATE TABLE ecommerce_schema.ORDERS(
    ORDER_ID VARCHAR(100) PRIMARY KEY,
    customer_id VARCHAR(100) REFERENCES ecommerce_schema.customers(customer_id),
    ORDER_STATUS VARCHAR(30),
    ORDER_PURCHASE_TIMESTAMP TIMESTAMP,
    ORDER_DELIVERED_CUSTOMER_DATE TIMESTAMP,
    ORDER_ESTIMATED_DELIVERY_DATE TIMESTAMP
);

COPY ecommerce_schema.orders(ORDER_ID,customer_id,ORDER_STATUS,ORDER_PURCHASE_TIMESTAMP,ORDER_DELIVERED_CUSTOMER_DATE,ORDER_ESTIMATED_DELIVERY_DATE)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 2 Resources\Datasets\ecommerce\orders.csv'
DELIMITER ','
CSV HEADER;

-- SELECT * FROM ecommerce_schema.orders;


CREATE TABLE ecommerce_schema.ORDER_REVIEWS(
    REVIEW_ID INTEGER PRIMARY KEY,
    order_id VARCHAR(100) REFERENCES ecommerce_schema.orders(order_id),
    REVIEW_SCORE SMALLINT,
    REVIEW_CREATION_DATE TIMESTAMP
);

COPY ecommerce_schema.order_reviews(REVIEW_ID,order_id,REVIEW_SCORE,REVIEW_CREATION_DATE)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 2 Resources\Datasets\ecommerce\order_reviews.csv'
DELIMITER ','
CSV HEADER;

-- SELECT * FROM ecommerce_schema.order_reviews;


CREATE TABLE ecommerce_schema.ORDER_ITEMS(
    ORDER_ID VARCHAR(100),
    ORDER_ITEM_ID INTEGER,
    product_id VARCHAR(100) REFERENCES ecommerce_schema.products(product_id),
    SHIPPING_LIMIT_DATE TIMESTAMP,
    PRICE FLOAT,
    FREIGHT_VALUE FLOAT,
    PRIMARY KEY(order_id, ORDER_ITEM_ID)
);

COPY ecommerce_schema.order_items(ORDER_ID,ORDER_ITEM_ID,product_id,SHIPPING_LIMIT_DATE,PRICE,FREIGHT_VALUE)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 2 Resources\Datasets\ecommerce\order_items.csv'
DELIMITER ','
CSV HEADER;

-- SELECT * FROM ecommerce_schema.order_items;


CREATE TABLE ecommerce_schema.ORDER_PAYMENTS(
    ORDER_ID VARCHAR(100),
    PAYMENT_SEQUENTIAL SMALLINT,
    PAYMENT_TYPE VARCHAR(30),
    PAYMENT_INSTALLMENTS SMALLINT,
    PAYMENT_VALUE FLOAT,
    PRIMARY KEY(ORDER_ID,PAYMENT_SEQUENTIAL)
);

COPY ecommerce_schema.ORDER_PAYMENTS(ORDER_ID,PAYMENT_SEQUENTIAL,PAYMENT_TYPE,PAYMENT_INSTALLMENTS,PAYMENT_VALUE)
FROM 'D:\Technologies\Code\PostgresSQL\Coursera\Master-SQL-for-Data-Analysis-main\Level 2 Resources\Datasets\ecommerce\order_payments.csv'
DELIMITER ','
CSV HEADER;

-- SELECT * FROM ecommerce_schema.order_payments;

-----------------------------------------------------------(ANALYSIS)-------------------------------------------------------->

---------------<<COMBINING DATA FROM MULTIPLE TABLES>>---------------
SELECT OI.order_id, OI.order_item_id, OI.price, P.product_id, P.product_category_name --Q4
FROM ecommerce_schema.order_items AS OI
INNER JOIN ecommerce_schema.products AS P
ON OI.product_id = P.product_id
WHERE price > 3000
ORDER BY order_id, order_item_id;


SELECT O.order_id, O.order_status, OI.order_item_id, OI.price, P.product_id, P.product_category_name --Q5
FROM ecommerce_schema.orders AS O
INNER JOIN ecommerce_schema.order_items AS OI 
ON O.order_id = OI.order_id
INNER JOIN ecommerce_schema.products AS P
ON OI.product_id = P.product_id
WHERE order_status = 'shipped' AND price BETWEEN 50 AND 60
ORDER BY order_id, order_item_id;


SELECT P.product_id, P.product_category_name, OI.order_id, OI.order_item_id, OI.price  --Q6
FROM ecommerce_schema.products AS P
LEFT JOIN ecommerce_schema.order_items AS OI
ON P.product_id = OI.product_id
WHERE product_category_name = 'art'
ORDER BY order_id;

---------------<<SUBQUERIES>>---------------
SELECT product_id, product_category_name, product_price --Q7
FROM ecommerce_schema.products
WHERE (product_category_name = 'art' OR product_category_name = 'perfumery') AND product_price < 
(
    SELECT avg(product_price) 
    FROM ecommerce_schema.products
);

SELECT product_id, product_category_name, product_price --Q7 
FROM ecommerce_schema.products
WHERE product_category_name IN ('art', 'perfumery') AND
 product_price <
 (
 SELECT AVG(product_price)
 FROM ecommerce_schema.products
 );


SELECT customer_id ,customer_name --Q8
FROM ecommerce_schema.customers
WHERE customer_id IN
(
    SELECT customer_id
    FROM ecommerce_schema.orders
    WHERE order_id IN
    (
        SELECT order_id
        FROM ecommerce_schema.order_items
        WHERE product_id IN
        (
            SELECT product_id
            FROM ecommerce_schema.products
            WHERE product_category_name = 'art'
        )
    AND price > 120    
    )
AND order_status = 'delivered'    
);

---------------<<CONDITIONAL LOGIC(CASE)>>---------------
SELECT order_id, review_score, --Q9
CASE
WHEN review_score = 1 THEN 'VERY DISSATISFIED'
WHEN review_score = 2 THEN 'DISSATISFIED'
WHEN review_score = 3 THEN 'NEUTRAL'
WHEN review_score = 4 THEN 'SATISFIED'
WHEN review_score = 5 THEN 'VERY SATISFIED'
ELSE 'INVALID'
END AS FEEDBACK
FROM ecommerce_schema.order_reviews;


SELECT product_id, product_category_name, product_price, --Q10
CASE 
WHEN product_price <= 50 THEN 'LOW PRICE'
WHEN product_price > 50 AND product_price < 100 THEN 'MEDIUM PRICE'
WHEN product_price > 100 THEN 'HIGH PRICE'
ELSE 'INVALID'
END AS PRICE_CATEGORY
FROM ecommerce_schema.products;


SELECT --Q11
CASE
WHEN product_price <= 50 THEN 'LOW PRICE'
WHEN product_price > 50 AND product_price < 100 THEN 'MEDIUM PRICE'
ELSE 'HIGH PRICE'
END AS PRICE_CATEGORY,
count(DISTINCT product_id)
FROM ecommerce_schema.products
GROUP BY PRICE_CATEGORY;

---------------<<WINDOW FUNCTIONS>>---------------
SELECT product_id, product_category_name ,product_price, avg(product_price) --Q12
OVER
(
    PARTITION BY product_category_name
) 
AS CATEGORY_AVG
FROM ecommerce_schema.products
WHERE product_price IS NOT NULL
ORDER BY product_price DESC;


SELECT *
FROM
(
    SELECT product_id, product_category_name, product_weight_g, row_number() --Q13 (row_number() is an inbuilt function)
    OVER
    (
        PARTITION BY product_category_name
        ORDER BY product_weight_g DESC
    ) AS RANKING
    FROM ecommerce_schema.products
    WHERE product_price IS NOT NULL
) AS T
WHERE RANKING <= 5;

---------------<<SIMPLIFY QUERIES(VIEWS,CTE)>>---------------
CREATE VIEW ecommerce_schema.customers_shipped_vw AS --Q14 (MADE A MISTAKE. DID 'Shipped' INSTED OF 'shipped')
(
    SELECT C.customer_id, C.customer_name, C.customer_city, O.order_status
    FROM ecommerce_schema.customers AS C
    INNER JOIN ecommerce_schema.orders AS O
    ON C.customer_id = O.customer_id
    WHERE O.order_status = 'Shipped'
);

SELECT * FROM ecommerce_schema.customers_shipped_vw;

CREATE OR REPLACE VIEW ecommerce_schema.customers_shipped_vw AS --Q14 (CORRECTED QUERY. SYNTAX FOR UPDATING VIEWS)
(
    SELECT C.customer_id, C.customer_name, C.customer_city, O.order_status
    FROM ecommerce_schema.customers AS C
    INNER JOIN ecommerce_schema.orders AS O
    ON C.customer_id = O.customer_id
    WHERE O.order_status = 'shipped'
);


WITH PRODUCT_CATEGORY_CTE AS --Q15
(
    SELECT product_id, product_category_name, product_price, row_number()
    OVER
    (
        PARTITION BY product_category_name
        ORDER BY product_price DESC
    ) AS RANKING
    FROM ecommerce_schema.products
    WHERE product_price IS NOT NULL
) 
SELECT * FROM PRODUCT_CATEGORY_CTE
WHERE RANKING <= 3