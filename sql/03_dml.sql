-- =========================================================================
-- EcoMarket Riwi S.A.S. - DML Scripts
-- File: 03_dml.sql
-- Description: Insertion, update and deletion operations required by the
-- test, demonstrating that referential integrity constraints prevent
-- invalid operations.
-- =========================================================================

USE bd_carlos_molina_puerta_de_oro;

-- -------------------------------------------------------------------------
-- 1) INSERTION
-- Register a new client together with an associated order.
-- -------------------------------------------------------------------------

-- 1.a Make sure the city exists (insert only if it is new)
INSERT INTO eco_cities (city_name)
SELECT 'Armenia'
WHERE NOT EXISTS (SELECT 1 FROM eco_cities WHERE city_name = 'Armenia');

-- 1.b New client
INSERT INTO eco_clients (client_name, city_id)
VALUES ('Tierra Verde', (SELECT city_id FROM eco_cities WHERE city_name = 'Armenia'));

-- 1.c New order for that client
INSERT INTO eco_orders (order_id, client_id, order_date)
VALUES (
    'O1021',
    (SELECT client_id FROM eco_clients WHERE client_name = 'Tierra Verde'),
    CURDATE()
);

-- 1.d Order detail line for the new order (references an existing product)
INSERT INTO eco_order_details (order_id, product_id, quantity, unit_price)
VALUES (
    'O1021',
    (SELECT product_id FROM eco_products WHERE product_name = 'Apple Gala'),
    12,
    2.50
);

-- Integrity check (should fail): an order cannot reference a client that
-- does not exist.
-- INSERT INTO eco_orders (order_id, client_id, order_date)
-- VALUES ('O9999', 9999, CURDATE());
-- -> ERROR 1452: Cannot add or update a child row (fk_eco_orders_client)

-- -------------------------------------------------------------------------
-- 2) UPDATE
-- Modify the information of a distribution center.
-- -------------------------------------------------------------------------
UPDATE eco_distribution_centers
SET center_name = 'Coastal Distribution Center'
WHERE center_name = 'Coastal DC';

-- Integrity check (should fail): center_name is UNIQUE, so renaming a
-- center to a name that already exists is rejected.
-- UPDATE eco_distribution_centers SET center_name = 'East Hub' WHERE center_id = 1;
-- -> ERROR 1062: Duplicate entry 'East Hub' for key 'uq_eco_dc_name'

-- -------------------------------------------------------------------------
-- 3) DELETE
-- Delete a product that has no orders associated with it.
-- -------------------------------------------------------------------------

-- 3.a Insert a demo product with no orders, so the delete has something
-- safe to remove.
INSERT INTO eco_products (product_name, category_id)
VALUES ('Herbal Tea', (SELECT category_id FROM eco_categories WHERE category_name = 'Grains'));

-- 3.b Resolve its ID into a session variable first. MySQL does not allow
-- a table to be referenced in a subquery of a DELETE statement that
-- targets that same table (error 1093), so we avoid selecting from
-- eco_products again inside the DELETE below.
SET @product_to_delete = (SELECT product_id FROM eco_products WHERE product_name = 'Herbal Tea');

-- 3.c Its inventory row (if any) must be removed first, since inventory
-- also references the product.
DELETE FROM eco_inventory
WHERE product_id = @product_to_delete;

-- 3.d Safe delete: this product has zero rows in eco_order_details.
DELETE FROM eco_products
WHERE product_id = @product_to_delete
  AND NOT EXISTS (
        SELECT 1 FROM eco_order_details od
        WHERE od.product_id = @product_to_delete
  );

-- Integrity check (should fail): a product that DOES have order details
-- cannot be deleted because of ON DELETE RESTRICT on
-- fk_eco_details_product.
-- DELETE FROM eco_products WHERE product_name = 'Apple Gala';
-- -> ERROR 1451: Cannot delete or update a parent row (fk_eco_details_product)
