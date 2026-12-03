-- =====================================================================
-- 04_joins.sql — INNER, LEFT, RIGHT, FULL OUTER JOIN, UNION
-- =====================================================================

-- 1. [INNER, 2 кесте] Өнімдер және олардың категориялары
SELECT p.product_name, c.category_name, p.sale_price
FROM products p
INNER JOIN product_categories c ON c.category_id = p.category_id
ORDER BY c.category_name;

-- 2. [INNER, 3 кесте] Өндіріс тапсырысы: өнім және желі атауымен
SELECT o.production_order_id, p.product_name, l.line_name, o.planned_qty, o.status
FROM production_orders o
INNER JOIN products p ON p.product_id = o.product_id
INNER JOIN production_lines l ON l.line_id = o.line_id
ORDER BY o.production_order_id
LIMIT 50;

-- 3. [INNER, 4 кесте] Өнім рецептурасы (BOM): шикізат, өлшем бірлігі
SELECT p.product_name, m.material_name, b.quantity_per_unit, u.unit_code
FROM bills_of_materials b
INNER JOIN products p  ON p.product_id  = b.product_id
INNER JOIN materials m ON m.material_id = b.material_id
INNER JOIN units u     ON u.unit_id     = m.unit_id
ORDER BY p.product_name, m.material_name;

-- 4. [LEFT JOIN] Барлық қызметкерлер және олар ашқан тапсырыстар саны
--    (тапсырыс ашпағандарда 0 болады)
SELECT e.employee_id, e.first_name, e.last_name, COUNT(o.production_order_id) AS orders_created
FROM employees e
LEFT JOIN production_orders o ON o.created_by = e.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY orders_created DESC
LIMIT 20;

-- 5. [LEFT JOIN + IS NULL] Ешқандай рецептурада қолданылмайтын шикізат
--    (нәтиже бос болуы мүмкін — бұл да дұрыс)
SELECT m.material_id, m.material_name
FROM materials m
LEFT JOIN bills_of_materials b ON b.material_id = m.material_id
WHERE b.bom_id IS NULL;

-- 6. [RIGHT JOIN] Барлық өндіріс желілері және олардағы тапсырыстар саны
SELECT l.line_name, COUNT(o.production_order_id) AS orders_count
FROM production_orders o
RIGHT JOIN production_lines l ON l.line_id = o.line_id
GROUP BY l.line_id, l.line_name
ORDER BY orders_count DESC;

-- 7. [FULL OUTER JOIN] Менеджерлер/бригадирлер (лауазым 2 және 3) және желілер:
--    желісі жоқ менеджерлер де, менеджері жоқ желілер де көрінеді
SELECT e.first_name, e.last_name, l.line_name
FROM (SELECT * FROM employees WHERE position_id IN (2, 3)) e
FULL OUTER JOIN production_lines l ON l.manager_id = e.employee_id
ORDER BY l.line_name NULLS LAST;

-- 8. [FULL JOIN — UNION арқылы] Жоғарыдағы 7-сұраныстың баламасы: LEFT JOIN + RIGHT JOIN
--    (MySQL-де FULL JOIN жоқ, сондықтан осылай жасалады)
SELECT e.first_name, e.last_name, l.line_name
FROM (SELECT * FROM employees WHERE position_id IN (2, 3)) e
LEFT JOIN production_lines l ON l.manager_id = e.employee_id
UNION
SELECT e.first_name, e.last_name, l.line_name
FROM (SELECT * FROM employees WHERE position_id IN (2, 3)) e
RIGHT JOIN production_lines l ON l.manager_id = e.employee_id
ORDER BY line_name NULLS LAST;

-- 9. [INNER, 5 кесте] Ақаулар: ақау түрі, өнім, желі, тексерген инспектор
SELECT p.product_name, l.line_name, dt.defect_name, dt.severity, d.quantity,
       e.first_name || ' ' || e.last_name AS inspector
FROM defects d
INNER JOIN defect_types dt      ON dt.defect_type_id = d.defect_type_id
INNER JOIN quality_checks qc    ON qc.check_id = d.check_id
INNER JOIN employees e          ON e.employee_id = qc.inspector_id
INNER JOIN production_results r ON r.result_id = qc.result_id
INNER JOIN production_orders o  ON o.production_order_id = r.production_order_id
INNER JOIN products p           ON p.product_id = o.product_id
INNER JOIN production_lines l   ON l.line_id = o.line_id
ORDER BY d.quantity DESC
LIMIT 20;

-- 10. [INNER, 4 кесте] Сатып алу тапсырыстары: жеткізуші, қойма, жауапты қызметкер
SELECT po.purchase_order_id, s.supplier_name, w.warehouse_name,
       e.last_name AS buyer, po.order_date, po.status, po.total_amount
FROM purchase_orders po
INNER JOIN suppliers s  ON s.supplier_id  = po.supplier_id
INNER JOIN warehouses w ON w.warehouse_id = po.warehouse_id
INNER JOIN employees e  ON e.employee_id  = po.employee_id
ORDER BY po.order_date DESC
LIMIT 20;
