-- =====================================================================
-- CASE 23: MANUFACTURING MANAGEMENT SYSTEM
-- DDL (PostgreSQL). 20 кесте, 3NF
-- Орындау: psql -U postgres -f 01_ddl_manufacturing.sql
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. АНЫҚТАМАЛЫҚТАР
-- ---------------------------------------------------------------------
CREATE TABLE units (
    unit_id     SERIAL PRIMARY KEY,
    unit_name   VARCHAR(30) NOT NULL UNIQUE,
    unit_code   VARCHAR(10) NOT NULL UNIQUE
);

CREATE TABLE product_categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE,
    description   TEXT
);

CREATE TABLE positions (
    position_id   SERIAL PRIMARY KEY,
    position_name VARCHAR(60) NOT NULL UNIQUE,
    base_salary   NUMERIC(12,2) NOT NULL CHECK (base_salary >= 0)
);

CREATE TABLE defect_types (
    defect_type_id SERIAL PRIMARY KEY,
    defect_name    VARCHAR(80) NOT NULL UNIQUE,
    severity       VARCHAR(10) NOT NULL DEFAULT 'minor'
                   CHECK (severity IN ('minor','major','critical'))
);

CREATE TABLE suppliers (
    supplier_id    SERIAL PRIMARY KEY,
    supplier_name  VARCHAR(120) NOT NULL,
    contact_person VARCHAR(100),
    phone          VARCHAR(25),
    email          VARCHAR(100) UNIQUE,
    city           VARCHAR(60),
    rating         SMALLINT DEFAULT 3 CHECK (rating BETWEEN 1 AND 5),
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE warehouses (
    warehouse_id   SERIAL PRIMARY KEY,
    warehouse_name VARCHAR(80) NOT NULL UNIQUE,
    city           VARCHAR(60) NOT NULL,
    address        VARCHAR(200),
    capacity_m3    NUMERIC(10,2) CHECK (capacity_m3 > 0)
);

-- ---------------------------------------------------------------------
-- 2. ҚЫЗМЕТКЕРЛЕР ЖӘНЕ ӨНДІРІС ЛИНИЯЛАРЫ
-- ---------------------------------------------------------------------
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    position_id INT NOT NULL REFERENCES positions(position_id),
    phone       VARCHAR(25),
    email       VARCHAR(100) UNIQUE,
    hire_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    salary      NUMERIC(12,2) NOT NULL CHECK (salary >= 0),
    is_active   BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE production_lines (
    line_id          SERIAL PRIMARY KEY,
    line_name        VARCHAR(60) NOT NULL UNIQUE,
    capacity_per_day INT NOT NULL CHECK (capacity_per_day > 0),
    status           VARCHAR(20) NOT NULL DEFAULT 'active'
                     CHECK (status IN ('active','maintenance','stopped')),
    manager_id       INT REFERENCES employees(employee_id)
);

-- ---------------------------------------------------------------------
-- 3. ӨНІМДЕР, ШИКІЗАТ ЖӘНЕ BOM (M:M)
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,
    sku          VARCHAR(30) NOT NULL UNIQUE,
    product_name VARCHAR(120) NOT NULL,
    category_id  INT NOT NULL REFERENCES product_categories(category_id),
    unit_id      INT NOT NULL REFERENCES units(unit_id),
    sale_price   NUMERIC(12,2) NOT NULL CHECK (sale_price > 0),
    is_active    BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE materials (
    material_id        SERIAL PRIMARY KEY,
    material_code      VARCHAR(30) NOT NULL UNIQUE,
    material_name      VARCHAR(120) NOT NULL,
    unit_id            INT NOT NULL REFERENCES units(unit_id),
    unit_cost          NUMERIC(12,2) NOT NULL CHECK (unit_cost >= 0),
    min_stock_level    NUMERIC(12,3) NOT NULL DEFAULT 0 CHECK (min_stock_level >= 0),
    default_supplier_id INT REFERENCES suppliers(supplier_id)
);

-- Junction table: өнім <-> шикізат (рецептура)
CREATE TABLE bills_of_materials (
    bom_id           SERIAL PRIMARY KEY,
    product_id       INT NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    material_id      INT NOT NULL REFERENCES materials(material_id),
    quantity_per_unit NUMERIC(12,4) NOT NULL CHECK (quantity_per_unit > 0),
    version          SMALLINT NOT NULL DEFAULT 1,
    UNIQUE (product_id, material_id)
);

-- ---------------------------------------------------------------------
-- 4. ӨНДІРІС ПРОЦЕСІ
-- ---------------------------------------------------------------------
CREATE TABLE production_orders (
    production_order_id SERIAL PRIMARY KEY,
    product_id   INT NOT NULL REFERENCES products(product_id),
    line_id      INT NOT NULL REFERENCES production_lines(line_id),
    created_by   INT NOT NULL REFERENCES employees(employee_id),
    planned_qty  INT NOT NULL CHECK (planned_qty > 0),
    start_date   DATE NOT NULL,
    end_date     DATE,
    status       VARCHAR(20) NOT NULL DEFAULT 'planned'
                 CHECK (status IN ('planned','in_progress','completed','cancelled')),
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE material_usage (
    usage_id            SERIAL PRIMARY KEY,
    production_order_id INT NOT NULL REFERENCES production_orders(production_order_id) ON DELETE CASCADE,
    material_id         INT NOT NULL REFERENCES materials(material_id),
    planned_qty         NUMERIC(14,3) NOT NULL CHECK (planned_qty >= 0),
    actual_qty          NUMERIC(14,3) NOT NULL CHECK (actual_qty >= 0),
    usage_date          DATE NOT NULL,
    UNIQUE (production_order_id, material_id)
);

CREATE TABLE production_results (
    result_id           SERIAL PRIMARY KEY,
    production_order_id INT NOT NULL REFERENCES production_orders(production_order_id) ON DELETE CASCADE,
    result_date         DATE NOT NULL,
    shift               VARCHAR(10) NOT NULL DEFAULT 'day'
                        CHECK (shift IN ('day','evening','night')),
    produced_qty        INT NOT NULL CHECK (produced_qty >= 0),
    good_qty            INT NOT NULL CHECK (good_qty >= 0),
    defective_qty       INT NOT NULL CHECK (defective_qty >= 0),
    CHECK (good_qty + defective_qty = produced_qty)
);

-- ---------------------------------------------------------------------
-- 5. САПА БАҚЫЛАУЫ
-- ---------------------------------------------------------------------
CREATE TABLE quality_checks (
    check_id     SERIAL PRIMARY KEY,
    result_id    INT NOT NULL REFERENCES production_results(result_id) ON DELETE CASCADE,
    inspector_id INT NOT NULL REFERENCES employees(employee_id),
    check_date   DATE NOT NULL,
    sample_size  INT NOT NULL CHECK (sample_size > 0),
    passed       BOOLEAN NOT NULL,
    notes        TEXT
);

CREATE TABLE defects (
    defect_id      SERIAL PRIMARY KEY,
    check_id       INT NOT NULL REFERENCES quality_checks(check_id) ON DELETE CASCADE,
    defect_type_id INT NOT NULL REFERENCES defect_types(defect_type_id),
    quantity       INT NOT NULL CHECK (quantity > 0),
    description    TEXT
);

-- ---------------------------------------------------------------------
-- 6. ҚОЙМА ЖӘНЕ САТЫП АЛУ
-- ---------------------------------------------------------------------
CREATE TABLE inventory (
    inventory_id SERIAL PRIMARY KEY,
    warehouse_id INT NOT NULL REFERENCES warehouses(warehouse_id),
    material_id  INT REFERENCES materials(material_id),
    product_id   INT REFERENCES products(product_id),
    quantity     NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- жолда не шикізат, не дайын өнім болуы керек
    CHECK ((material_id IS NOT NULL)::int + (product_id IS NOT NULL)::int = 1)
);
CREATE UNIQUE INDEX ux_inventory_material ON inventory(warehouse_id, material_id) WHERE material_id IS NOT NULL;
CREATE UNIQUE INDEX ux_inventory_product  ON inventory(warehouse_id, product_id)  WHERE product_id  IS NOT NULL;

CREATE TABLE stock_movements (
    movement_id   SERIAL PRIMARY KEY,
    warehouse_id  INT NOT NULL REFERENCES warehouses(warehouse_id),
    material_id   INT REFERENCES materials(material_id),
    product_id    INT REFERENCES products(product_id),
    movement_type VARCHAR(10) NOT NULL CHECK (movement_type IN ('IN','OUT','ADJUST')),
    quantity      NUMERIC(14,3) NOT NULL CHECK (quantity > 0),
    movement_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reason        VARCHAR(30) NOT NULL DEFAULT 'other'
                  CHECK (reason IN ('purchase','production_use','production_output','sale','inventory_adjust','other')),
    employee_id   INT REFERENCES employees(employee_id),
    CHECK ((material_id IS NOT NULL)::int + (product_id IS NOT NULL)::int = 1)
);

CREATE TABLE purchase_orders (
    purchase_order_id SERIAL PRIMARY KEY,
    supplier_id   INT NOT NULL REFERENCES suppliers(supplier_id),
    warehouse_id  INT NOT NULL REFERENCES warehouses(warehouse_id),
    employee_id   INT NOT NULL REFERENCES employees(employee_id),
    order_date    DATE NOT NULL,
    expected_date DATE,
    status        VARCHAR(20) NOT NULL DEFAULT 'ordered'
                  CHECK (status IN ('ordered','received','cancelled')),
    total_amount  NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0)
);

CREATE TABLE purchase_order_items (
    item_id           SERIAL PRIMARY KEY,
    purchase_order_id INT NOT NULL REFERENCES purchase_orders(purchase_order_id) ON DELETE CASCADE,
    material_id       INT NOT NULL REFERENCES materials(material_id),
    quantity          NUMERIC(14,3) NOT NULL CHECK (quantity > 0),
    unit_price        NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    UNIQUE (purchase_order_id, material_id)
);

-- Жиі қолданылатын сұраныстарға индекстер
CREATE INDEX idx_po_product   ON production_orders(product_id);
CREATE INDEX idx_po_status    ON production_orders(status);
CREATE INDEX idx_mu_material  ON material_usage(material_id);
CREATE INDEX idx_sm_date      ON stock_movements(movement_date);
