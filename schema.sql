-- RetailChain — Inventario por Sucursal
-- Autor: Valentina Pietroni
-- Motor: SQL Server (SSMS)
-- Fecha: 2026-12-06
-- Ejecutar antes de soluciones.sql.
-- Al repetirlo, reemplaza SOLO las dos tablas de esta práctica
-- dentro de RetailChain_DB y vuelve a cargar los datos de ejemplo.

USE master;
GO
IF DB_ID(N'RetailChain_DB') IS NULL
    EXEC(N'CREATE DATABASE RetailChain_DB');
GO
USE RetailChain_DB;
GO

DROP TABLE IF EXISTS dbo.inventario_sucursal_norte;
DROP TABLE IF EXISTS dbo.inventario_sucursal_sur;
GO

CREATE TABLE dbo.inventario_sucursal_norte (
    id_producto INT,
    nombre_producto VARCHAR(100) NOT NULL,
    categoria VARCHAR(50),
    stock INT NOT NULL
);

CREATE TABLE dbo.inventario_sucursal_sur (
    id_producto INT,
    nombre_producto VARCHAR(100) NOT NULL,
    categoria VARCHAR(50),
    stock INT NOT NULL
);
GO

INSERT INTO dbo.inventario_sucursal_norte
    (id_producto, nombre_producto, categoria, stock)
VALUES
(101, 'Laptop Pro 15', 'Computación', 8),
(102, 'Mouse Inalámbrico', 'Accesorios', 30),
(103, 'Monitor 4K 27"', 'Computación', 5),
(104, 'Teclado Mecánico', 'Accesorios', 20),
(105, 'Auriculares BT Pro', 'Audio', 15),
(106, 'SSD Externo 1TB', 'Almacenamiento', 10),
(107, 'Webcam HD 1080p', 'Accesorios', 12);

INSERT INTO dbo.inventario_sucursal_sur
    (id_producto, nombre_producto, categoria, stock)
VALUES
(103, 'Monitor 4K 27"', 'Computación', 3),
(104, 'Teclado Mecánico', 'Accesorios', 18),
(106, 'SSD Externo 1TB', 'Almacenamiento', 7),
(108, 'Laptop Basic 14', 'Computación', 6),
(109, 'Parlante Bluetooth', 'Audio', 22),
(110, 'Hub USB-C 7p', 'Accesorios', 35),
(111, 'Webcam HD 1080p', 'Accesorios', 9);
GO
