-- E-COMMERCE PROJECT — ALL 9 TABLE CREATION SCRIPTS
-- TABLE 1: customers
CREATE TABLE customers(
   customer_id VARCHAR(50),
   customer_unique_id VARCHAR(50),
   customer_zip_code_prefix INTEGER,
   customer_city VARCHAR(100),
   customer_state VARCHAR(5)
);

SELECT * FROM customers;

-- TABLE 2: geolocation
CREATE TABLE geolocation(
   geolocation_zip_code_prefix INTEGER,
   geolocation_lat NUMERIC(10,6),
   geolocation_lng NUMERIC(10,6),
   geolocation_city VARCHAR(100),
   geolocation_state VARCHAR(5)
);

SELECT * FROM geolocation;

-- TABLE 3: order_items
CREATE TABLE order_items(
   order_id VARCHAR(50),
   order_item_id INTEGER,
   product_id VARCHAR(50),
   seller_id VARCHAR(50),
   shipping_limit_date TIMESTAMP,
   price NUMERIC(10,6),
   freight_value NUMERIC(10,6)
);

SELECT * From order_items;

-- TABLE 4: order_payments
CREATE TABLE order_payments (
    order_id              VARCHAR(50),
    payment_sequential    INTEGER,
    payment_type          VARCHAR(30),
    payment_installments  INTEGER,
    payment_value         NUMERIC(10,2)
);

SELECT* FROM order_payments;

-- TABLE 5: order_reviews
CREATE TABLE order_reviews (
    review_id                VARCHAR(50),
    order_id                 VARCHAR(50),
    review_score             INTEGER,
    review_comment_title     TEXT,
    review_comment_message   TEXT,
    review_creation_date     TIMESTAMP,
    review_answer_timestamp  TIMESTAMP
);

SELECT * FROM order_reviews;

-- TABLE 6: orders  ← MAIN TABLE (joins to all others)
CREATE TABLE orders (
    order_id                       VARCHAR(50),
    customer_id                    VARCHAR(50),
    order_status                   VARCHAR(30),
    order_purchase_timestamp       TIMESTAMP,
    order_approved_at              TIMESTAMP,
    order_delivered_carrier_date   TIMESTAMP,
    order_delivered_customer_date  TIMESTAMP,
    order_estimated_delivery_date  TIMESTAMP
);

SELECT * FROM orders;

-- TABLE 7: products
CREATE TABLE products (
    product_id                  VARCHAR(50),
    product_category_name       VARCHAR(100),
    product_name_lenght         INTEGER,
    product_description_lenght  INTEGER,
    product_photos_qty          INTEGER,
    product_weight_g            INTEGER,
    product_length_cm           INTEGER,
    product_height_cm           INTEGER,
    product_width_cm            INTEGER
);

SELECT * FROM products;

-- TABLE 8: sellers
CREATE TABLE sellers (
    seller_id               VARCHAR(50),
    seller_zip_code_prefix  INTEGER,
    seller_city             VARCHAR(100),
    seller_state            VARCHAR(5)
);

SELECT * FROM sellers;

-- TABLE 9: category_translation
CREATE TABLE category_translation (
    product_category_name         VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

SELECT * FROM category_translation;

-- all tables rows count 
SELECT 'customers'           AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'geolocation',                        COUNT(*) FROM geolocation
UNION ALL
SELECT 'order_items',                        COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments',                     COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews',                      COUNT(*) FROM order_reviews
UNION ALL
SELECT 'orders',                             COUNT(*) FROM orders
UNION ALL
SELECT 'products',                           COUNT(*) FROM products
UNION ALL
SELECT 'sellers',                            COUNT(*) FROM sellers
UNION ALL
SELECT 'category_translation',              COUNT(*) FROM category_translation
ORDER BY table_name;