-- =========================================================================
-- EcoMarket Riwi S.A.S. - Extra Credit (+20 pts)
-- File: 05_views_and_procedure.sql
-- Description: Two commercial-analysis SQL views and one stored procedure
-- that queries clients (returns one client if an ID is given, or all
-- clients if NULL is given).
-- =========================================================================

USE bd_carlos_molina_puerta_de_oro;

-- -------------------------------------------------------------------------
-- View 1: Sales summary per category
-- Commercial use: quick dashboard of revenue and volume per category.
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW eco_vw_sales_by_category AS
SELECT
    cat.category_id,
    cat.category_name,
    SUM(od.quantity)                 AS total_units_sold,
    SUM(od.quantity * od.unit_price) AS total_revenue,
    ROUND(AVG(od.unit_price), 2)     AS avg_unit_price
FROM eco_order_details od
JOIN eco_products p   ON p.product_id = od.product_id
JOIN eco_categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_id, cat.category_name;

-- Example usage:
-- SELECT * FROM eco_vw_sales_by_category ORDER BY total_revenue DESC;

-- -------------------------------------------------------------------------
-- View 2: Client activity summary
-- Commercial use: ranks clients by number of orders and total amount
-- purchased, including their city.
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW eco_vw_client_activity AS
SELECT
    cl.client_id,
    cl.client_name,
    ci.city_name,
    COUNT(DISTINCT o.order_id)             AS total_orders,
    SUM(od.quantity)                       AS total_units_purchased,
    SUM(od.quantity * od.unit_price)       AS total_amount_spent
FROM eco_clients cl
JOIN eco_cities ci     ON ci.city_id = cl.city_id
JOIN eco_orders o      ON o.client_id = cl.client_id
JOIN eco_order_details od ON od.order_id = o.order_id
GROUP BY cl.client_id, cl.client_name, ci.city_name;

-- Example usage:
-- SELECT * FROM eco_vw_client_activity ORDER BY total_amount_spent DESC;

-- -------------------------------------------------------------------------
-- Stored Procedure: eco_sp_get_clients
-- If it receives a client_id, it returns that single client.
-- If it receives NULL, it returns all clients.
-- -------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS eco_sp_get_clients;

DELIMITER $$

CREATE PROCEDURE eco_sp_get_clients(IN p_client_id INT)
BEGIN
    IF p_client_id IS NULL THEN
        SELECT
            cl.client_id,
            cl.client_name,
            ci.city_name
        FROM eco_clients cl
        JOIN eco_cities ci ON ci.city_id = cl.city_id
        ORDER BY cl.client_id;
    ELSE
        SELECT
            cl.client_id,
            cl.client_name,
            ci.city_name
        FROM eco_clients cl
        JOIN eco_cities ci ON ci.city_id = cl.city_id
        WHERE cl.client_id = p_client_id;
    END IF;
END$$

DELIMITER ;

-- Example usage:
-- CALL eco_sp_get_clients(NULL);   -- returns all clients
-- CALL eco_sp_get_clients(3);      -- returns only client_id = 3
