CREATE DATABASE IF NOT EXISTS nexora CHARACTER SET utf8mb4;
USE nexora;
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(20) NOT NULL CHECK(role IN ('customer','admin')),
  personalization_consent INT NOT NULL CHECK(personalization_consent IN (0,1))
) ENGINE=InnoDB;

CREATE TABLE sellers (
  seller_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  is_small_business INT NOT NULL CHECK(is_small_business IN (0,1)),
  active INT NOT NULL CHECK(active IN (0,1))
) ENGINE=InnoDB;

CREATE TABLE categories (
  category_id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  category_id INT NOT NULL,
  name VARCHAR(150) NOT NULL,
  brand VARCHAR(80) NOT NULL,
  carbon_kg DECIMAL(10,3),
  carbon_source VARCHAR(150) NOT NULL,
  carbon_scope VARCHAR(80) NOT NULL,
  CHECK(carbon_kg >= 0),
  FOREIGN KEY(category_id) REFERENCES categories(category_id)
) ENGINE=InnoDB;

CREATE TABLE listings (
  listing_id INT PRIMARY KEY,
  product_id INT NOT NULL,
  seller_id INT NOT NULL,
  price DECIMAL(12,2) NOT NULL CHECK(price > 0),
  stock INT NOT NULL CHECK(stock >= 0),
  delivery_days INT NOT NULL CHECK(delivery_days > 0),
  active INT NOT NULL CHECK(active IN (0,1)),
  UNIQUE(product_id,seller_id),
  FOREIGN KEY(product_id) REFERENCES products(product_id),
  FOREIGN KEY(seller_id) REFERENCES sellers(seller_id)
) ENGINE=InnoDB;

CREATE TABLE cart_items (
  cart_item_id INT PRIMARY KEY,
  user_id INT NOT NULL,
  listing_id INT NOT NULL,
  quantity INT NOT NULL CHECK(quantity > 0),
  UNIQUE(user_id,listing_id),
  FOREIGN KEY(user_id) REFERENCES users(user_id),
  FOREIGN KEY(listing_id) REFERENCES listings(listing_id)
) ENGINE=InnoDB;

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  user_id INT NOT NULL,
  ordered_at DATETIME NOT NULL,
  status VARCHAR(20) NOT NULL CHECK(status IN ('pending','paid','shipped','delivered','cancelled')),
  shipping_address VARCHAR(300) NOT NULL,
  delivered_at DATETIME,
  checkout_key VARCHAR(80) NOT NULL UNIQUE,
  FOREIGN KEY(user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE order_items (
  order_item_id INT PRIMARY KEY,
  order_id INT NOT NULL,
  listing_id INT NOT NULL,
  quantity INT NOT NULL CHECK(quantity > 0),
  unit_price DECIMAL(12,2) NOT NULL CHECK(unit_price > 0),
  FOREIGN KEY(order_id) REFERENCES orders(order_id),
  FOREIGN KEY(listing_id) REFERENCES listings(listing_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
  payment_id INT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE,
  transaction_ref VARCHAR(100) NOT NULL UNIQUE,
  amount DECIMAL(12,2) NOT NULL CHECK(amount > 0),
  status VARCHAR(20) NOT NULL CHECK(status IN ('pending','success','failed','refunded')),
  FOREIGN KEY(order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;

CREATE TABLE reviews (
  review_id INT PRIMARY KEY,
  order_item_id INT NOT NULL UNIQUE,
  rating INT NOT NULL CHECK(rating BETWEEN 1 AND 5),
  body VARCHAR(1000) NOT NULL,
  usage_days INT NOT NULL CHECK(usage_days >= 0),
  moderation_status VARCHAR(20) NOT NULL CHECK(moderation_status IN ('visible','flagged','hidden')),
  FOREIGN KEY(order_item_id) REFERENCES order_items(order_item_id)
) ENGINE=InnoDB;

CREATE TABLE returns (
  return_id INT PRIMARY KEY,
  order_item_id INT NOT NULL UNIQUE,
  quantity INT NOT NULL CHECK(quantity > 0),
  reason_code VARCHAR(30) NOT NULL,
  status VARCHAR(20) NOT NULL CHECK(status IN ('requested','approved','rejected','received','refunded')),
  requested_at DATETIME NOT NULL,
  refund_amount DECIMAL(12,2) NOT NULL CHECK(refund_amount >= 0),
  FOREIGN KEY(order_item_id) REFERENCES order_items(order_item_id)
) ENGINE=InnoDB;

CREATE TABLE preferences (
  user_id INT PRIMARY KEY,
  category_id INT NOT NULL,
  budget DECIMAL(12,2) NOT NULL CHECK(budget > 0),
  price_weight DECIMAL(5,4) NOT NULL,
  delivery_weight DECIMAL(5,4) NOT NULL,
  carbon_weight DECIMAL(5,4) NOT NULL,
  small_business_mode INT NOT NULL CHECK(small_business_mode IN (0,1)),
  CHECK(price_weight BETWEEN 0 AND 1),
  CHECK(delivery_weight BETWEEN 0 AND 1),
  CHECK(carbon_weight BETWEEN 0 AND 1),
  CHECK(ABS(price_weight+delivery_weight+carbon_weight-1) < 0.0001),
  FOREIGN KEY(user_id) REFERENCES users(user_id),
  FOREIGN KEY(category_id) REFERENCES categories(category_id)
) ENGINE=InnoDB;

CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_listings_product_price ON listings(product_id,active,price);
CREATE INDEX idx_orders_user_date ON orders(user_id,ordered_at);
CREATE INDEX idx_items_listing ON order_items(listing_id);
