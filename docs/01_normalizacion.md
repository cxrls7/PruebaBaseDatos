# Análisis y Normalización — EcoMarket Riwi S.A.S.

## 1. Estado inicial

El archivo `Dataset_EcoMarketRiwi_Jornada_Tarde.xlsx` contiene una única hoja
(`Dataset_EcoMarketFresh`) con 20 registros y 10 columnas, todas mezcladas en una
sola tabla plana:

| Columna | Descripción |
|---|---|
| ClientName | Nombre del cliente (supermercado/tienda) |
| City | Ciudad del cliente |
| Product | Producto pedido |
| Category | Categoría del producto |
| DistributionCenter | Centro logístico desde donde se despacha el producto |
| OrderID | Identificador del pedido |
| OrderDate | Fecha del pedido |
| Quantity | Cantidad pedida |
| UnitPrice | Precio unitario al momento del pedido |
| Stock | Inventario restante del producto después del pedido |

Este formato mezcla en una sola fila información de **cinco entidades de negocio
distintas** (cliente, ciudad, producto, categoría, centro de distribución) más el
detalle transaccional del pedido y el inventario. Es la causa raíz de toda la
redundancia detectada.

## 2. Problemas encontrados

Al analizar el archivo se identificaron los siguientes problemas, visibles al
comparar filas consecutivas que en realidad representan el **mismo hecho de
negocio** escrito de forma distinta:

| Tipo de problema | Ejemplos encontrados |
|---|---|
| Clientes duplicados por variaciones de escritura | `SuperMax` / `super max` / `SuperMax ` (espacio extra); `FreshMart` / `Fresh Mart` |
| Ciudades inconsistentes | `Bogotá` / `Bogota`; `Cali` / `CALI`; `Barranquilla` / `Barranquila`; `Bucaramanga` / `B/manga`; `Pereira` / `Pereria`; `Manizales` / `Manizalez`; `Cúcuta` / `Cucuta` |
| Productos con nombres distintos para el mismo artículo | `Apple Gala` / `Gala Apple`; `Whole Milk` / `Milk 1L`; `Eggs x12` / `Dozen Eggs`; `Tomato` / `Tomatoes`; `Pasta` / `Spaghetti` |
| Categorías duplicadas (singular/plural) | `Fruits` / `Fruit`; `Meat` / `Meats`; `Grains` / `Grain`; `Oils` / `Oil`; `Vegetables` / `Vegetable` |
| Centros de distribución duplicados (orden de palabras invertido) | `Center North` / `North Center`; `Coast DC` / `Coastal DC`; `East Hub` / `Hub East`; `Coffee DC` / `Coffee Center` |
| Redundancia estructural | Categoría y ciudad se repiten en cada fila en la que aparece el mismo producto/cliente, en vez de almacenarse una sola vez |
| Datos transaccionales mezclados con catálogo | Precio, cantidad y stock (que cambian por pedido) están en la misma fila que datos de catálogo (que no cambian) |
| Mismo nombre, entidad distinta | `SuperMax` aparece en Bogotá y en Barranquilla: por no existir un identificador único de cliente (NIT), se interpretan como dos clientes distintos (dos sucursales/registros), decisión que se documenta y justifica en la sección 4 |

Un hallazgo clave del análisis es que, al agrupar registros por producto, dos
centros de distribución distintos (`Coast/Coastal DC` y `Coffee DC/Coffee
Center`) atienden **más de un producto**, y una misma ciudad (`Bogotá`) tiene
**más de un cliente**. Esto confirma que centros, ciudades, categorías y
productos son entidades independientes que deben vivir en tablas propias,
relacionadas por clave foránea, y no repetirse como texto en cada fila.

## 3. Transformaciones realizadas

### 3.1 Primera Forma Normal (1FN)

- Se garantiza que cada celda contenga un valor atómico (no hay celdas con
  múltiples valores separados por comas, por ejemplo un pedido con varios
  productos en una sola celda).
- Se eliminan espacios en blanco sobrantes (`"SuperMax "`, `"Cartagena "`).
- Se estandariza la escritura de texto (tildes, mayúsculas/minúsculas) a un
  único valor canónico por entidad, por ejemplo `Bogotá`/`Bogota` → `Bogota`,
  `CALI` → `Cali`.
- Se separan las columnas que en realidad representan distintas entidades del
  negocio (cliente, ciudad, producto, categoría, centro, pedido) en lugar de
  mantenerlas concatenadas en una tabla plana.

### 3.2 Segunda Forma Normal (2FN)

