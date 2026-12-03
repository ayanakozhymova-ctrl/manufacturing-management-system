-- =====================================================================
-- 03_constraints.sql — қосымша шектеулер мен индекстер
-- Орындау: 01 және 02 файлдардан кейін
-- =====================================================================

-- Қосымша CHECK шектеулері
ALTER TABLE employees  ADD CONSTRAINT chk_employee_hire_date CHECK (hire_date >= DATE '1990-01-01');
ALTER TABLE suppliers  ADD CONSTRAINT chk_supplier_email     CHECK (email LIKE '%@%');
ALTER TABLE production_orders ADD CONSTRAINT chk_planned_qty_max CHECK (planned_qty <= 10000);

-- Қосымша UNIQUE шектеулері
ALTER TABLE products  ADD CONSTRAINT uq_product_name  UNIQUE (product_name);
ALTER TABLE materials ADD CONSTRAINT uq_material_name UNIQUE (material_name);

-- JOIN және сүзуді жылдамдататын индекстер
CREATE INDEX idx_bom_material      ON bills_of_materials(material_id);
CREATE INDEX idx_results_order     ON production_results(production_order_id);
CREATE INDEX idx_qc_result         ON quality_checks(result_id);
CREATE INDEX idx_defects_check     ON defects(check_id);
CREATE INDEX idx_poi_material      ON purchase_order_items(material_id);
CREATE INDEX idx_inventory_wh      ON inventory(warehouse_id);
CREATE INDEX idx_orders_line       ON production_orders(line_id);

-- Тексеру: кестелердегі шектеулер тізімі
SELECT conrelid::regclass AS table_name, conname, contype
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace AND contype IN ('c','u')
ORDER BY 1, 2;
