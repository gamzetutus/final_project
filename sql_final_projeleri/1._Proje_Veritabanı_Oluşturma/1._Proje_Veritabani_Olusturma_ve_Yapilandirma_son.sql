--1. Proje: Veritabanı Oluşturma ve Yapılandırma 

CREATE TABLE customers (
  customer_id   SERIAL PRIMARY KEY,
  first_name    VARCHAR(100) NOT NULL,
  last_name     VARCHAR(100) NOT NULL,
  email         VARCHAR(255) UNIQUE NOT NULL,
  gender        VARCHAR(20),
  telno         VARCHAR(30) UNIQUE,
  created_at    TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE country (
  country_id SERIAL PRIMARY KEY,
  country    VARCHAR(100) NOT NULL
);

CREATE TABLE city (
  city_id SERIAL PRIMARY KEY,
  city    VARCHAR(100) NOT NULL
);

CREATE TABLE town (
  town_id SERIAL PRIMARY KEY,
  town    VARCHAR(100) NOT NULL
);

CREATE TABLE district (
  district_id SERIAL PRIMARY KEY,
  district    VARCHAR(100) NOT NULL
);

CREATE TABLE products (
  product_id    SERIAL PRIMARY KEY,
  product_name  VARCHAR(200) NOT NULL,
  price         NUMERIC(12,2) NOT NULL CHECK (price >= 0),
  description   TEXT,
  product_year  INT CHECK (product_year >= 1900 AND product_year <= 2100)
);

CREATE TABLE categories (
  category_id   SERIAL PRIMARY KEY,
  category_name VARCHAR(120) NOT NULL UNIQUE
);

-- 2) FK'li ana tablolar
DROP TABLE IF EXISTS address;
CREATE TABLE address (
  address_id    SERIAL PRIMARY KEY,
  customer_id   INT NOT NULL,
  title         VARCHAR(100),
  country_id    INT,
  city_id       INT,
  town_id       INT,
  district_id   INT,
  full_address  TEXT NOT NULL,
  postal_code   VARCHAR(20),

FOREIGN KEY (customer_id) REFERENCES customers(customer_id),

FOREIGN KEY (country_id) REFERENCES country(country_id),

FOREIGN KEY (city_id) REFERENCES city(city_id),

FOREIGN KEY (town_id) REFERENCES town(town_id),

FOREIGN KEY (district_id) REFERENCES district(district_id)
);

CREATE TABLE basket (
  basket_id     SERIAL PRIMARY KEY,
  customer_id   INT NOT NULL,
  created_date  TIMESTAMP NOT NULL DEFAULT NOW(),
  item_count    INT NOT NULL DEFAULT 0 CHECK (item_count >= 0),
  total_price   NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_price >= 0),

FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE
);

CREATE TABLE "order" (
  order_id      SERIAL PRIMARY KEY,
  customer_id   INT NOT NULL,
  order_date    TIMESTAMP NOT NULL DEFAULT NOW(),
  itemcount     INT NOT NULL DEFAULT 0 CHECK (itemcount >= 0),
  total_amount  NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),

FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 3) Junction / Detail tablolar
DROP TABLE IF EXISTS product_categories;
CREATE TABLE product_categories (
  product_id  INT NOT NULL,
  category_id INT NOT NULL,

  PRIMARY KEY (product_id, category_id),

FOREIGN KEY (product_id) REFERENCES products(product_id),

FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

DROP TABLE IF EXISTS basket_detail;
CREATE TABLE basket_detail (
  basket_detail_id SERIAL PRIMARY KEY,
  basket_id        INT NOT NULL,
  product_id       INT NOT NULL,
  amount           INT NOT NULL CHECK (amount > 0),
  price            NUMERIC(12,2) NOT NULL CHECK (price >= 0),

FOREIGN KEY (basket_id) REFERENCES basket(basket_id),

FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE order_detail (
  order_detail_id SERIAL PRIMARY KEY,
  order_id        INT NOT NULL,
  product_id      INT NOT NULL,
  quantity        INT NOT NULL CHECK (quantity > 0),
  unit_price      NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),

FOREIGN KEY (order_id) REFERENCES "order"(order_id),

FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 4) Ödeme / Fatura
CREATE TABLE payment (
  payment_id    BIGSERIAL PRIMARY KEY,
  order_id      BIGINT NOT NULL,
  payment_type  VARCHAR(50) NOT NULL,
  amount        NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
  payment_date  TIMESTAMP NOT NULL DEFAULT NOW(),
  status        VARCHAR(30) NOT NULL,

FOREIGN KEY (order_id) REFERENCES "order"(order_id)
);

CREATE TABLE invoice (
  invoice_id       BIGSERIAL PRIMARY KEY,
  order_id         BIGINT NOT NULL,
  invoice_no       VARCHAR(50) NOT NULL UNIQUE,
  date             TIMESTAMP NOT NULL DEFAULT NOW(),
  cargo_fiche_no   VARCHAR(50),
  status           VARCHAR(30) NOT NULL,

FOREIGN KEY (order_id) REFERENCES "order"(order_id)
);

CREATE TABLE invoice_detail (
  invoice_detail_id BIGSERIAL PRIMARY KEY,
  invoice_id        BIGINT NOT NULL,
  order_detail_id   BIGINT NOT NULL,

FOREIGN KEY (invoice_id) REFERENCES invoice(invoice_id),

FOREIGN KEY (order_detail_id) REFERENCES order_detail(order_detail_id)
);


INSERT INTO country (country) VALUES
('Turkey'),
('Germany'),
('France'),
('USA'),
('Italy');

INSERT INTO city (city) VALUES
('Istanbul'),
('Berlin'),
('Paris'),
('New York'),
('Rome');

INSERT INTO town (town) VALUES
('Kadikoy'),
('Kreuzberg'),
('Montmartre'),
('Manhattan'),
('Trastevere');

INSERT INTO district (district) VALUES
('Moda'),
('Friedrichshain'),
('Pigalle'),
('Harlem'),
('Centro');

INSERT INTO customers (first_name, last_name, email, gender, telno) VALUES
('Ahmet', 'Yilmaz', 'ahmet@mail.com', 'M', '5551111111'),
('Ayse', 'Demir', 'ayse@mail.com', 'F', '5552222222'),
('Mehmet', 'Kaya', 'mehmet@mail.com', 'M', '5553333333'),
('Elif', 'Arslan', 'elif@mail.com', 'F', '5554444444'),
('John', 'Smith', 'john@mail.com', 'M', '5555555555');

INSERT INTO address
(customer_id, title, country_id, city_id, town_id, district_id, full_address, postal_code)
VALUES
(1,'Ev',1,1,1,1,'Moda Sahil No:10','34710'),
(2,'Ev',2,2,2,2,'Berlin Street 45','10999'),
(3,'Ev',3,3,3,3,'Paris Center 12','75018'),
(4,'Ev',4,4,4,4,'NYC Avenue 22','10001'),
(5,'Ev',5,5,5,5,'Rome Street 5','00100');

INSERT INTO products (product_name, price, description, product_year) VALUES
('Laptop', 15000.00, 'Gaming Laptop', 2023),
('Phone', 8000.00, 'Smartphone', 2024),
('Headphones', 1200.00, 'Wireless Headphones', 2023),
('Tablet', 6000.00, 'Android Tablet', 2024),
('Smart Watch', 3500.00, 'Fitness Watch', 2023);

INSERT INTO categories (category_name) VALUES
('Electronics'),
('Accessories'),
('Computers'),
('Mobile'),
('Wearables');

INSERT INTO product_categories (product_id, category_id) VALUES
(1,1),(1,3),
(2,1),(2,4),
(3,2),
(4,1),
(5,5);

INSERT INTO basket (customer_id, item_count, total_price) VALUES
(1,2,16200.00),
(2,1,8000.00),
(3,3,18700.00),
(4,1,6000.00),
(5,2,15500.00);

INSERT INTO basket_detail (basket_id, product_id, amount, price) VALUES
(1,1,1,15000.00),
(1,3,1,1200.00),

(2,2,1,8000.00),

(3,1,1,15000.00),
(3,5,1,3500.00),
(3,3,1,1200.00),

(4,4,1,6000.00),

(5,1,1,15000.00),
(5,5,1,3500.00);

INSERT INTO "order" (customer_id, itemcount, total_amount) VALUES
(1,2,16200.00),
(2,1,8000.00),
(3,3,19700.00),
(4,1,6000.00),
(5,2,18500.00);

INSERT INTO order_detail (order_id, product_id, quantity, unit_price) VALUES
(1,1,1,15000.00),
(1,3,1,1200.00),

(2,2,1,8000.00),

(3,1,1,15000.00),
(3,5,1,3500.00),
(3,3,1,1200.00),

(4,4,1,6000.00),

(5,1,1,15000.00),
(5,5,1,3500.00);

INSERT INTO payment (order_id, payment_type, amount, status) VALUES
(1,'Credit Card',16200.00,'Approved'),
(2,'Debit Card',8000.00,'Approved'),
(3,'Credit Card',19700.00,'Approved'),
(4,'PayPal',6000.00,'Approved'),
(5,'Credit Card',18500.00,'Approved');

INSERT INTO invoice (order_id, invoice_no, cargo_fiche_no, status) VALUES
(1,'INV-1001','CRG-001','Shipped'),
(2,'INV-1002','CRG-002','Delivered'),
(3,'INV-1003','CRG-003','Shipped'),
(4,'INV-1004','CRG-004','Delivered'),
(5,'INV-1005','CRG-005','Shipped');

SELECT * FROM Customers; 

SELECT * FROM payment p 

SELECT * FROM invoice i 

INSERT INTO invoice_detail (invoice_id, order_detail_id) VALUES
(1,1),(1,2),
(2,3),
(3,4),(3,5),(3,6),
(4,7),
(5,8),(5,9);

-- Amaç: customers ve address tabloları arasındaki 1-N ilişkiyi test etmek.
-- Neden JOIN yaptık: address.customer_id, customers.customer_id'ye foreign key ile bağlıdır.
-- Böylece her müşterinin adres bilgilerini görebiliriz.

SELECT
  c.customer_id AS "CUSTOMER_ID",
  c.first_name  AS "AD",
  c.last_name   AS "SOYAD",
  a.address_id  AS "ADDRESS_ID",
  a.title       AS "ADRES_TIPI"
FROM customers c
INNER JOIN address a
  ON c.customer_id = a.customer_id
ORDER BY c.customer_id;

-- Amaç: products ve categories arasındaki N-N ilişkiyi test etmek.
-- Neden JOIN yaptık: product_categories ara tablosu iki tabloyu foreign key ile bağlar.
-- Böylece bir ürünün hangi kategorilere ait olduğunu görebiliriz.

SELECT
  p.product_id   AS "PRODUCT_ID",
  p.product_name AS "URUN_ADI",
  c.category_name AS "KATEGORI"
FROM products p
INNER JOIN product_categories pc
  ON p.product_id = pc.product_id
INNER JOIN categories c
  ON c.category_id = pc.category_id
ORDER BY p.product_id;

-- Amaç: Bir siparişin içindeki ürünleri ve detaylarını görmek.
-- Neden JOIN yaptık: order_detail.order_id, order tablosuna;
-- order_detail.product_id ise products tablosuna foreign key ile bağlıdır.
-- Böylece sipariş içeriğini ve ürün bilgilerini birlikte görebiliriz.

SELECT
  o.order_id        AS "SIPARIS_ID",
  o.customer_id     AS "MUSTERI_ID",
  p.product_name    AS "URUN",
  od.quantity       AS "ADET",
  od.unit_price     AS "BIRIM_FIYAT",
  (od.quantity * od.unit_price) AS "SATIR_TOPLAM"
FROM "order" o
INNER JOIN order_detail od
  ON o.order_id = od.order_id
INNER JOIN products p
  ON p.product_id = od.product_id
ORDER BY o.order_id;

-- Amaç: Sipariş ile ödeme arasındaki ilişkiyi test etmek.
-- Neden JOIN yaptık: payment.order_id, order tablosuna foreign key ile bağlıdır.
-- Böylece her siparişin ödeme bilgilerini görebiliriz.

SELECT
  o.order_id     AS "SIPARIS_ID",
  o.total_amount AS "SIPARIS_TOPLAM",
  p.payment_type AS "ODEME_TURU",
  p.amount       AS "ODEME_TUTAR",
  p.status       AS "ODEME_DURUMU"
FROM "order" o
INNER JOIN payment p
  ON o.order_id = p.order_id
ORDER BY o.order_id;


-- Amaç: Fatura ile sipariş detayları arasındaki ilişkiyi test etmek.
-- Neden JOIN yaptık: invoice_detail.invoice_id, invoice tablosuna;
-- invoice_detail.order_detail_id ise order_detail tablosuna foreign key ile bağlıdır.
-- Böylece faturanın hangi sipariş satırlarına ait olduğunu görebiliriz.

SELECT
  i.invoice_no     AS "FATURA_NO",
  od.order_id      AS "SIPARIS_ID",
  od.product_id    AS "URUN_ID",
  od.quantity      AS "ADET",
  od.unit_price    AS "BIRIM_FIYAT"
FROM invoice i
INNER JOIN invoice_detail id
  ON i.invoice_id = id.invoice_id
INNER JOIN order_detail od
  ON od.order_detail_id = id.order_detail_id
ORDER BY i.invoice_id;

INSERT INTO "order" (customer_id, itemcount, total_amount)
VALUES (1, 1, 8000.00);

INSERT INTO order_detail (order_id, product_id, quantity, unit_price)
VALUES (6, 2, 1, 8000.00);

-- Müşteriler (Customers) ve Siparişler (Orders) arasındaki 1-N ilişkiyi kontrol eder.
-- Neden JOIN yaptık: Orders tablosundaki customer_id, Customers.customer_id'yi referans eder.
-- 1 müşterinin birden fazla siparişi olup olmadığını görmek için müşteri bazında sipariş sayısını hesaplarız.

SELECT
  c.customer_id AS "CUSTOMER_ID",
  c.first_name  AS "AD",
  c.last_name   AS "SOYAD",
  COUNT(o.order_id) AS "ORDER_COUNT"
FROM customers c
LEFT JOIN "order" o
  ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY "ORDER_COUNT" DESC;
