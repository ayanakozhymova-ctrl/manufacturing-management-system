-- 04_joins.sql — INNER, LEFT, RIGHT, FULL OUTER JOIN, UNION

-- 1. Өнімдер және олардың категориялары
SELECT p.product_name, c.category_name, p.sale_price
FROM products p
INNER JOIN product_categories c 
ON c.category_id = p.category_id
ORDER BY c.category_name;

-- 2. Өндіріс тапсырысы: өнім және желі атауымен
SELECT o.production_order_id, p.product_name, l.line_name, o.planned_qty, o.status
FROM production_orders o
INNER JOIN products p 
ON p.product_id = o.product_id
INNER JOIN production_lines l 
ON l.line_id = o.line_id
ORDER BY o.production_order_id
LIMIT 50;

-- 3. Өнім рецептурасы (BOM): шикізат, өлшем бірлігі
SELECT p.product_name, m.material_name, b.quantity_per_unit, u.unit_code
FROM bills_of_materials b
INNER JOIN products p  
ON p.product_id  = b.product_id
INNER JOIN materials m 
ON m.material_id = b.material_id
INNER JOIN units u     
ON u.unit_id     = m.unit_id
ORDER BY p.product_name, m.material_name;

-- 4. Барлық қызметкерлер және олар ашқан тапсырыстар саны
SELECT e.employee_id, e.first_name, e.last_name, COUNT(o.production_order_id) AS orders_created
FROM employees e
LEFT JOIN production_orders o 
ON o.created_by = e.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY orders_created DESC
LIMIT 20;

-- 5. Ешқандай рецептурада қолданылмайтын шикізат
SELECT m.material_id, m.material_name
FROM materials m
LEFT JOIN bills_of_materials b 
ON b.material_id = m.material_id
WHERE b.bom_id IS NULL;

-- 6. Барлық өндіріс желілері және олардағы тапсырыстар саны
SELECT l.line_name, COUNT(o.production_order_id) AS orders_count
FROM production_orders o
RIGHT JOIN production_lines l 
ON l.line_id = o.line_id
GROUP BY l.line_id, l.line_name
ORDER BY orders_count DESC;

-- 7. Желілер және қызметкерлер: екі жақтағы барлық жолдар шығады
SELECT l.line_name, e.first_name, e.last_name
FROM production_lines l
FULL OUTER JOIN employees e 
ON e.employee_id = l.manager_id
ORDER BY l.line_name
LIMIT 20;

-- 8. 7-сұраныстың баламасы: LEFT JOIN + RIGHT JOIN
SELECT l.line_name, e.first_name, e.last_name
FROM production_lines l
LEFT JOIN employees e 
ON e.employee_id = l.manager_id
UNION
SELECT l.line_name, e.first_name, e.last_name
FROM production_lines l
RIGHT JOIN employees e 
ON e.employee_id = l.manager_id
ORDER BY line_name
LIMIT 20;
