USE nexora;
-- Q1: 30 listing examples
SELECT l.listing_id,p.name,l.price,l.stock,l.delivery_days FROM listings l JOIN products p ON p.product_id=l.product_id ORDER BY l.listing_id LIMIT 30;

-- Q2: sales by seller
SELECT s.seller_id,s.name,SUM(oi.quantity*oi.unit_price) AS gross_sales FROM sellers s JOIN listings l ON l.seller_id=s.seller_id JOIN order_items oi ON oi.listing_id=l.listing_id JOIN orders o ON o.order_id=oi.order_id WHERE o.status='delivered' GROUP BY s.seller_id,s.name ORDER BY gross_sales DESC LIMIT 10;

-- Q3: below average price subquery
SELECT listing_id,price FROM listings WHERE price < (SELECT AVG(price) FROM listings) ORDER BY listing_id LIMIT 10;

-- Q4: category return reasons
SELECT p.category_id,r.reason_code,COUNT(*) AS return_lines FROM returns r JOIN order_items oi ON oi.order_item_id=r.order_item_id JOIN listings l ON l.listing_id=oi.listing_id JOIN products p ON p.product_id=l.product_id GROUP BY p.category_id,r.reason_code ORDER BY p.category_id LIMIT 10;

-- Q5: buyer line history
SELECT o.order_id,oi.order_item_id,oi.quantity,oi.unit_price FROM orders o JOIN order_items oi ON oi.order_id=o.order_id WHERE o.user_id=1 ORDER BY o.order_id;

-- Q6: repeated review evidence
SELECT body,COUNT(*) AS repetitions FROM reviews GROUP BY body HAVING COUNT(*)>1;

-- Q7: consent-aware candidate selection
SELECT l.listing_id,l.price,l.delivery_days,p.carbon_kg FROM preferences pr JOIN users u ON u.user_id=pr.user_id JOIN products p ON p.category_id=pr.category_id JOIN listings l ON l.product_id=p.product_id WHERE pr.user_id=1 AND u.personalization_consent=1 AND l.active=1 AND l.stock>0 AND l.price<=pr.budget ORDER BY l.price,l.listing_id LIMIT 10;

-- Q8: no-review listings left join
SELECT l.listing_id FROM listings l LEFT JOIN order_items oi ON oi.listing_id=l.listing_id LEFT JOIN reviews r ON r.order_item_id=oi.order_item_id GROUP BY l.listing_id HAVING COUNT(r.review_id)=0 ORDER BY l.listing_id LIMIT 10;

-- Q9: CRUD demonstration; rollback keeps seed counts unchanged.
START TRANSACTION;
INSERT INTO cart_items VALUES (9999,1,699,1);
UPDATE cart_items SET quantity=2 WHERE cart_item_id=9999;
SELECT * FROM cart_items WHERE cart_item_id=9999;
DELETE FROM cart_items WHERE cart_item_id=9999;
ROLLBACK;

-- Q10: exact counts (do not use estimated INFORMATION_SCHEMA.TABLE_ROWS).
SELECT 'users' AS table_name,COUNT(*) AS row_count FROM users UNION ALL
SELECT 'sellers' AS table_name,COUNT(*) AS row_count FROM sellers UNION ALL
SELECT 'categories' AS table_name,COUNT(*) AS row_count FROM categories UNION ALL
SELECT 'products' AS table_name,COUNT(*) AS row_count FROM products UNION ALL
SELECT 'listings' AS table_name,COUNT(*) AS row_count FROM listings UNION ALL
SELECT 'cart_items' AS table_name,COUNT(*) AS row_count FROM cart_items UNION ALL
SELECT 'orders' AS table_name,COUNT(*) AS row_count FROM orders UNION ALL
SELECT 'order_items' AS table_name,COUNT(*) AS row_count FROM order_items UNION ALL
SELECT 'payments' AS table_name,COUNT(*) AS row_count FROM payments UNION ALL
SELECT 'reviews' AS table_name,COUNT(*) AS row_count FROM reviews UNION ALL
SELECT 'returns' AS table_name,COUNT(*) AS row_count FROM returns UNION ALL
SELECT 'preferences' AS table_name,COUNT(*) AS row_count FROM preferences;