- Se identifican las dependencias funcionales de cada atributo respecto a la
  clave de su entidad:
  - `city_name` depende únicamente de `city_id`.
  - `category_name` depende únicamente de `category_id`.
  - `center_name` depende únicamente de `center_id`.
  - `product_name` y `category_id` dependen únicamente de `product_id`.
  - `client_name` y `city_id` dependen únicamente de `client_id`.
- Se separa el detalle de pedido (`eco_order_details`) del encabezado de
  pedido (`eco_orders`): `quantity` y `unit_price` dependen de la combinación
  (pedido, producto), no solo del pedido ni solo del producto, por lo que se
  modelan con una clave propia (`order_detail_id`) y no se dejan mezcladas con
  atributos que dependen solo de `order_id`.
- Se elimina cualquier dependencia parcial: ningún atributo no clave depende
  de solo una parte de una clave compuesta.

### 3.3 Tercera Forma Normal (3FN)

- Se eliminan las dependencias transitivas presentes en el archivo original,
  donde, por ejemplo, `Category` dependía de `Product`, y `Product` dependía
  de `OrderID` (Category → Product → OrderID). Ahora `category_id` es un
  atributo directo de `eco_products`, no de `eco_order_details` ni de
  `eco_orders`.
- De la misma forma, `City` dependía transitivamente de `ClientName`, que a su
  vez dependía de `OrderID`. Ahora `city_id` es un atributo directo de
  `eco_clients`.
- El precio unitario (`unit_price`) se conserva en `eco_order_details` (no en
  `eco_products`) porque representa el precio **histórico** al momento de la
  transacción, evitando así una dependencia transitiva a través del producto y
  permitiendo que el precio cambie en el futuro sin alterar pedidos pasados.
- El inventario (`quantity_available`) se modela en una tabla independiente
  `eco_inventory`, ligada a producto y centro de distribución, en lugar de
  quedar como un atributo repetido en cada pedido.

## 4. Decisiones de diseño justificadas

- **Identidad de cliente = nombre + ciudad.** Como el archivo no incluye un
  identificador único de cliente (NIT/RUT), se asume que dos registros con el
  mismo nombre pero distinta ciudad corresponden a sucursales o cuentas
  distintas de un mismo grupo comercial (ej. `SuperMax` en Bogotá y `SuperMax`
  en Barranquilla). Esta es la interpretación más conservadora y evita fusionar
  clientes que en la práctica podrían facturar y pedir de forma independiente.
- **Relación producto–centro flexible (muchos a muchos vía inventario).** El
  archivo mostraba que un mismo centro de distribución (por ejemplo `Coastal
  DC`) despacha más de un producto, y que un producto siempre proviene de un
  único centro *en este conjunto de datos*, pero el modelo no impone esa
  restricción de forma rígida: `eco_inventory` permite, en el futuro, que un
  producto se almacene en varios centros.
- **Precio en el detalle de pedido, no en el producto.** El precio de un
  producto puede cambiar con el tiempo. Guardarlo únicamente en
  `eco_order_details` preserva el valor histórico exacto de cada venta.
- **Inventario como snapshot más reciente.** La columna `Stock` del archivo
  original disminuye pedido a pedido para un mismo producto (por ejemplo, 100 →
  95 unidades de `Apple Gala`). Se interpretó como el inventario restante
  después de cada pedido, por lo que el valor cargado en `eco_inventory` es el
  del **pedido más reciente** de cada producto, es decir, el inventario actual.

## 5. Modelo normalizado final (3FN)

| Tabla | Clave primaria | Claves foráneas |
|---|---|---|
| `eco_cities` | `city_id` | — |
| `eco_categories` | `category_id` | — |
| `eco_distribution_centers` | `center_id` | — |
| `eco_clients` | `client_id` | `city_id` → `eco_cities` |
| `eco_products` | `product_id` | `category_id` → `eco_categories` |
| `eco_orders` | `order_id` | `client_id` → `eco_clients` |
| `eco_order_details` | `order_detail_id` | `order_id` → `eco_orders`, `product_id` → `eco_products` |
| `eco_inventory` | `inventory_id` | `product_id` → `eco_products`, `center_id` → `eco_distribution_centers` |

Con este modelo:

- No existen grupos repetitivos ni valores no atómicos (1FN).
- Todo atributo no clave depende completamente de la clave primaria de su
  tabla (2FN).
- No existen dependencias transitivas entre atributos no clave (3FN).
- Las 20 filas originales, con múltiples inconsistencias, se transforman en 8
  tablas relacionadas con datos únicos y consistentes: 9 ciudades, 6
  categorías, 6 centros de distribución, 10 clientes, 10 productos, 20
  pedidos, 20 líneas de detalle y 10 registros de inventario.
