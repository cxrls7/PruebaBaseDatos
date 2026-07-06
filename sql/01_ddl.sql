-- =========================================================================
-- EcoMarket Riwi S.A.S. - Relational Database
-- Engine: MySQL 8.x
-- Author: Carlos Molina - Clan Puerta de Oro
-- File: 01_ddl.sql
-- Description: DDL script that creates the database and all tables in
-- Third Normal Form (3NF), including primary keys, foreign keys,
-- UNIQUE and NOT NULL constraints.
-- =========================================================================

DROP DATABASE IF EXISTS bd_carlos_molina_puerta_de_oro;
CREATE DATABASE bd_carlos_molina_puerta_de_oro
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE bd_carlos_molina_puerta_de_oro;

-- -------------------------------------------------------------------------
-- 1. eco_cities
-- Independent entity: normalized list of cities (removes spelling
-- inconsistencies such as "Bogota" / "Bogotá" / "BOGOTA").
-- -------------------------------------------------------------------------
CREATE TABLE eco_cities (
    city_id     INT AUTO_INCREMENT PRIMARY KEY,
    city_name   VARCHAR(100) NOT NULL,
    CONSTRAINT uq_eco_cities_name UNIQUE (city_name)
);

-- -------------------------------------------------------------------------
-- 2. eco_categories
-- Independent entity: normalized list of product categories (removes
-- duplicates such as "Fruit" / "Fruits").
-- -------------------------------------------------------------------------
CREATE TABLE eco_categories (
    category_id     INT AUTO_INCREMENT PRIMARY KEY,
    category_name   VARCHAR(100) NOT NULL,
    CONSTRAINT uq_eco_categories_name UNIQUE (category_name)
);

-- -------------------------------------------------------------------------
-- 3. eco_distribution_centers
-- Independent entity: normalized list of distribution/logistics centers
-- (removes duplicates such as "Coast DC" / "Coastal DC").
-- -------------------------------------------------------------------------
CREATE TABLE eco_distribution_centers (
    center_id       INT AUTO_INCREMENT PRIMARY KEY,
    center_name     VARCHAR(100) NOT NULL,
    CONSTRAINT uq_eco_dc_name UNIQUE (center_name)
);

-- -------------------------------------------------------------------------
-- 4. eco_clients
-- Depends on eco_cities. A client is uniquely identified by its name AND
-- its home city, since two branches of the same commercial chain
-- (e.g. "SuperMax" in Bogota and "SuperMax" in Barranquilla) are treated
-- as two different customer accounts.
-- -------------------------------------------------------------------------
CREATE TABLE eco_clients (
    client_id       INT AUTO_INCREMENT PRIMARY KEY,
    client_name     VARCHAR(150) NOT NULL,
    city_id         INT NOT NULL,
    CONSTRAINT fk_eco_clients_city
        FOREIGN KEY (city_id) REFERENCES eco_cities (city_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_eco_clients_name_city UNIQUE (client_name, city_id)
);

-- -------------------------------------------------------------------------
-- 5. eco_products
-- Depends on eco_categories. Each product name is standardized to a
-- single canonical value (e.g. "Gala Apple" -> "Apple Gala").
-- -------------------------------------------------------------------------
CREATE TABLE eco_products (
    product_id      INT AUTO_INCREMENT PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category_id     INT NOT NULL,
    CONSTRAINT fk_eco_products_category
        FOREIGN KEY (category_id) REFERENCES eco_categories (category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_eco_products_name UNIQUE (product_name)
);

-- -------------------------------------------------------------------------
-- 6. eco_orders
-- Order header. Depends on eco_clients. order_id keeps the original
-- business code (e.g. O1001) as the natural primary key.
-- -------------------------------------------------------------------------
CREATE TABLE eco_orders (
    order_id        VARCHAR(10) PRIMARY KEY,
    client_id       INT NOT NULL,
    order_date      DATE NOT NULL,
    CONSTRAINT fk_eco_orders_client
        FOREIGN KEY (client_id) REFERENCES eco_clients (client_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- -------------------------------------------------------------------------
-- 7. eco_order_details
-- Order line. Depends on eco_orders and eco_products. Stores quantity and
-- the unit price AT THE TIME OF THE ORDER (historical price), which is
-- what removes the transitive dependency that would exist if price were
-- stored only in eco_products.
-- -------------------------------------------------------------------------
CREATE TABLE eco_order_details (
    order_detail_id     INT AUTO_INCREMENT PRIMARY KEY,
    order_id            VARCHAR(10) NOT NULL,
    product_id          INT NOT NULL,
    quantity            INT NOT NULL,
    unit_price          DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_eco_details_order
        FOREIGN KEY (order_id) REFERENCES eco_orders (order_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_eco_details_product
        FOREIGN KEY (product_id) REFERENCES eco_products (product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_eco_details_order_product UNIQUE (order_id, product_id),
    CONSTRAINT chk_eco_details_qty CHECK (quantity > 0),
    CONSTRAINT chk_eco_details_price CHECK (unit_price >= 0)
);

-- -------------------------------------------------------------------------
-- 8. eco_inventory
-- Current stock of a product at a distribution center. Depends on
-- eco_products and eco_distribution_centers. A (product, center) pair is
-- unique: the same product can theoretically be stocked in more than one
-- center, but never twice in the same one.
-- -------------------------------------------------------------------------
CREATE TABLE eco_inventory (
    inventory_id        INT AUTO_INCREMENT PRIMARY KEY,
    product_id           INT NOT NULL,
    center_id             INT NOT NULL,
    quantity_available    INT NOT NULL,
    CONSTRAINT fk_eco_inventory_product
        FOREIGN KEY (product_id) REFERENCES eco_products (product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_eco_inventory_center
        FOREIGN KEY (center_id) REFERENCES eco_distribution_centers (center_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_eco_inventory_product_center UNIQUE (product_id, center_id),
    CONSTRAINT chk_eco_inventory_qty CHECK (quantity_available >= 0)
);
