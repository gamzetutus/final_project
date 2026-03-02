--2. Proje: Mevcut Veri Seti ile SQL Sorguları ve Analizler 
SELECT * FROM olist_customers_dataset ocd

SELECT * FROM olist_customers_dataset ocd 
WHERE ocd.customer_zip_code_prefix !~ '^[0-9]+$'; --Sayısal olmayanları kontrol

--sayısal sütunu inigera çevirme
ALTER TABLE olist_customers_dataset
ALTER COLUMN customer_zip_code_prefix TYPE INT USING (customer_zip_code_prefix::integer);

SELECT * FROM olist_order_items_dataset ooid 

ALTER TABLE olist_order_items_dataset 
ALTER COLUMN order_item_id TYPE INT USING (order_item_id::integer);

ALTER TABLE olist_order_items_dataset 
ALTER COLUMN price TYPE REAL USING (price::real);

ALTER TABLE olist_order_items_dataset 
ALTER COLUMN freight_value TYPE REAL USING (freight_value::real);

SELECT * FROM olist_orders_dataset ood 

SELECT * FROM olist_products_dataset opd 

SELECT * FROM olist_products_dataset
WHERE product_name_lenght !~ '^[0-9]+$'; --Sayısal olmayanları kontrol

UPDATE olist_products_dataset
SET product_name_lenght = NULL
WHERE TRIM(product_name_lenght) = '';

ALTER TABLE olist_products_dataset
ALTER COLUMN product_name_lenght TYPE INT USING (product_name_lenght::integer);

UPDATE olist_products_dataset
SET product_description_lenght = NULL
WHERE TRIM(product_description_lenght) = '';


ALTER TABLE olist_products_dataset
ALTER COLUMN product_description_lenght TYPE INT USING (product_description_lenght::integer);

UPDATE olist_products_dataset
SET product_photos_qty = NULL
WHERE TRIM(product_photos_qty) = '';

ALTER TABLE olist_products_dataset
ALTER COLUMN product_photos_qty TYPE INT USING (product_photos_qty::integer);

UPDATE olist_products_dataset
SET product_weight_g = NULL
WHERE TRIM(product_weight_g) = '';

ALTER TABLE olist_products_dataset
ALTER COLUMN product_weight_g TYPE INT USING (product_weight_g::integer);

UPDATE olist_products_dataset
SET product_length_cm = NULL
WHERE TRIM(product_length_cm) = '';

ALTER TABLE olist_products_dataset
ALTER COLUMN product_length_cm TYPE INT USING (product_length_cm::integer);

UPDATE olist_products_dataset
SET product_height_cm = NULL
WHERE TRIM(product_height_cm) = '';

ALTER TABLE olist_products_dataset
ALTER COLUMN product_height_cm TYPE INT USING (product_height_cm::integer);

UPDATE olist_products_dataset
SET product_width_cm = NULL
WHERE TRIM(product_width_cm) = '';

ALTER TABLE olist_products_dataset
ALTER COLUMN product_width_cm TYPE INT USING (product_width_cm::integer);

SELECT * FROM olist_products_dataset opd

SELECT * FROM olist_orders_dataset 

SELECT * FROM olist_order_items_dataset ooid 

SELECT * FROM olist_customers_dataset ocd 


ALTER TABLE olist_orders_dataset
ALTER COLUMN order_purchase_timestamp
TYPE TIMESTAMP
USING order_purchase_timestamp::timestamp;

--1.Soru:  Olist’in aylık toplam gelirini hesaplayın.
--Çözüm için Öneri:  
--Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın. Geliri price + 
--freight_value ile hesaplayın ve order_purchase_timestamp’ı ay-yıl bazında gruplandırın 
--(DATE_TRUNC('month', ...)). orders ve order_items’ı order_id ile birleştirin.

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp) AS "AY",
    SUM(oi.price + oi.freight_value) AS "TOPLAM_GELIR"
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
ORDER BY "AY";

--2.Soru: En çok satılan 10 ürün kategorisini bulun.
--Çözüm için Öneri: 
--Sipariş sayısını (order_item_id) ve toplam satış değerini (price * order_item_id) hesaplayın. 
--order_items, products ve orders’ı order_id ve product_id ile birleştirin. Sadece teslim edilen 
--siparişleri (order_status = 'delivered') kullanın. product_category_name ile gruplandırın ve 
--sipariş sayısına göre sıralayın. 

SELECT
    p.product_category_name AS "KATEGORI",
    COUNT(oi.order_item_id) AS "SATIS_ADEDI",
    SUM(oi.price + oi.freight_value) AS "TOPLAM_GELIR"
FROM olist_order_items_dataset oi
INNER JOIN olist_orders_dataset o
    ON oi.order_id = o.order_id
