-- =====================================================================
-- 01_basic_queries.sql — негізгі SELECT, DISTINCT, ORDER BY, LIMIT
-- =====================================================================

-- 1. Өнімдер тізімінің алғашқы 10 жолы
SELECT * FROM products LIMIT 10;

-- 2. Өндіріс тапсырыстарында қандай статустар бар (қайталанбайтын мәндер)
SELECT DISTINCT status FROM production_orders;

-- 3. Ең қымбат 5 өнім
SELECT product_name, sale_price
FROM products
ORDER BY sale_price DESC
LIMIT 5;

-- 4. Жалақысы ең жоғары 10 қызметкер
SELECT first_name, last_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 10;

-- 5. Жеткізушілер орналасқан қалалар (алфавит бойынша)
SELECT DISTINCT city
FROM suppliers
ORDER BY city;
