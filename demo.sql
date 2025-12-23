-- =========================
-- Database
-- =========================
DROP DATABASE IF EXISTS demo_store;
CREATE DATABASE demo_store;
\c demo_store;

-- =========================
-- Tables
-- =========================

CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE addresses (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  city TEXT,
  country TEXT
);

CREATE TABLE categories (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL
);

CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  category_id INT REFERENCES categories(id),
  price NUMERIC(10,2) NOT NULL
);

CREATE TABLE inventory (
  product_id INT PRIMARY KEY REFERENCES products(id),
  quantity INT NOT NULL
);

CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  order_date TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
  order_id INT REFERENCES orders(id),
  product_id INT REFERENCES products(id),
  quantity INT NOT NULL,
  PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payments (
  id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(id),
  amount NUMERIC(10,2),
  status TEXT
);

CREATE TABLE reviews (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  product_id INT REFERENCES products(id),
  rating INT CHECK (rating BETWEEN 1 AND 5),
  comment TEXT
);

CREATE TABLE shipments (
  id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(id),
  shipped_date DATE,
  status TEXT
);

-- =========================
-- Seed Data
-- =========================

INSERT INTO users (name, email) VALUES
('Alice Johnson', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Charlie Brown', 'charlie@example.com'),
('Diana Prince', 'diana@example.com'),
('Ethan Hunt', 'ethan@example.com');

INSERT INTO addresses (user_id, city, country) VALUES
(1, 'New York', 'USA'),
(2, 'London', 'UK'),
(3, 'Berlin', 'Germany'),
(4, 'Paris', 'France'),
(5, 'Tokyo', 'Japan');

INSERT INTO categories (name) VALUES
('Electronics'),
('Books'),
('Clothing'),
('Home'),
('Sports');

INSERT INTO products (name, category_id, price) VALUES
('Laptop', 1, 1200.00),
('Headphones', 1, 150.00),
('Novel', 2, 20.00),
('T-Shirt', 3, 25.00),
('Running Shoes', 5, 90.00);

INSERT INTO inventory VALUES
(1, 10),
(2, 50),
(3, 100),
(4, 75),
(5, 30);

INSERT INTO orders (user_id) VALUES
(1),
(2),
(3),
(1),
(4);

INSERT INTO order_items VALUES
(1, 1, 1),
(1, 2, 2),
(2, 3, 1),
(3, 4, 3),
(4, 5, 1);

INSERT INTO payments (order_id, amount, status) VALUES
(1, 1500.00, 'paid'),
(2, 20.00, 'paid'),
(3, 75.00, 'paid'),
(4, 90.00, 'pending'),
(5, 1200.00, 'paid');

INSERT INTO reviews (user_id, product_id, rating, comment) VALUES
(1, 1, 5, 'Excellent laptop'),
(2, 2, 4, 'Good sound quality'),
(3, 3, 3, 'Decent read'),
(4, 4, 5, 'Very comfortable'),
(5, 5, 4, 'Great for running');

INSERT INTO shipments (order_id, shipped_date, status) VALUES
(1, '2025-01-10', 'shipped'),
(2, '2025-01-11', 'delivered'),
(3, '2025-01-12', 'delivered'),
(4, NULL, 'processing'),
(5, '2025-01-13', 'shipped');

-- =========================
-- Sanity checks
-- =========================
SELECT COUNT(*) AS users FROM users;
SELECT COUNT(*) AS products FROM products;
SELECT COUNT(*) AS orders FROM orders;