INNER JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY "SATIS_ADEDI" DESC
LIMIT 10;

--3.Soru:  Müşterileri toplam harcamalarına göre segmentlere ayırın (>1000 BRL = Premium, 500-1000 BRL = Regular, <500 BRL = Low).
--Çözüm için Öneri: 
--Harcamayı price + freight_value ile hesaplayın. customers, orders ve order_items’ı 
--customer_id ve order_id ile birleştirin. customer_unique_id ve customer_state ile 
--gruplandırın. Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın.  

SELECT
    c.customer_unique_id AS "CUSTOMER_UNIQUE_ID",
    c.customer_state     AS "STATE",
    SUM(oi.price + oi.freight_value) AS "TOTAL_SPEND",
    CASE
        WHEN SUM(oi.price + oi.freight_value) > 1000 THEN 'Premium'
        WHEN SUM(oi.price + oi.freight_value) BETWEEN 500 AND 1000 THEN 'Regular'
        ELSE 'Low'
    END AS "SEGMENT"
FROM olist_customers_dataset c
INNER JOIN olist_orders_dataset o
    ON o.customer_id = c.customer_id
INNER JOIN olist_order_items_dataset oi
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id, c.customer_state
ORDER BY "TOTAL_SPEND" DESC;

--4.Soru:  Her ürün kategorisi için ortalama sipariş değerini (AOV) hesaplayın.  
--Çözüm için Öneri:  
--price + freight_value ile ortalama sip ariş değerini hesaplayın. order_items, orders ve 
--products’ı order_id ve product_id ile birleştirin. Sadece teslim edilen siparişleri (order_status 
--= 'delivered') kullanın. product_category_name ile gruplandırın.

WITH category_order_totals AS (
  SELECT
    p.product_category_name AS category,
    oi.order_id             AS order_id,
    SUM(oi.price + oi.freight_value) AS category_order_total
  FROM olist_order_items_dataset oi
  JOIN olist_orders_dataset o
    ON o.order_id = oi.order_id
  JOIN olist_products_dataset p
    ON p.product_id = oi.product_id
  WHERE o.order_status = 'delivered'
    AND p.product_category_name IS NOT NULL
  GROUP BY p.product_category_name, oi.order_id
)
SELECT
  category AS "KATEGORI",
  AVG(category_order_total) AS "AOV"
FROM category_order_totals
GROUP BY category
ORDER BY "AOV" DESC;

-- 5.Soru:  Tekrar alım yapan müşterilerin sayısını ve toplam satışlara katkısını (%) hesaplayın.  
--Çözüm için Öneri:  
--customer_unique_id ile sipariş sayısını (COUNT(DISTINCT order_id)) sayın. price + 
--freight_value ile toplam harcamayı hesaplayın. customers, orders ve order_items’ı 
--customer_id ve order_id ile birleştirin. Sadece teslim edilen siparişleri kullanın. CTE ile tekrar 
--alımları analiz edin.  

WITH customer_stats AS (
  SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.price::numeric + oi.freight_value::numeric) AS total_spend
  FROM olist_customers_dataset c
  JOIN olist_orders_dataset o
    ON o.customer_id = c.customer_id
  JOIN olist_order_items_dataset oi
    ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
),
totals AS (
  SELECT
    SUM(total_spend) AS total_revenue
  FROM customer_stats
),
repeat_totals AS (
  SELECT
    COUNT(*) AS repeat_customer_count,
    SUM(total_spend) AS repeat_revenue
  FROM customer_stats
  WHERE order_count >= 2
)
SELECT
  r.repeat_customer_count AS "TEKRAR_MUSTERI_SAYISI",
  r.repeat_revenue        AS "TEKRAR_MUSTERI_GELIRI",
  t.total_revenue         AS "TOPLAM_GELIR",
  ROUND((r.repeat_revenue / t.total_revenue) * 100, 2) AS "KATKI_YUZDESI"
FROM repeat_totals r
CROSS JOIN totals t;

--6.Soru:  En yüksek gelir getiren 10 eyaleti bulun.  
--Çözüm için Öneri:  
--Müşteri sayısını (customer_unique_id) ve toplam geliri (price + freight_value) hesaplayın. 
--customers, orders ve order_items’ı customer_id ve order_id ile birleştirin. Sadece teslim 
--edilen siparişleri kullanın. customer_state ile gruplandırın.

SELECT
  c.customer_state AS "STATE",
  COUNT(DISTINCT c.customer_unique_id) AS "MUSTERI_SAYISI",
  SUM(oi.price + oi.freight_value) AS "TOPLAM_GELIR"
FROM olist_customers_dataset c
JOIN olist_orders_dataset o
  ON o.customer_id = c.customer_id
