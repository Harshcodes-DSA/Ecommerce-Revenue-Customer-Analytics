# Data dictionary

Eight PostgreSQL source tables. Types below are taken from the original CREATE TABLE statements. Logical grains are analytical expectations, not enforced primary-key constraints.
## customers
One order-associated customer ID; customer_unique_id links repeat purchases.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `customer_id` | `VARCHAR(50)` | Order-associated customer identifier |
| `customer_unique_id` | `VARCHAR(50)` | Persistent customer identifier |
| `customer_zip_code_prefix` | `INT` | Customer zip code prefix |
| `customer_city` | `VARCHAR(100)` | Customer city |
| `customer_state` | `VARCHAR(10)` | Customer state |
## orders
One order ID; lifecycle timestamps and status.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `order_id` | `VARCHAR(50)` | Order id |
| `customer_id` | `VARCHAR(50)` | Order-associated customer identifier |
| `order_status` | `VARCHAR(30)` | Order status |
| `order_purchase_timestamp` | `TIMESTAMP` | Order purchase timestamp |
| `order_approved_at` | `TIMESTAMP` | Order approved at |
| `order_delivered_carrier_date` | `TIMESTAMP` | Order delivered carrier date |
| `order_delivered_customer_date` | `TIMESTAMP` | Order delivered customer date |
| `order_estimated_delivery_date` | `TIMESTAMP` | Order estimated delivery date |
## order_items
One item line per order and item ID; price and freight in BRL.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `order_id` | `VARCHAR(50)` | Order id |
| `order_item_id` | `INT` | Order item id |
| `product_id` | `VARCHAR(50)` | Product id |
| `seller_id` | `VARCHAR(50)` | Seller id |
| `shipping_limit_date` | `TIMESTAMP` | Shipping limit date |
| `price` | `NUMERIC(10,2)` | Item merchandise value (BRL) |
| `freight_value` | `NUMERIC(10,2)` | Item freight charge (BRL) |
## order_payments
One payment sequence per order; payment amounts in BRL.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `order_id` | `VARCHAR(50)` | Order id |
| `payment_sequential` | `INT` | Payment sequence within order |
| `payment_type` | `VARCHAR(30)` | Payment type |
| `payment_installments` | `INT` | Payment installments |
| `payment_value` | `NUMERIC(10,2)` | Payment record amount (BRL) |
## order_reviews
Review records associated with orders; multiple reviews can occur per order.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `review_id` | `VARCHAR(50)` | Review id |
| `order_id` | `VARCHAR(50)` | Order id |
| `review_score` | `INT` | Star rating from 1 to 5 |
| `review_comment_title` | `TEXT` | Review comment title |
| `review_comment_message` | `TEXT` | Review comment message |
| `review_creation_date` | `TIMESTAMP` | Review creation date |
| `review_answer_timestamp` | `TIMESTAMP` | Review answer timestamp |
## products
One product ID; category and physical attributes.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `product_id` | `VARCHAR(50)` | Product id |
| `product_category_name` | `VARCHAR(100)` | Product category name |
| `product_name_length` | `INT` | Product name length |
| `product_description_length` | `INT` | Product description length |
| `product_photos_qty` | `INT` | Product photos qty |
| `product_weight_g` | `INT` | Product weight g |
| `product_length_cm` | `INT` | Product length cm |
| `product_height_cm` | `INT` | Product height cm |
| `product_width_cm` | `INT` | Product width cm |
## sellers
One seller ID; location attributes.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `seller_id` | `VARCHAR(50)` | Seller id |
| `seller_zip_code_prefix` | `INT` | Seller zip code prefix |
| `seller_city` | `VARCHAR(100)` | Seller city |
| `seller_state` | `VARCHAR(10)` | Seller state |
## category_translation
Portuguese category to English category mapping.
| Column | PostgreSQL type | Meaning |
|---|---|---|
| `product_category_name` | `VARCHAR(100)` | Product category name |
| `product_category_name_english` | `VARCHAR(100)` | Product category name english |
## Power BI additions
Calendar: contiguous purchase dates, year, month, quarter and weekday attributes. Key Measures: dedicated DAX measure table. order_purchase_date: date-only purchase timestamp. Category Name, Payment Method and Seller Name: display labels.
![Model](../Screenshots/04_data_model.png)
