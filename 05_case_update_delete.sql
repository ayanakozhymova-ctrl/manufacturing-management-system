-- =====================================================================
-- 05_case_update_delete.sql — CASE, UPDATE, DELETE, ALTER, DROP
-- ЕСКЕРТУ: бұл файл деректерді өзгертеді. Басқа сұраныстардан КЕЙІН орындаңыз.
-- =====================================================================

-- ------------------------------ CASE (4) ------------------------------
-- CASE 1. Өнімдерді баға бойынша сегменттеу
SELECT product_name, sale_price,
       CASE WHEN sale_price < 10000  THEN 'Budget'
            WHEN sale_price < 100000 THEN 'Mid-range'
            ELSE 'Premium' END AS price_segment
FROM products
ORDER BY sale_price;

-- CASE 2. Өндіріс партиясының сапа статусы (ақау пайызы бойынша)
SELECT result_id, produced_qty, defective_qty,
       ROUND(defective_qty * 100.0 / NULLIF(produced_qty, 0), 2) AS defect_pct,
       CASE WHEN defective_qty * 100.0 / NULLIF(produced_qty, 0) < 2 THEN 'Excellent'
            WHEN defective_qty * 100.0 / NULLIF(produced_qty, 0) < 5 THEN 'Acceptable'
            ELSE 'Critical' END AS quality_status
FROM production_results
ORDER BY defect_pct DESC
LIMIT 30;

-- CASE 3. Қызметкерлерге бонус: лауазымға қарай
SELECT first_name, last_name, position_id, salary,
       CASE position_id
            WHEN 1 THEN salary * 0.05
            WHEN 4 THEN salary * 0.08
            WHEN 2 THEN salary * 0.10
            WHEN 3 THEN salary * 0.15
            ELSE salary * 0.03 END AS bonus
FROM employees
WHERE is_active = TRUE
ORDER BY bonus DESC
LIMIT 20;

-- CASE 4. Қоймадағы шикізат қалдығының статусы
SELECT w.warehouse_name, m.material_name, i.quantity, m.min_stock_level,
       CASE WHEN i.quantity < m.min_stock_level       THEN 'REORDER NOW'
            WHEN i.quantity < m.min_stock_level * 1.5 THEN 'Low'
            ELSE 'OK' END AS stock_status
FROM inventory i
JOIN materials m  ON m.material_id  = i.material_id
JOIN warehouses w ON w.warehouse_id = i.warehouse_id
ORDER BY stock_status, w.warehouse_name
LIMIT 30;

-- ------------------------------ UPDATE (2) ----------------------------
-- UPDATE 1. Белсенді операторлардың жалақысын 5%-ға көтеру
SELECT employee_id, salary FROM employees WHERE position_id = 1 AND is_active = TRUE LIMIT 3;  -- алдында
UPDATE employees
SET salary = ROUND(salary * 1.05, 0)
WHERE position_id = 1 AND is_active = TRUE;
SELECT employee_id, salary FROM employees WHERE position_id = 1 AND is_active = TRUE LIMIT 3;  -- кейін

-- UPDATE 2. Килограммен өлшенетін шикізат бағасын 3%-ға көтеру
UPDATE materials
SET unit_cost = ROUND(unit_cost * 1.03, 2)
WHERE unit_id = 2;

-- ------------------------------ DELETE (1) ----------------------------
-- 2025 жылдың наурызына дейінгі бас тартылған тапсырыстарды жою
-- (оларға байланысты material_usage/results жазбалары жоқ, сондықтан қауіпсіз)
SELECT COUNT(*) AS to_delete FROM production_orders
WHERE status = 'cancelled' AND start_date < '2025-03-01';

DELETE FROM production_orders
WHERE status = 'cancelled' AND start_date < '2025-03-01';

-- ------------------------------ ALTER (2) -----------------------------
-- ALTER 1. Өнімдерге шығарылым күні бағанын қосу
ALTER TABLE products ADD COLUMN launch_date DATE;

-- ALTER 2. Жеткізушілерге ел бағанын қосу (әдепкі мәнімен)
ALTER TABLE suppliers ADD COLUMN country VARCHAR(40) DEFAULT 'Kazakhstan';

-- ------------------------------ DROP (1) ------------------------------
-- Уақытша кесте жасап, оны жою
CREATE TABLE temp_defect_report AS
SELECT line_id, COUNT(*) AS orders_count FROM production_orders GROUP BY line_id;

SELECT * FROM temp_defect_report;

DROP TABLE temp_defect_report;
