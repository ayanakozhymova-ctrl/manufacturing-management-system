-- =====================================================================
-- 06_business_analysis.sql — Case 23 бойынша аналитикалық есептер
-- Нәтижелері қорытынды есептегі 10 бизнес-қорытындыға негіз болады
-- =====================================================================

-- 1. Өнімнің өзіндік құны (BOM бойынша) және маржа
SELECT p.product_name, p.sale_price,
       ROUND(SUM(b.quantity_per_unit * m.unit_cost), 2) AS unit_cost,
       ROUND(p.sale_price - SUM(b.quantity_per_unit * m.unit_cost), 2) AS profit_per_unit,
       ROUND((p.sale_price - SUM(b.quantity_per_unit * m.unit_cost)) * 100 / p.sale_price, 1) AS margin_pct
FROM products p
JOIN bills_of_materials b ON b.product_id = p.product_id
JOIN materials m          ON m.material_id = b.material_id
GROUP BY p.product_id, p.product_name, p.sale_price
ORDER BY margin_pct DESC;

-- 2. Өнім бойынша ақау (брак) пайызы
SELECT p.product_name,
       SUM(r.produced_qty)  AS produced,
       SUM(r.defective_qty) AS defective,
       ROUND(SUM(r.defective_qty) * 100.0 / SUM(r.produced_qty), 2) AS defect_pct
FROM production_results r
JOIN production_orders o ON o.production_order_id = r.production_order_id
JOIN products p          ON p.product_id = o.product_id
GROUP BY p.product_id, p.product_name
ORDER BY defect_pct DESC;

-- 3. Өндіріс желісі бойынша ақау пайызы
SELECT l.line_name,
       SUM(r.produced_qty) AS produced,
       ROUND(SUM(r.defective_qty) * 100.0 / SUM(r.produced_qty), 2) AS defect_pct
FROM production_results r
JOIN production_orders o ON o.production_order_id = r.production_order_id
JOIN production_lines l  ON l.line_id = o.line_id
GROUP BY l.line_id, l.line_name
ORDER BY defect_pct DESC;

-- 4. Шикізат қалдығының жеткіліктілігі: қоймалардағы минимумнан төмен позициялар
SELECT w.warehouse_name, m.material_name, i.quantity, m.min_stock_level,
       ROUND(m.min_stock_level - i.quantity, 3) AS shortage
FROM inventory i
JOIN materials m  ON m.material_id  = i.material_id
JOIN warehouses w ON w.warehouse_id = i.warehouse_id
WHERE i.quantity < m.min_stock_level
ORDER BY shortage DESC;

-- 5. Қай шикізат қанша қоймада тапшы (қысқа қорытынды)
SELECT m.material_name, COUNT(*) AS warehouses_with_shortage
FROM inventory i
JOIN materials m ON m.material_id = i.material_id
WHERE i.quantity < m.min_stock_level
GROUP BY m.material_id, m.material_name
ORDER BY warehouses_with_shortage DESC;

-- 6. Шикізатты жоспардан артық жұмсау және шығын сомасы
SELECT m.material_name,
       ROUND(SUM(u.planned_qty), 1) AS planned,
       ROUND(SUM(u.actual_qty), 1)  AS actual,
       ROUND((SUM(u.actual_qty) - SUM(u.planned_qty)) * 100 / SUM(u.planned_qty), 2) AS overuse_pct,
       ROUND(SUM((u.actual_qty - u.planned_qty) * m.unit_cost), 0) AS overuse_cost
FROM material_usage u
JOIN materials m ON m.material_id = u.material_id
GROUP BY m.material_id, m.material_name
ORDER BY overuse_cost DESC
LIMIT 10;

-- 7. Айлық өндіріс динамикасы
SELECT TO_CHAR(result_date, 'YYYY-MM') AS month,
       SUM(produced_qty) AS produced,
       SUM(good_qty)     AS good,
       SUM(defective_qty) AS defective
FROM production_results
GROUP BY TO_CHAR(result_date, 'YYYY-MM')
ORDER BY month;

-- 8. Желілердің жоспарды орындауы (аяқталған тапсырыстар)
SELECT l.line_name,
       SUM(o.planned_qty) AS planned,
       SUM(r.total)       AS produced,
       ROUND(SUM(r.total) * 100.0 / SUM(o.planned_qty), 1) AS fulfillment_pct
FROM production_orders o
JOIN production_lines l ON l.line_id = o.line_id
JOIN (SELECT production_order_id, SUM(produced_qty) AS total
      FROM production_results GROUP BY production_order_id) r
     ON r.production_order_id = o.production_order_id
WHERE o.status = 'completed'
GROUP BY l.line_id, l.line_name
ORDER BY fulfillment_pct DESC;

-- 9. Ақау түрлері бойынша шығын (қауырттылығымен)
SELECT dt.defect_name, dt.severity, SUM(d.quantity) AS total_defects
FROM defects d
JOIN defect_types dt ON dt.defect_type_id = d.defect_type_id
GROUP BY dt.defect_type_id, dt.defect_name, dt.severity
ORDER BY total_defects DESC;

-- 10. Жеткізушілер рейтингі: қабылданған тапсырыстар саны мен сомасы
SELECT s.supplier_name, s.rating,
       COUNT(po.purchase_order_id) AS received_orders,
       COALESCE(SUM(po.total_amount), 0) AS total_spent
FROM suppliers s
LEFT JOIN purchase_orders po ON po.supplier_id = s.supplier_id AND po.status = 'received'
GROUP BY s.supplier_id, s.supplier_name, s.rating
ORDER BY total_spent DESC;

-- 11. Ең көп шикізатқа жұмсалған қаражат (сатып алу бойынша ТОП-10)
SELECT m.material_name, ROUND(SUM(i.quantity * i.unit_price), 0) AS purchase_spend
FROM purchase_order_items i
JOIN purchase_orders po ON po.purchase_order_id = i.purchase_order_id AND po.status = 'received'
JOIN materials m ON m.material_id = i.material_id
GROUP BY m.material_id, m.material_name
ORDER BY purchase_spend DESC
LIMIT 10;
