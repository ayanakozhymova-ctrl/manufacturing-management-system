[database_documentation.md](https://github.com/user-attachments/files/35860333/database_documentation.md)
# Деректер қорының құжаттамасы

**Жоба:** Manufacturing Management System (Case 23)  
**ДҚБЖ:** PostgreSQL  
**База:** `manufacturing_db`, 20 кесте, 3NF

## Кестелер арасындағы негізгі байланыстар

- `product_categories` 1:M `products` — әр өнім бір категорияға жатады
- `products` M:M `materials` — `bills_of_materials` аралық кестесі арқылы (өнім рецептурасы)
- `production_lines` 1:M `production_orders`, `products` 1:M `production_orders`
- `production_orders` 1:M `material_usage`, `production_orders` 1:M `production_results`
- `production_results` 1:M `quality_checks` 1:M `defects`
- `suppliers` 1:M `purchase_orders` 1:M `purchase_order_items` M:1 `materials`
- `warehouses` 1:M `inventory`, `warehouses` 1:M `stock_movements`
- `positions` 1:M `employees`; `employees` басқарады `production_lines`

## Кестелер сөздігі

### 1. `units`
Өлшем бірліктері (дана, кг, литр, метр...)

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| unit_id | SERIAL | **PK** |
| unit_name | VARCHAR(30) | NOT NULL, UNIQUE |
| unit_code | VARCHAR(10) | NOT NULL, UNIQUE |

### 2. `product_categories`
Өнім категориялары

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| category_id | SERIAL | **PK** |
| category_name | VARCHAR(80) | NOT NULL, UNIQUE |
| description | TEXT | — |

### 3. `positions`
Лауазымдар және базалық жалақы

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| position_id | SERIAL | **PK** |
| position_name | VARCHAR(60) | NOT NULL, UNIQUE |
| base_salary | NUMERIC(12,2) | NOT NULL, CHECK (base_salary >= 0) |

### 4. `defect_types`
Ақау түрлері және қауырттылық деңгейі

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| defect_type_id | SERIAL | **PK** |
| defect_name | VARCHAR(80) | NOT NULL, UNIQUE |
| severity | VARCHAR(10) | NOT NULL, CHECK (severity IN ('minor','major','critical')) |

### 5. `suppliers`
Шикізат жеткізушілер

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| supplier_id | SERIAL | **PK** |
| supplier_name | VARCHAR(120) | NOT NULL |
| contact_person | VARCHAR(100) | — |
| phone | VARCHAR(25) | — |
| email | VARCHAR(100) | UNIQUE |
| city | VARCHAR(60) | — |
| rating | SMALLINT | CHECK (rating BETWEEN 1 AND 5) |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

### 6. `warehouses`
Қоймалар

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| warehouse_id | SERIAL | **PK** |
| warehouse_name | VARCHAR(80) | NOT NULL, UNIQUE |
| city | VARCHAR(60) | NOT NULL |
| address | VARCHAR(200) | — |
| capacity_m3 | NUMERIC(10,2) | CHECK (capacity_m3 > 0) |

### 7. `employees`
Қызметкерлер

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| employee_id | SERIAL | **PK** |
| first_name | VARCHAR(50) | NOT NULL |
| last_name | VARCHAR(50) | NOT NULL |
| position_id | INT | **FK** → positions(position_id), NOT NULL |
| phone | VARCHAR(25) | — |
| email | VARCHAR(100) | UNIQUE |
| hire_date | DATE | NOT NULL, DEFAULT CURRENT_DATE |
| salary | NUMERIC(12,2) | NOT NULL, CHECK (salary >= 0) |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |

### 8. `production_lines`
Өндіріс желілері

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| line_id | SERIAL | **PK** |
| line_name | VARCHAR(60) | NOT NULL, UNIQUE |
| capacity_per_day | INT | NOT NULL, CHECK (capacity_per_day > 0) |
| status | VARCHAR(20) | NOT NULL, CHECK (status IN ('active','maintenance','stopped')) |
| manager_id | INT | **FK** → employees(employee_id) |

### 9. `products`
Шығарылатын дайын өнімдер

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| product_id | SERIAL | **PK** |
| sku | VARCHAR(30) | NOT NULL, UNIQUE |
| product_name | VARCHAR(120) | NOT NULL |
| category_id | INT | **FK** → product_categories(category_id), NOT NULL |
| unit_id | INT | **FK** → units(unit_id), NOT NULL |
| sale_price | NUMERIC(12,2) | NOT NULL, CHECK (sale_price > 0) |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |

### 10. `materials`
Шикізат және материалдар

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| material_id | SERIAL | **PK** |
| material_code | VARCHAR(30) | NOT NULL, UNIQUE |
| material_name | VARCHAR(120) | NOT NULL |
| unit_id | INT | **FK** → units(unit_id), NOT NULL |
| unit_cost | NUMERIC(12,2) | NOT NULL, CHECK (unit_cost >= 0) |
| min_stock_level | NUMERIC(12,3) | NOT NULL, CHECK (min_stock_level >= 0) |
| default_supplier_id | INT | **FK** → suppliers(supplier_id) |

### 11. `bills_of_materials`
Өнім рецептурасы (BOM): өнім мен шикізат арасындағы көп-көпке байланыстың аралық кестесі

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| bom_id | SERIAL | **PK** |
| product_id | INT | **FK** → products(product_id), NOT NULL |
| material_id | INT | **FK** → materials(material_id), NOT NULL |
| quantity_per_unit | NUMERIC(12,4) | NOT NULL, CHECK (quantity_per_unit > 0) |
| version | SMALLINT | NOT NULL, DEFAULT 1 |

Кестелік шектеулер: `UNIQUE (product_id, material_id)`

### 12. `production_orders`
Өндіріс тапсырыстары

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| production_order_id | SERIAL | **PK** |
| product_id | INT | **FK** → products(product_id), NOT NULL |
| line_id | INT | **FK** → production_lines(line_id), NOT NULL |
| created_by | INT | **FK** → employees(employee_id), NOT NULL |
| planned_qty | INT | NOT NULL, CHECK (planned_qty > 0) |
| start_date | DATE | NOT NULL |
| end_date | DATE | — |
| status | VARCHAR(20) | NOT NULL, CHECK (status IN ('planned','in_progress','completed','cancelled')) |
| created_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

Кестелік шектеулер: `CHECK (end_date IS NULL OR end_date >= start_date)`

### 13. `material_usage`
Тапсырыс бойынша шикізат шығыны (жоспар және нақты)

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| usage_id | SERIAL | **PK** |
| production_order_id | INT | **FK** → production_orders(production_order_id), NOT NULL |
| material_id | INT | **FK** → materials(material_id), NOT NULL |
| planned_qty | NUMERIC(14,3) | NOT NULL, CHECK (planned_qty >= 0) |
| actual_qty | NUMERIC(14,3) | NOT NULL, CHECK (actual_qty >= 0) |
| usage_date | DATE | NOT NULL |

Кестелік шектеулер: `UNIQUE (production_order_id, material_id)`

### 14. `production_results`
Өндіріс нәтижесі: өндірілген, жарамды және ақаулы өнім саны

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| result_id | SERIAL | **PK** |
| production_order_id | INT | **FK** → production_orders(production_order_id), NOT NULL |
| result_date | DATE | NOT NULL |
| shift | VARCHAR(10) | NOT NULL, CHECK (shift IN ('day','evening','night')) |
| produced_qty | INT | NOT NULL, CHECK (produced_qty >= 0) |
| good_qty | INT | NOT NULL, CHECK (good_qty >= 0) |
| defective_qty | INT | NOT NULL, CHECK (defective_qty >= 0) |

Кестелік шектеулер: `CHECK (good_qty + defective_qty = produced_qty)`

### 15. `quality_checks`
Сапаны тексеру (инспектор, таңдама, нәтиже)

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| check_id | SERIAL | **PK** |
| result_id | INT | **FK** → production_results(result_id), NOT NULL |
| inspector_id | INT | **FK** → employees(employee_id), NOT NULL |
| check_date | DATE | NOT NULL |
| sample_size | INT | NOT NULL, CHECK (sample_size > 0) |
| passed | BOOLEAN | NOT NULL |
| notes | TEXT | — |

### 16. `defects`
Сапа тексеруінде табылған ақаулар

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| defect_id | SERIAL | **PK** |
| check_id | INT | **FK** → quality_checks(check_id), NOT NULL |
| defect_type_id | INT | **FK** → defect_types(defect_type_id), NOT NULL |
| quantity | INT | NOT NULL, CHECK (quantity > 0) |
| description | TEXT | — |

### 17. `inventory`
Қоймадағы шикізат пен дайын өнім қалдығы

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| inventory_id | SERIAL | **PK** |
| warehouse_id | INT | **FK** → warehouses(warehouse_id), NOT NULL |
| material_id | INT | **FK** → materials(material_id) |
| product_id | INT | **FK** → products(product_id) |
| quantity | NUMERIC(14,3) | NOT NULL, CHECK (quantity >= 0) |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

Кестелік шектеулер: `CHECK ((material_id IS NOT NULL)::int + (product_id IS NOT NULL)::int = 1)`

### 18. `stock_movements`
Қойма қозғалысы (кіріс, шығыс, түзету)

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| movement_id | SERIAL | **PK** |
| warehouse_id | INT | **FK** → warehouses(warehouse_id), NOT NULL |
| material_id | INT | **FK** → materials(material_id) |
| product_id | INT | **FK** → products(product_id) |
| movement_type | VARCHAR(10) | NOT NULL, CHECK (movement_type IN ('IN','OUT','ADJUST')) |
| quantity | NUMERIC(14,3) | NOT NULL, CHECK (quantity > 0) |
| movement_date | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| reason | VARCHAR(30) | NOT NULL, CHECK (reason IN ('purchase','production_use','production_output','sale','inventory_adjust','other')) |
| employee_id | INT | **FK** → employees(employee_id) |

Кестелік шектеулер: `CHECK ((material_id IS NOT NULL)::int + (product_id IS NOT NULL)::int = 1)`

### 19. `purchase_orders`
Шикізатқа сатып алу тапсырыстары

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| purchase_order_id | SERIAL | **PK** |
| supplier_id | INT | **FK** → suppliers(supplier_id), NOT NULL |
| warehouse_id | INT | **FK** → warehouses(warehouse_id), NOT NULL |
| employee_id | INT | **FK** → employees(employee_id), NOT NULL |
| order_date | DATE | NOT NULL |
| expected_date | DATE | — |
| status | VARCHAR(20) | NOT NULL, CHECK (status IN ('ordered','received','cancelled')) |
| total_amount | NUMERIC(14,2) | NOT NULL, CHECK (total_amount >= 0) |

### 20. `purchase_order_items`
Сатып алу тапсырысының позициялары

| Баған | Түрі | Шектеулер / байланыс |
|---|---|---|
| item_id | SERIAL | **PK** |
| purchase_order_id | INT | **FK** → purchase_orders(purchase_order_id), NOT NULL |
| material_id | INT | **FK** → materials(material_id), NOT NULL |
| quantity | NUMERIC(14,3) | NOT NULL, CHECK (quantity > 0) |
| unit_price | NUMERIC(12,2) | NOT NULL, CHECK (unit_price >= 0) |

Кестелік шектеулер: `UNIQUE (purchase_order_id, material_id)`
