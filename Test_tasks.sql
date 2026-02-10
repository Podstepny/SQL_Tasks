CREATE DATABASE clothing_app_analytics
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE clothing_app_analytics;

-- Customers
CREATE TABLE customers (
  customer_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(255) NOT NULL UNIQUE,
  country_code CHAR(2) NOT NULL,
  created_at DATETIME NOT NULL
);

-- Products
CREATE TABLE products (
  product_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  sku VARCHAR(50) NOT NULL UNIQUE,
  product_name VARCHAR(255) NOT NULL,
  category VARCHAR(100) NOT NULL
);

-- Orders (header)
CREATE TABLE orders (
  order_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  customer_id BIGINT NOT NULL,
  order_date DATETIME NOT NULL,
  status ENUM('placed','paid','shipped','delivered','cancelled','returned') NOT NULL,
  currency_code CHAR(3) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  INDEX idx_orders_customer_date (customer_id, order_date),
  INDEX idx_orders_date (order_date),
  INDEX idx_orders_currency_date (currency_code, order_date)
);

-- Order items (lines)
CREATE TABLE order_items (
  order_item_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT NOT NULL,
  product_id BIGINT NOT NULL,
  qty INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL, -- in order currency
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id),
  INDEX idx_items_order (order_id),
  INDEX idx_items_product (product_id)
);

-- Daily FX rates to EUR
CREATE TABLE fx_rates (
  rate_date DATE NOT NULL,
  from_currency CHAR(3) NOT NULL,
  to_currency CHAR(3) NOT NULL DEFAULT 'EUR',
  rate_to_eur DECIMAL(18,8) NOT NULL,
  PRIMARY KEY (rate_date, from_currency, to_currency),
  INDEX idx_fx_from_date (from_currency, rate_date)
);

INSERT INTO customers (email, country_code, created_at) VALUES
('anna@example.com','PL','2025-01-10 10:00:00'),
('mike@example.com','DE','2025-02-02 12:00:00'),
('kate@example.com','US','2025-03-05 09:30:00');

INSERT INTO products (sku, product_name, category) VALUES
('TSH-001','T-shirt Basic','tops'),
('JCK-010','Jacket Winter','outerwear'),
('PNT-200','Pants Classic','bottoms');

INSERT INTO orders (customer_id, order_date, status, currency_code) VALUES
(1,'2025-06-01 14:10:00','paid','PLN'),
(1,'2025-06-03 18:20:00','delivered','EUR'),
(2,'2025-06-05 11:00:00','paid','EUR'),
(3,'2025-06-05 13:00:00','paid','USD');

INSERT INTO order_items (order_id, product_id, qty, unit_price) VALUES
(1,1,2,59.90),
(1,3,1,129.00),
(2,2,1,199.00),
(3,1,1,25.00),
(4,2,1,220.00);

INSERT INTO fx_rates (rate_date, from_currency, to_currency, rate_to_eur) VALUES
('2025-06-01','PLN','EUR',0.23),
('2025-06-03','EUR','EUR',1.00),
('2025-06-05','EUR','EUR',1.00),
('2025-06-05','USD','EUR',0.92);
