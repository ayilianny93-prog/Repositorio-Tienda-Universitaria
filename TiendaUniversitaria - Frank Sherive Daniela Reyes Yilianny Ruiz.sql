-- =====================================================================
--  TRABAJO FINAL - BASE DE DATOS II
--  Caso: Tienda Universitaria
--  Herramienta: PostgreSQL + pgAdmin
--
--  Integrantes:
--    Frank Alberto Sherivé ............ LR-2025-03023
--    Daniela Reyes Heredia ............ LR-2025-02723
--    Yilianny Marielly Ruiz Andujar ... LR-2025-02837
--
--  Universidad Federico Henríquez y Carvajal (UFHEC) - La Romana
-- =====================================================================
--  CÓMO EJECUTARLO EN pgADMIN
--  1) Abrir el Query Tool sobre la base "postgres" y ejecutar SOLO la
--     PARTE 0 (CREATE DATABASE).
--  2) Refrescar "Databases", seleccionar "tienda_universitaria",
--     abrir un Query Tool NUEVO sobre ella y ejecutar desde la PARTE 1.
--  3) Las transacciones (PARTE 3) conviene ejecutarlas bloque por
--     bloque (seleccionar el bloque y F5) para tomar las capturas.
-- =====================================================================


-- =====================================================================
--  PARTE 0. CREACIÓN DE LA BASE DE DATOS
-- =====================================================================
-- (Ejecutar conectado a la base "postgres")
DROP DATABASE IF EXISTS tienda_universitaria;
CREATE DATABASE tienda_universitaria
    WITH ENCODING = 'UTF8';

-- En psql:  \c tienda_universitaria
-- En pgAdmin: abrir un Query Tool sobre "tienda_universitaria".


-- =====================================================================
--  PARTE 1. CREACIÓN DE LAS TABLAS
-- =====================================================================
DROP TABLE IF EXISTS ventas;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS productos;

-- Tabla: productos
CREATE TABLE productos (
    id_producto   SERIAL        PRIMARY KEY,
    nombre        VARCHAR(100)  NOT NULL,
    categoria     VARCHAR(50)   NOT NULL,
    precio        NUMERIC(10,2) NOT NULL CHECK (precio > 0),
    existencia    INTEGER       NOT NULL DEFAULT 0 CHECK (existencia >= 0)
);

-- Tabla: clientes
CREATE TABLE clientes (
    id_cliente    SERIAL        PRIMARY KEY,
    nombre        VARCHAR(60)   NOT NULL,
    apellido      VARCHAR(60)   NOT NULL,
    matricula     VARCHAR(20)   NOT NULL UNIQUE,
    carrera       VARCHAR(80),
    correo        VARCHAR(100)  UNIQUE,
    telefono      VARCHAR(20)
);

-- Tabla: ventas
CREATE TABLE ventas (
    id_venta        SERIAL        PRIMARY KEY,
    id_cliente      INTEGER       NOT NULL,
    id_producto     INTEGER       NOT NULL,
    cantidad        INTEGER       NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10,2) NOT NULL CHECK (precio_unitario > 0),
    total           NUMERIC(10,2) NOT NULL,
    fecha_venta     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- =====================================================================
--  PARTE 2. RELACIONES (CLAVES FORÁNEAS)
-- =====================================================================
-- Una venta pertenece a UN cliente (clientes 1 ---- N ventas)
ALTER TABLE ventas
    ADD CONSTRAINT fk_ventas_clientes
    FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
    ON UPDATE CASCADE ON DELETE RESTRICT;

-- Una venta registra UN producto (productos 1 ---- N ventas)
ALTER TABLE ventas
    ADD CONSTRAINT fk_ventas_productos
    FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
    ON UPDATE CASCADE ON DELETE RESTRICT;


-- =====================================================================
--  PARTE 2.1  INSERCIÓN DE REGISTROS
-- =====================================================================

-- 10 productos
INSERT INTO productos (nombre, categoria, precio, existencia) VALUES
('Cuaderno universitario 200 hojas', 'Papelería',     175.00, 120),
('Bolígrafo azul',                   'Papelería',      25.00, 300),
('Calculadora científica',           'Tecnología',   1450.00,  25),
('Memoria USB 64 GB',                'Tecnología',    650.00,  40),
('Mochila UFHEC',                    'Accesorios',   1800.00,  30),
('Camiseta UFHEC',                   'Ropa',          750.00,  60),
('Libro Base de Datos II',           'Libros',       1950.00,  15),
('Resaltador amarillo',              'Papelería',      45.00, 200),
('Termo de acero 750 ml',            'Accesorios',    900.00,  35),
('Audífonos con micrófono',          'Tecnología',    850.00,  20);

