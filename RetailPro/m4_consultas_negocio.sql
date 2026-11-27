-- Motor utilizado: SQL Server (SSMS)
-- Pre-entrega 4: Extrayendo métricas clave con SQL
-- Base de datos: Ventas_Tech_DB (la misma creada en M3)

USE Ventas_Tech_DB;
GO

/* ===========================================================
   CONSULTA 1 — Resumen ejecutivo mensual
   Total facturado, cantidad de pedidos y ticket promedio por mes
   =========================================================== */
SELECT
    MONTH(fecha_venta)                                        AS mes,
    SUM(cantidad * precio_unitario)                           AS total_facturado,
    COUNT(*)                                                  AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(10,2))    AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
GO

/* ===========================================================
   CONSULTA 2 — Ranking de productos
   Top 5 de id_producto por total facturado
   =========================================================== */
SELECT TOP 5
    id_producto,
    SUM(cantidad)                   AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;
GO

/* ===========================================================
   CONSULTA 3 — Clientes recurrentes
   id_cliente con más de un pedido
   =========================================================== */
SELECT
    id_cliente,
    COUNT(*)                        AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;
GO

/* ===========================================================
   CONSULTA 4 — Productos por encima / por debajo del promedio
   Se compara contra el promedio de los totales por producto
   =========================================================== */
WITH totales_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS posicion_vs_promedio
FROM totales_producto
ORDER BY total_facturado DESC;
GO

/* ===========================================================
   HALLAZGOS
   =========================================================== */
-- 1. El producto 1 concentra el 55.9% de la facturación total (3,600 de 6,444)
--    y, junto con el producto 3, llega al 76.8%. Son los únicos dos productos
--    por encima del promedio de facturación por producto (1,074).
-- 2. El producto 2 es el más vendido en unidades (13 de 29, el 44.8%) pero solo
--    aporta el 5.6% de la facturación (364), porque su precio unitario es bajo.
-- 3. Los 5 clientes compraron exactamente 2 veces, así que todos son recurrentes,
--    pero el gasto está muy concentrado: los clientes 1 y 5 generan el 73.6%
--    de la facturación (4,740), mientras que el cliente 4 gasta solo 510.
