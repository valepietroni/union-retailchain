-- RetailChain — UNION y UNION ALL
-- Autor: Valentina Pietroni
-- Fecha: 2026-12-06
-- Motor: SQL Server (SSMS)
-- Requisito: ejecutar primero schema.sql.

USE RetailChain_DB;
GO

-- CONSULTA 1: UNION — Catálogo unificado
-- ¿Qué productos únicos comercializa la empresa?
-- No se incluye stock ni sucursal: describen las existencias locales,
-- no la identidad del producto en este catálogo.
-- Esperado: 11 filas; se eliminan las repeticiones de 103, 104 y 106.
SELECT id_producto, nombre_producto, categoria
FROM dbo.inventario_sucursal_norte
UNION
SELECT id_producto, nombre_producto, categoria
FROM dbo.inventario_sucursal_sur
ORDER BY id_producto;

-- CONSULTA 2: UNION ALL — Auditoría de stock
-- Conserva los 14 registros de stock y señala su sucursal de origen.
-- Cada registro es una existencia por producto y sucursal, no una unidad.
SELECT id_producto, nombre_producto, categoria, stock,
       'Norte' AS sucursal
FROM dbo.inventario_sucursal_norte
UNION ALL
SELECT id_producto, nombre_producto, categoria, stock,
       'Sur' AS sucursal
FROM dbo.inventario_sucursal_sur
ORDER BY id_producto, sucursal;

-- Resumen de la auditoría: 14 registros, 200 unidades físicas.
SELECT COUNT(*) AS registros_de_stock,
       SUM(stock) AS unidades_totales
FROM (
    SELECT stock FROM dbo.inventario_sucursal_norte
    UNION ALL
    SELECT stock FROM dbo.inventario_sucursal_sur
) AS inventario_completo;

-- CONSULTA 3: Comparación de resultados
-- Se comparan exactamente las mismas tres columnas en ambos operadores.
-- UNION elimina filas completas repetidas: esperado 11.
SELECT COUNT(*) AS filas_union
FROM (
    SELECT id_producto, nombre_producto, categoria
    FROM dbo.inventario_sucursal_norte
    UNION
    SELECT id_producto, nombre_producto, categoria
    FROM dbo.inventario_sucursal_sur
) AS resultado_union;

-- UNION ALL conserva todas las filas: esperado 14.
SELECT COUNT(*) AS filas_union_all
FROM (
    SELECT id_producto, nombre_producto, categoria
    FROM dbo.inventario_sucursal_norte
    UNION ALL
    SELECT id_producto, nombre_producto, categoria
    FROM dbo.inventario_sucursal_sur
) AS resultado_union_all;

-- Hallazgos:
-- Hay 11 IDs distintos de productos en 14 registros de inventario.
-- Los IDs 103, 104 y 106 aparecen en ambas sucursales.
-- Las webcams 107 y 111 mantienen filas separadas porque tienen IDs distintos.
-- Norte tiene 100 unidades y Sur tiene 100: total de la cadena, 200.
-- Si se incluye stock, UNION también devuelve 14 filas con estos datos,
-- porque los stocks de los productos compartidos difieren entre sucursales.