-- 10 clientes
INSERT INTO clientes (nombre, apellido, matricula, carrera, correo, telefono) VALUES
('María',     'Gómez Santana',   'LR-2024-01012', 'Ingeniería en Software',    'maria.gomez@ufhec.edu.do',     '809-555-0101'),
('José',      'Martínez Peña',   'LR-2023-00877', 'Administración de Empresas','jose.martinez@ufhec.edu.do',   '829-555-0102'),
('Ana',       'Castillo Reyes',  'LR-2025-02110', 'Contabilidad',              'ana.castillo@ufhec.edu.do',    '849-555-0103'),
('Luis',      'Rodríguez Díaz',  'LR-2024-01455', 'Derecho',                   'luis.rodriguez@ufhec.edu.do',  '809-555-0104'),
('Carla',     'Pérez Mota',      'LR-2025-02301', 'Psicología',                'carla.perez@ufhec.edu.do',     '829-555-0105'),
('Pedro',     'Santos Valdez',   'LR-2023-00912', 'Ingeniería Industrial',     'pedro.santos@ufhec.edu.do',    '809-555-0106'),
('Laura',     'Jiménez Cruz',    'LR-2024-01678', 'Educación',                 'laura.jimenez@ufhec.edu.do',   '849-555-0107'),
('Miguel',    'Herrera Batista', 'LR-2025-02455', 'Ingeniería en Software',    'miguel.herrera@ufhec.edu.do',  '829-555-0108'),
('Sofía',     'Ramírez Ureña',   'LR-2024-01790', 'Mercadeo',                  'sofia.ramirez@ufhec.edu.do',   '809-555-0109'),
('Daniel',    'Féliz Medina',    'LR-2023-01003', 'Enfermería',                'daniel.feliz@ufhec.edu.do',    '849-555-0110');

-- 10 ventas (total = cantidad * precio_unitario)
INSERT INTO ventas (id_cliente, id_producto, cantidad, precio_unitario, total, fecha_venta) VALUES
( 1,  1, 3,  175.00,  525.00, '2026-11-02 09:15:00'),
( 2,  3, 1, 1450.00, 1450.00, '2026-11-03 10:40:00'),
( 3,  2, 5,   25.00,  125.00, '2026-11-04 11:05:00'),
( 4,  5, 1, 1800.00, 1800.00, '2026-11-05 14:20:00'),
( 5,  6, 2,  750.00, 1500.00, '2026-11-06 08:50:00'),
( 6,  4, 1,  650.00,  650.00, '2026-11-07 16:10:00'),
( 7,  7, 1, 1950.00, 1950.00, '2026-11-10 13:30:00'),
( 8,  3, 1, 1450.00, 1450.00, '2026-11-12 15:45:00'),
( 1,  8, 4,   45.00,  180.00, '2026-11-14 09:05:00'),
( 9, 10, 1,  850.00,  850.00, '2026-11-18 17:25:00');

-- Verificación de los registros
SELECT * FROM productos ORDER BY id_producto;
SELECT * FROM clientes  ORDER BY id_cliente;
SELECT * FROM ventas    ORDER BY id_venta;


-- =====================================================================
--  PARTE 3. TRANSACCIONES
-- =====================================================================

-- ---------------------------------------------------------------
-- 3.1  Venta confirmada con COMMIT
--      La clienta 10 (Daniel Féliz) compra 2 calculadoras (id 3).
-- ---------------------------------------------------------------
-- Existencia ANTES de la venta:
SELECT id_producto, nombre, existencia FROM productos WHERE id_producto = 3;

BEGIN;

    -- a) Descontar 2 unidades de la existencia
    UPDATE productos
       SET existencia = existencia - 2
     WHERE id_producto = 3;

    -- b) Registrar la venta
    INSERT INTO ventas (id_cliente, id_producto, cantidad, precio_unitario, total)
    VALUES (10, 3, 2, 1450.00, 2 * 1450.00);

COMMIT;

-- Existencia DESPUÉS del COMMIT (25 -> 23) y venta guardada:
SELECT id_producto, nombre, existencia FROM productos WHERE id_producto = 3;
SELECT * FROM ventas ORDER BY id_venta DESC LIMIT 1;


-- ---------------------------------------------------------------
-- 3.2  Modificación cancelada con ROLLBACK
--      Se intenta descontar 2 Mochilas (id 5), pero se cancela.
-- ---------------------------------------------------------------
-- Existencia ANTES:
SELECT id_producto, nombre, existencia FROM productos WHERE id_producto = 5;

BEGIN;

    UPDATE productos
       SET existencia = existencia - 2
     WHERE id_producto = 5;

    -- Dentro de la transacción el cambio se ve (30 -> 28)...
    SELECT id_producto, nombre, existencia FROM productos WHERE id_producto = 5;

