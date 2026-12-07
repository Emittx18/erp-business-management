-- ==================================================
-- ERP BUSINESS MANAGEMENT SYSTEM
-- Database: PostgreSQL
-- Version: 0.1.0
-- Status: Initial Development
-- ==================================================

BEGIN;

CREATE SCHEMA IF NOT EXISTS erp;

SET LOCAL search_path TO erp, public;

-- ==================================================
-- COMPANIES
-- ==================================================

CREATE TABLE companies (
    company_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    legal_name VARCHAR(200) NOT NULL,
    trade_name VARCHAR(150),
    tax_id VARCHAR(20),
    email VARCHAR(150),
    phone VARCHAR(25),
    address TEXT,
    country_code CHAR(2) NOT NULL DEFAULT 'MX',
    currency_code CHAR(3) NOT NULL DEFAULT 'MXN',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ==================================================
-- BRANCHES
-- ==================================================

CREATE TABLE branches (
    branch_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    company_id BIGINT NOT NULL,
    name VARCHAR(150) NOT NULL,
    address TEXT,
    phone VARCHAR(25),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (company_id, branch_id),
    UNIQUE (company_id, name),

    FOREIGN KEY (company_id)
        REFERENCES companies(company_id)
);

-- ==================================================
-- PRODUCT CATEGORIES
-- ==================================================

CREATE TABLE categories (
    category_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    company_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (company_id, category_id),
    UNIQUE (company_id, name),

    FOREIGN KEY (company_id)
        REFERENCES companies(company_id)
);

-- ==================================================
-- PRODUCTS
-- ==================================================

CREATE TABLE products (
    product_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    company_id BIGINT NOT NULL,
    category_id BIGINT,
    sku VARCHAR(50) NOT NULL,
    barcode VARCHAR(100),
    name VARCHAR(200) NOT NULL,
    description TEXT,
    unit_of_measure VARCHAR(20) NOT NULL DEFAULT 'UNIT',
    purchase_price NUMERIC(14,4) NOT NULL DEFAULT 0,
    sale_price NUMERIC(14,4) NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (company_id, product_id),
    UNIQUE (company_id, sku),

    CHECK (purchase_price >= 0),
    CHECK (sale_price >= 0),

    FOREIGN KEY (company_id)
        REFERENCES companies(company_id),

    FOREIGN KEY (company_id, category_id)
        REFERENCES categories(company_id, category_id)
);

-- ==================================================
-- CUSTOMERS
-- ==================================================

CREATE TABLE customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    company_id BIGINT NOT NULL,
    name VARCHAR(200) NOT NULL,
    tax_id VARCHAR(20),
    email VARCHAR(150),
    phone VARCHAR(25),
    address TEXT,
    credit_limit NUMERIC(14,2) NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (credit_limit >= 0),

    UNIQUE (company_id, customer_id),

    FOREIGN KEY (company_id)
        REFERENCES companies(company_id)
);

-- ==================================================
-- SUPPLIERS
-- ==================================================

CREATE TABLE suppliers (
    supplier_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    company_id BIGINT NOT NULL,
    name VARCHAR(200) NOT NULL,
    tax_id VARCHAR(20),
    contact_name VARCHAR(150),
    email VARCHAR(150),
    phone VARCHAR(25),
    address TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (company_id, supplier_id),

    FOREIGN KEY (company_id)
        REFERENCES companies(company_id)
);

-- ==================================================
-- INVENTORY
-- ==================================================

CREATE TABLE inventory (
    inventory_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    quantity NUMERIC(14,3) NOT NULL DEFAULT 0,
    minimum_stock NUMERIC(14,3) NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (company_id, inventory_id),
    UNIQUE (company_id, branch_id, product_id),

    CHECK (quantity >= 0),
    CHECK (minimum_stock >= 0),

    FOREIGN KEY (company_id, branch_id)
        REFERENCES branches(company_id, branch_id),

    FOREIGN KEY (company_id, product_id)
        REFERENCES products(company_id, product_id)
);

-- ==================================================
-- INVENTORY MOVEMENTS
-- ==================================================

CREATE TABLE inventory_movements (
    movement_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    company_id BIGINT NOT NULL,
    inventory_id BIGINT NOT NULL,
    movement_type VARCHAR(20) NOT NULL,
    quantity NUMERIC(14,3) NOT NULL,
    reference VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (
        movement_type IN (
            'IN',
            'OUT',
            'ADJUSTMENT_IN',
            'ADJUSTMENT_OUT'
        )
    ),

    CHECK (quantity > 0),

    FOREIGN KEY (company_id, inventory_id)
        REFERENCES inventory(company_id, inventory_id)
);

-- ==================================================
-- DATABASE INDEXES
-- ==================================================

CREATE INDEX idx_products_company_category
    ON products(company_id, category_id);

CREATE INDEX idx_products_company_name
    ON products(company_id, name);

CREATE INDEX idx_customers_company_name
    ON customers(company_id, name);

CREATE INDEX idx_suppliers_company_name
    ON suppliers(company_id, name);

CREATE INDEX idx_inventory_company_product
    ON inventory(company_id, product_id);

CREATE INDEX idx_movements_inventory_date
    ON inventory_movements(
        company_id,
        inventory_id,
        created_at
    );

-- ==================================================
-- END OF INITIAL DATABASE SCHEMA
-- ==================================================

COMMIT;
