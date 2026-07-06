-- =========================================================================
-- EcoMarket Riwi S.A.S. - Data Loading Script
-- File: 02_data_load.sql
-- Description: Inserts the cleaned and normalized master data into each
-- table, respecting parent-child order to satisfy foreign key constraints.
-- Equivalent CSV files are provided under /data_csv for LOAD DATA / import
-- wizard usage.
-- =========================================================================

USE bd_carlos_molina_puerta_de_oro;

-- eco_cities (9 rows)
INSERT INTO eco_cities (city_id, city_name) VALUES
(1, 'Bogota'),
(2, 'Medellin'),
(3, 'Cali'),
(4, 'Barranquilla'),
(5, 'Cartagena'),
(6, 'Bucaramanga'),
(7, 'Pereira'),
(8, 'Manizales'),
(9, 'Cucuta');

-- eco_categories (6 rows)
INSERT INTO eco_categories (category_id, category_name) VALUES
(1, 'Fruits'),
(2, 'Dairy'),
(3, 'Meat'),
(4, 'Grains'),
(5, 'Oils'),
(6, 'Vegetables');

-- eco_distribution_centers (6 rows)
INSERT INTO eco_distribution_centers (center_id, center_name) VALUES
(1, 'Center North'),
(2, 'Center West'),
(3, 'South Hub'),
(4, 'Coastal DC'),
(5, 'East Hub'),
(6, 'Coffee DC');

-- eco_clients (10 rows)
INSERT INTO eco_clients (client_id, client_name, city_id) VALUES
(1, 'SuperMax', 1),
(2, 'FreshMart', 2),
(3, 'MiniShop', 3),
(4, 'SuperMax', 4),
(5, 'EcoStore', 5),
(6, 'MarketOne', 6),
(7, 'RetailCo', 7),
(8, 'FoodPlus', 8),
(9, 'GreenBuy', 1),
(10, 'QuickFood', 9);

-- eco_products (10 rows)
INSERT INTO eco_products (product_id, product_name, category_id) VALUES
(1, 'Apple Gala', 1),
(2, 'Banana', 1),
(3, 'Whole Milk', 2),
(4, 'Chicken Breast', 3),
(5, 'Rice 1kg', 4),
(6, 'Olive Oil', 5),
(7, 'Eggs x12', 2),
(8, 'Tomato', 6),
(9, 'Lettuce', 6),
(10, 'Pasta', 4);

-- eco_orders (20 rows)
INSERT INTO eco_orders (order_id, client_id, order_date) VALUES
('O1001', 1, '2026-05-01'),
('O1002', 1, '2026-05-02'),
('O1003', 2, '2026-05-02'),
('O1004', 2, '2026-05-03'),
('O1005', 3, '2026-05-04'),
('O1006', 3, '2026-05-05'),
('O1007', 4, '2026-05-06'),
('O1008', 4, '2026-05-07'),
('O1009', 5, '2026-05-08'),
('O1010', 5, '2026-05-09'),
('O1011', 6, '2026-05-10'),
('O1012', 6, '2026-05-11'),
('O1013', 7, '2026-05-12'),
('O1014', 7, '2026-05-13'),
('O1015', 8, '2026-05-14'),
('O1016', 8, '2026-05-15'),
('O1017', 9, '2026-05-16'),
('O1018', 9, '2026-05-17'),
('O1019', 10, '2026-05-18'),
('O1020', 10, '2026-05-19');

-- eco_order_details (20 rows)
INSERT INTO eco_order_details (order_detail_id, order_id, product_id, quantity, unit_price) VALUES
(1, 'O1001', 1, 10, 2.5),
(2, 'O1002', 1, 5, 2.5),
(3, 'O1003', 2, 20, 1.2),
(4, 'O1004', 2, 15, 1.2),
(5, 'O1005', 3, 12, 3.8),
(6, 'O1006', 3, 8, 3.8),
(7, 'O1007', 4, 25, 6.5),
(8, 'O1008', 4, 10, 6.5),
(9, 'O1009', 5, 30, 2.0),
(10, 'O1010', 5, 18, 2.0),
(11, 'O1011', 6, 6, 8.9),
(12, 'O1012', 6, 4, 8.9),
(13, 'O1013', 7, 14, 4.2),
(14, 'O1014', 7, 9, 4.2),
(15, 'O1015', 8, 22, 1.8),
(16, 'O1016', 8, 16, 1.8),
(17, 'O1017', 9, 11, 1.1),
(18, 'O1018', 9, 7, 1.1),
(19, 'O1019', 10, 19, 2.3),
(20, 'O1020', 10, 13, 2.3);

-- eco_inventory (10 rows)
INSERT INTO eco_inventory (inventory_id, product_id, center_id, quantity_available) VALUES
(1, 1, 1, 95),
(2, 2, 2, 165),
(3, 3, 3, 52),
(4, 4, 4, 60),
(5, 5, 4, 182),
(6, 6, 5, 36),
(7, 7, 6, 81),
(8, 8, 6, 104),
(9, 9, 1, 43),
(10, 10, 5, 127);