ROLLBACK;

-- ...pero después del ROLLBACK la existencia vuelve a 30:
SELECT id_producto, nombre, existencia FROM productos WHERE id_producto = 5;


-- =====================================================================
--  PARTE 4. ÍNDICES Y OPTIMIZACIÓN
-- =====================================================================

-- 4.1 Plan de ejecución SIN índice (búsqueda por nombre)
EXPLAIN ANALYZE
SELECT * FROM productos WHERE nombre = 'Calculadora científica';

-- 4.2 Crear el índice sobre el campo nombre
CREATE INDEX idx_productos_nombre ON productos (nombre);

-- Actualizar estadísticas para el planificador
ANALYZE productos;

-- 4.3 Consulta para buscar un producto
SELECT id_producto, nombre, categoria, precio, existencia
  FROM productos
 WHERE nombre = 'Calculadora científica';

-- 4.4 Plan de ejecución CON índice
--   Con solo 10 filas PostgreSQL suele preferir "Seq Scan" porque leer
--   una página completa es más barato que usar el índice. Para observar
--   el uso del índice se desactiva temporalmente el Seq Scan (solo en
--   esta sesión, con fines de demostración):
SET enable_seqscan = off;

EXPLAIN ANALYZE
SELECT * FROM productos WHERE nombre = 'Calculadora científica';

RESET enable_seqscan;

-- Ver los índices de la tabla
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'productos';


-- =====================================================================
--  PARTE 5. CONSULTAS SQL (asociación de datos)
-- =====================================================================

-- Consulta 1: Detalle de ventas con cliente y producto (JOIN de 3 tablas)
SELECT v.id_venta,
       c.nombre || ' ' || c.apellido AS cliente,
       p.nombre                      AS producto,
       v.cantidad,
       v.total,
       v.fecha_venta::date           AS fecha
  FROM ventas v
  JOIN clientes  c ON c.id_cliente  = v.id_cliente
  JOIN productos p ON p.id_producto = v.id_producto
 ORDER BY v.id_venta;

-- Consulta 2: Unidades vendidas e ingresos por producto
SELECT p.nombre,
       SUM(v.cantidad) AS unidades_vendidas,
       SUM(v.total)    AS ingresos
  FROM ventas v
  JOIN productos p ON p.id_producto = v.id_producto
 GROUP BY p.nombre
 ORDER BY ingresos DESC;

-- Consulta 3: Los 3 clientes que más han gastado
SELECT c.nombre || ' ' || c.apellido AS cliente,
       COUNT(v.id_venta) AS compras,
       SUM(v.total)      AS total_gastado
  FROM clientes c
  JOIN ventas v ON v.id_cliente = c.id_cliente
 GROUP BY c.id_cliente, c.nombre, c.apellido
 ORDER BY total_gastado DESC
 LIMIT 3;

-- Consulta 4: Ventas por categoría
SELECT p.categoria,
       COUNT(v.id_venta) AS cantidad_ventas,
       SUM(v.total)      AS total_categoria
  FROM productos p
  JOIN ventas v ON v.id_producto = p.id_producto
 GROUP BY p.categoria
 ORDER BY total_categoria DESC;

-- Consulta 5: Productos que todavía no se han vendido (LEFT JOIN)
SELECT p.id_producto, p.nombre, p.existencia
  FROM productos p
  LEFT JOIN ventas v ON v.id_producto = p.id_producto
 WHERE v.id_venta IS NULL
 ORDER BY p.nombre;

-- ---------------------------------------------------------------
-- PARTE 6. PRUEBA ADICIONAL: venta sin existencia suficiente
--      (EJECUTAR ESTE BLOQUE POR SEPARADO: genera un ERROR a propósito)
--      Se intenta vender 50 audífonos (id 10) y solo hay 20.
--      El CHECK (existencia >= 0) produce un error, la transacción
--      queda abortada y se cancela con ROLLBACK. Nada se guarda.
-- ---------------------------------------------------------------
BEGIN;

    INSERT INTO ventas (id_cliente, id_producto, cantidad, precio_unitario, total)
    VALUES (3, 10, 50, 850.00, 50 * 850.00);

    UPDATE productos
       SET existencia = existencia - 50
     WHERE id_producto = 10;      -- ERROR: viola el CHECK existencia >= 0

ROLLBACK;

-- Comprobación: la existencia sigue en 20 y la venta NO se registró
SELECT id_producto, nombre, existencia FROM productos WHERE id_producto = 10;
SELECT COUNT(*) AS total_ventas FROM ventas;


-- =====================================================================
--  FIN DEL SCRIPT
-- =====================================================================
