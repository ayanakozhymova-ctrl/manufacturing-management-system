-- =====================================================================
-- 02_filtering.sql — WHERE, AND, OR, NOT, BETWEEN, IN, LIKE, IS NULL
-- (10 сұраныс, оның 3-еуі көп шартты)
-- =====================================================================

-- 1. Бағасы 100 000-нан жоғары өнімдер
SELECT product_name, sale_price
FROM products
WHERE sale_price > 100000
ORDER BY sale_price DESC;

-- 2. [КӨП ШАРТ] 2026 жылы аяқталған және көлемі 1000+ тапсырыстар
SELECT production_order_id, product_id, planned_qty, start_date
FROM production_orders
WHERE status = 'completed'
  AND planned_qty >= 1000
  AND start_date >= '2026-01-01'
ORDER BY start_date;

-- 3. [КӨП ШАРТ] Рейтингі жоғары (4–5) НЕМЕСЕ Алматыдағы жеткізушілер
SELECT supplier_name, city, rating
FROM suppliers
WHERE rating >= 4 OR city = 'Almaty'
ORDER BY rating DESC;

-- 4. Жұмыс істемейтін (белсенді емес) қызметкерлер (NOT)
SELECT employee_id, first_name, last_name, hire_date
FROM employees
WHERE NOT is_active;

-- 5. 2026 жылдың 1-тоқсанында басталған тапсырыстар (BETWEEN)
SELECT production_order_id, product_id, start_date, status
FROM production_orders
WHERE start_date BETWEEN '2026-01-01' AND '2026-03-31'
ORDER BY start_date;

-- 6. Алғашқы үш категорияның өнімдері (IN)
SELECT product_name, category_id
FROM products
WHERE category_id IN (1, 2, 3);

-- 7. Атауында "Steel" сөзі бар шикізат (LIKE)
SELECT material_code, material_name, unit_cost
FROM materials
WHERE material_name LIKE '%Steel%';

-- 8. Әлі аяқталмаған тапсырыстар: аяқталу күні жоқ (IS NULL)
SELECT production_order_id, status, start_date
FROM production_orders
WHERE end_date IS NULL
ORDER BY start_date;

-- 9. Құны 1000–5000 аралығындағы шикізат
SELECT material_name, unit_cost
FROM materials
WHERE unit_cost BETWEEN 1000 AND 5000
ORDER BY unit_cost;

-- 10. [КӨП ШАРТ] 2020 жылдан кейін жұмысқа алынған, белсенді, жалақысы 400 000+
SELECT first_name, last_name, hire_date, salary
FROM employees
WHERE hire_date > '2020-01-01'
  AND is_active = TRUE
  AND salary > 400000
ORDER BY salary DESC;
