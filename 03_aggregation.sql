-- =====================================================================
-- 03_aggregation.sql — COUNT/SUM/AVG/MIN/MAX, GROUP BY, HAVING
-- =====================================================================

-- ------------------------ A. АГРЕГАТТАУ (5) ---------------------------
-- A1. Барлық өндіріс тапсырыстарының саны
SELECT COUNT(*) AS total_orders FROM production_orders;

-- A2. Жалпы өндірілген және ақаулы өнім
SELECT SUM(produced_qty) AS total_produced, SUM(defective_qty) AS total_defective
FROM production_results;

-- A3. Қызметкерлердің орташа жалақысы
SELECT ROUND(AVG(salary), 2) AS avg_salary FROM employees;

-- A4. Ең арзан және ең қымбат өнім бағасы
SELECT MIN(sale_price) AS min_price, MAX(sale_price) AS max_price FROM products;

-- A5. Қабылданған сатып алу тапсырыстарының жалпы сомасы
SELECT SUM(total_amount) AS received_purchases
FROM purchase_orders
WHERE status = 'received';

-- ------------------------ B. GROUP BY (5) -----------------------------
-- B1. Статус бойынша тапсырыстар саны
SELECT status, COUNT(*) AS cnt
FROM production_orders
GROUP BY status
ORDER BY cnt DESC;

-- B2. Категория бойынша өнімдер саны
SELECT category_id, COUNT(*) AS products_count
FROM products
GROUP BY category_id
ORDER BY category_id;

-- B3. Лауазым бойынша қызметкерлер саны және орташа жалақы
SELECT position_id, COUNT(*) AS employees_count, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
GROUP BY position_id
ORDER BY position_id;

-- B4. Ауысым бойынша өндірілген өнім
SELECT shift, SUM(produced_qty) AS produced, SUM(defective_qty) AS defective
FROM production_results
GROUP BY shift;

-- B5. Жеткізуші бойынша сатып алу тапсырыстары саны мен сомасы
SELECT supplier_id, COUNT(*) AS orders_count, SUM(total_amount) AS total_sum
FROM purchase_orders
GROUP BY supplier_id
ORDER BY total_sum DESC;

-- ------------------------ C. HAVING (5, WHERE + HAVING) ---------------
-- WHERE ЖОЛДАРДЫ топтауға ДЕЙІН сүзеді, HAVING ТОПТАРДЫ топтаудан КЕЙІН сүзеді.

-- C1. Аяқталған тапсырыстар саны 20-дан көп желілер
SELECT line_id, COUNT(*) AS completed_orders
FROM production_orders
WHERE status = 'completed'
GROUP BY line_id
HAVING COUNT(*) > 20
ORDER BY completed_orders DESC;

-- C2. Кемінде 6 қабылданған тапсырысы бар жеткізушілер
SELECT supplier_id, COUNT(*) AS received_orders
FROM purchase_orders
WHERE status = 'received'
GROUP BY supplier_id
HAVING COUNT(*) >= 6
ORDER BY received_orders DESC;

-- C3. 2026 жылы ақауы 100 данадан асқан тапсырыстар
SELECT production_order_id, SUM(defective_qty) AS defective
FROM production_results
WHERE result_date >= '2026-01-01'
GROUP BY production_order_id
HAVING SUM(defective_qty) > 100
ORDER BY defective DESC;

-- C4. Белсенді қызметкерлер арасында орташа жалақысы 400 000-нан жоғары лауазымдар
SELECT position_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
WHERE is_active = TRUE
GROUP BY position_id
HAVING AVG(salary) > 400000;

-- C5. 2026 жылы шикізат шығыны жоспардан 4%-дан артық асқан материалдар
SELECT material_id,
       SUM(planned_qty) AS planned,
       SUM(actual_qty)  AS actual
FROM material_usage
WHERE usage_date >= '2026-01-01'
GROUP BY material_id
HAVING SUM(actual_qty) > SUM(planned_qty) * 1.04
ORDER BY material_id;
