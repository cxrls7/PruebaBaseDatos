-- =========================================================================
-- EcoMarket Riwi S.A.S. - Business Queries
-- File: 04_queries.sql
-- =========================================================================

USE bd_carlos_molina_puerta_de_oro;

-- -------------------------------------------------------------------------
-- Query 1: Available inventory per product
-- Business need: the supply manager needs to know current stock levels
-- to plan new purchases.
-- -------------------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    dc.center_name,
    i.quantity_available
FROM eco_inventory i
JOIN eco_products p ON p.product_id = i.product_id
JOIN eco_categories c ON c.category_id = p.category_id
JOIN eco_distribution_centers dc ON dc.center_id = i.center_id
ORDER BY i.quantity_available ASC;

-- -------------------------------------------------------------------------
-- Query 2: Order history per city
-- Business need: the commercial director needs to know which cities
-- generate the highest volume of orders.
-- -------------------------------------------------------------------------
SELECT
    ci.city_name,
    COUNT(o.order_id) AS total_orders,
    SUM(od.quantity)  AS total_units_ordered,
    SUM(od.quantity * od.unit_price) AS total_amount
FROM eco_orders o
JOIN eco_clients cl ON cl.client_id = o.client_id
JOIN eco_cities ci ON ci.city_id = cl.city_id
JOIN eco_order_details od ON od.order_id = o.order_id
GROUP BY ci.city_name
ORDER BY total_orders DESC;

-- -------------------------------------------------------------------------
-- Query 3: Total sold per category
-- Business need: the finance manager needs to identify which categories
-- generate the highest revenue.
-- -------------------------------------------------------------------------
SELECT
    cat.category_name,
    SUM(od.quantity)                    AS total_units_sold,
    SUM(od.quantity * od.unit_price)    AS total_revenue
FROM eco_order_details od
JOIN eco_products p ON p.product_id = od.product_id
JOIN eco_categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY total_revenue DESC;

-- -------------------------------------------------------------------------
-- Query 4: Products with lowest inventory
-- Business need: the logistics coordinator needs to know which products
-- are about to run out of stock.
-- -------------------------------------------------------------------------
SELECT
    p.product_name,
    dc.center_name,
    i.quantity_available
FROM eco_inventory i
JOIN eco_products p ON p.product_id = i.product_id
JOIN eco_distribution_centers dc ON dc.center_id = i.center_id
ORDER BY i.quantity_available ASC
LIMIT 5;

-- -------------------------------------------------------------------------
-- Query 5: Clients with the highest number of orders
-- Business need: the commercial director needs to identify the most
-- active clients.
-- -------------------------------------------------------------------------
SELECT
    cl.client_id,
    cl.client_name,
    ci.city_name,
    COUNT(o.order_id) AS total_orders
FROM eco_clients cl
JOIN eco_cities ci ON ci.city_id = cl.city_id
JOIN eco_orders o ON o.client_id = cl.client_id
GROUP BY cl.client_id, cl.client_name, ci.city_name
ORDER BY total_orders DESC;

-- -------------------------------------------------------------------------
-- Query 6: Economic value of the inventory per distribution center
-- Business need: the general manager needs to know the value of the
-- inventory stored in each logistics center. Value is estimated using
-- the most recent unit price recorded for each product.
-- -------------------------------------------------------------------------
SELECT
    dc.center_name,
    SUM(i.quantity_available * latest_price.unit_price) AS inventory_value
FROM eco_inventory i
JOIN eco_distribution_centers dc ON dc.center_id = i.center_id
JOIN (
    SELECT od.product_id, od.unit_price
    FROM eco_order_details od
    JOIN (
        SELECT od2.product_id, MAX(o2.order_date) AS max_date
        FROM eco_order_details od2
        JOIN eco_orders o2 ON o2.order_id = od2.order_id
        GROUP BY od2.product_id
    ) latest ON latest.product_id = od.product_id
    JOIN eco_orders o ON o.order_id = od.order_id AND o.order_date = latest.max_date
) latest_price ON latest_price.product_id = i.product_id
GROUP BY dc.center_name
ORDER BY inventory_value DESC;