JOIN olist_order_items_dataset oi
  ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY "TOPLAM_GELIR" DESC
LIMIT 10;

--7.Soru:  Kategori bazında ortalama teslimat süresini (gün cinsinden) hesaplayın.  
--Çözüm için Öneri:  
--order_purchase_timestamp ile order_delivered_customer_date arasındaki farkı 
--(DATE_PART('day', ...)) kullanın. orders, order_items ve products’ı order_id ve product_id ile 
--birleştirin. Teslim edilen siparişleri ve null olmayan teslimat tarihlerini 
--(order_delivered_customer_date IS NOT NULL) filtreleyin. product_category_name ile gruplandırın. 

UPDATE olist_orders_dataset
SET order_delivered_customer_date = NULL
WHERE TRIM(order_delivered_customer_date) = '';

ALTER TABLE olist_orders_dataset
ALTER COLUMN order_delivered_customer_date
TYPE TIMESTAMP
USING order_delivered_customer_date::timestamp;


-- Kategori bazında ortalama teslimat süresini (gün)
-- Teslimat süresi = teslim tarihi - satın alma tarihi
-- DATE_PART('day', ...) ile gün farkını alıyoruz.

SELECT
  p.product_category_name AS "KATEGORI",
  ROUND(
    AVG(
      DATE_PART(
        'day',
        o.order_delivered_customer_date - o.order_purchase_timestamp
      )
    )::numeric
  , 2) AS "ORT_TESLIMAT_SURESI_GUN"
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
  ON oi.order_id = o.order_id
JOIN olist_products_dataset p
  ON p.product_id = oi.product_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
ORDER BY "ORT_TESLIMAT_SURESI_GUN";

--8.Soru:  En yüksek iade oranına sahip ürün kategorilerini bulun.  
--Çözüm için Öneri:  İptal edilen veya kullanılamayan siparişleri (order_status IN ('canceled', 'unavailable')) 
--kullanın. orders, order_items ve products’ı order_id ve product_id ile birleştirin. 
--product_category_name ile gruplandırın. İade oranını COUNT(CASE ...) ile hesaplayın. 

SELECT
  p.product_category_name AS "KATEGORI",
  COUNT(*) AS "TOPLAM_SIPARIS_SATIRI",
  COUNT(
    CASE 
      WHEN o.order_status IN ('canceled', 'unavailable') 
      THEN 1 
    END
  ) AS "IADE_SAYISI",
  ROUND(
    COUNT(
      CASE 
        WHEN o.order_status IN ('canceled', 'unavailable') 
        THEN 1 
      END
    )::numeric 
    / COUNT(*) * 100
  , 2) AS "IADE_ORANI_YUZDE"
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
  ON o.order_id = oi.order_id
JOIN olist_products_dataset p
  ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY "IADE_ORANI_YUZDE" DESC;

--9.Soru:  En yüksek satış yapan 10 satıcıyı ve kategorilerini bulun.  
--Çözüm için Öneri:  Toplam geliri (price + freight_value) hesaplayın. order_items, products ve orders’ı order_id 
--ve product_id ile birleştirin. Teslim edilen siparişleri kullanın. seller_id ve 
--product_category_name ile gruplandırın.

SELECT
  oi.seller_id AS "SELLER_ID",
  p.product_category_name AS "KATEGORI",
  SUM(oi.price + oi.freight_value) AS "TOPLAM_GELIR"
FROM olist_order_items_dataset oi
JOIN olist_orders_dataset o
  ON o.order_id = oi.order_id
JOIN olist_products_dataset p
  ON p.product_id = oi.product_id
WHERE o.order_status = 'delivered'
  AND p.product_category_name IS NOT NULL
GROUP BY oi.seller_id, p.product_category_name
ORDER BY "TOPLAM_GELIR" DESC
LIMIT 10;

--10.Soru:  Hafta içi ve hafta sonu sipariş sayılarını ve gelirlerini karşılaştırın.  
--Çözüm için Öneri:  order_purchase_timestamp’tan EXTRACT(DOW, ...) ile günleri ayırın (0,6 = hafta sonu). 
--orders ve order_items’ı order_id ile birleştirin. Teslim edilen siparişleri kullanın. day_type ile 
--gruplandırın. Geliri price + freight_value ile hesaplayın.  

SELECT
  CASE
    WHEN EXTRACT(DOW FROM o.order_purchase_timestamp) IN (0, 6) THEN 'Weekend'
    ELSE 'Weekday'
  END AS "DAY_TYPE",
  COUNT(DISTINCT o.order_id) AS "SIPARIS_SAYISI",
  SUM(oi.price + oi.freight_value) AS "TOPLAM_GELIR"
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
  ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY "DAY_TYPE"
ORDER BY "DAY_TYPE";

