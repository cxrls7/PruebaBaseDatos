# EcoMarket Riwi S.A.S. — Relational Database Project

## Project description

EcoMarket Riwi S.A.S. is a company that distributes fresh food to
supermarkets, restaurants and specialized stores across several cities. Its
operation used to be tracked in a single Excel file, which caused duplicated
clients, inconsistent product names, duplicated categories and distribution
centers, and inconsistent city names.

This project analyzes that Excel file, normalizes the data up to Third Normal
Form (3NF), designs an Entity-Relationship Model, and implements a relational
database in MySQL, including data loading, DML operations and business
queries.

## Technologies

- **Database engine:** MySQL 8.x
- **Modeling tool:** Graphviz (Entity-Relationship diagram)
- **Data source:** Microsoft Excel (`.xlsx`)
- **Scripting:** Python 3 (data cleaning / CSV generation)
- **Version control:** Git / GitHub

## Database engine

MySQL was selected as the target engine. The database is created with the
name `bd_carlos_molina_puerta_de_oro`, following the naming convention
`bd_name_lastname_clan`. All table and column names are written in English
and use the `eco_` prefix, as required.

## Normalization process

A full write-up of the normalization process (initial state, problems found,
transformations applied, and justified design decisions) is available in
[`docs/01_normalizacion.md`](docs/01_normalizacion.md). In summary:

1. **1NF** — atomic values, removal of extra whitespace and spelling
   inconsistencies (accents, casing), and separation of the flat file into
   independent business entities.
2. **2NF** — removal of partial dependencies; order quantity and unit price
   are modeled as a detail table dependent on the (order, product) pair.
3. **3NF** — removal of transitive dependencies; category depends directly on
   product (not on order), city depends directly on client (not on order),
   and unit price is stored per order line (historical price) rather than on
   the product record.

## Database schema

| Table | Primary key | Foreign keys |
|---|---|---|
| `eco_cities` | `city_id` | — |
| `eco_categories` | `category_id` | — |
| `eco_distribution_centers` | `center_id` | — |
| `eco_clients` | `client_id` | `city_id` → `eco_cities` |
| `eco_products` | `product_id` | `category_id` → `eco_categories` |
| `eco_orders` | `order_id` | `client_id` → `eco_clients` |
| `eco_order_details` | `order_detail_id` | `order_id` → `eco_orders`, `product_id` → `eco_products` |
| `eco_inventory` | `inventory_id` | `product_id` → `eco_products`, `center_id` → `eco_distribution_centers` |

The full DDL, including `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE` and `NOT NULL`
constraints, is in [`sql/01_ddl.sql`](sql/01_ddl.sql).

## Entity Relationship Diagram

See [`diagram/mer.png`](diagram/mer.png) (or the vector version
[`diagram/mer.pdf`](diagram/mer.pdf)). It shows all entities, attributes,
primary/foreign keys and cardinalities (1 to N in every relationship).

## Database creation instructions

1. Open a MySQL client (MySQL Workbench, `mysql` CLI, DBeaver, etc.) with a
   user that has `CREATE DATABASE` privileges.
2. Run the DDL script:
   ```bash
   mysql -u <user> -p < sql/01_ddl.sql
   ```
   This creates the database `bd_carlos_molina_puerta_de_oro` and all 8
   tables with their constraints.

## Data loading instructions

Clean, deduplicated master data is provided in two equivalent forms:

- **CSV files** under [`data_csv/`](data_csv/), one per table, ready to be
  imported with `LOAD DATA INFILE`, the MySQL Workbench Import Wizard, or any
  other CSV-based tool.
- **A ready-to-run SQL script** [`sql/02_data_load.sql`](sql/02_data_load.sql)
  with equivalent `INSERT` statements, chosen as the primary loading method
  for this delivery because it is engine-agnostic, requires no file-path
  configuration (`secure_file_priv`), and can be executed with a single
  command:
  ```bash
  mysql -u <user> -p bd_carlos_molina_puerta_de_oro < sql/02_data_load.sql
  ```

Loading order respects parent-child dependencies: cities, categories and
distribution centers first; then clients and products; then orders, order
details and inventory.

## SQL query explanation

All required business queries are in
[`sql/04_queries.sql`](sql/04_queries.sql):

| # | Query | Business need |
|---|---|---|
| 1 | Available inventory per product | Supply manager needs current stock to plan purchases |
| 2 | Order history per city | Commercial director needs to know which cities order the most |
| 3 | Total sold per category | Finance manager needs to know which categories generate the most revenue |
| 4 | Products with lowest inventory | Logistics coordinator needs to know which products are about to run out |
| 5 | Clients with the highest number of orders | Commercial director needs to identify the most active clients |
| 6 | Economic value of inventory per distribution center | General manager needs to know the value stored at each logistics center |

DML operations (insertion, update, deletion) with integrity-constraint
verification are in [`sql/03_dml.sql`](sql/03_dml.sql).

Extra-credit views and stored procedure are in
[`sql/05_views_and_procedure.sql`](sql/05_views_and_procedure.sql):

- `eco_vw_sales_by_category` — revenue and volume summary per category.
- `eco_vw_client_activity` — order count and amount spent per client.
- `eco_sp_get_clients(p_client_id)` — returns one client if an ID is given,
  or all clients if `NULL` is given.

## Project structure

```
.
├── README.md
├── Dataset_EcoMarketRiwi_Jornada_Tarde.xlsx   (original source file)
├── docs/
│   └── 01_normalizacion.md                    (normalization analysis)
├── diagram/
│   ├── mer.dot
│   ├── mer.png
│   └── mer.pdf
├── data_csv/
│   ├── eco_cities.csv
│   ├── eco_categories.csv
│   ├── eco_distribution_centers.csv
│   ├── eco_clients.csv
│   ├── eco_products.csv
│   ├── eco_orders.csv
│   ├── eco_order_details.csv
│   └── eco_inventory.csv
└── sql/
    ├── 01_ddl.sql
    ├── 02_data_load.sql
    ├── 03_dml.sql
    ├── 04_queries.sql
    └── 05_views_and_procedure.sql
```

## Developer information

- **Developer:** Carlos Molina
- **Clan:** Puerta de Oro
- **Program:** Riwi — Módulo 4, Bases de Datos Relacionales
- **Database name:** `bd_carlos_molina_puerta_de_oro`
