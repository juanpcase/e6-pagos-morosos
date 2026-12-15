-- Hallazgo 1 (Sesión 8)
-- Las tarjetas de crédito son el producto con más clientes morosos
-- en los bancos colombianos (tipo_entidad = 1, renglón TOTAL), 2023-2025.
--
-- Para cada producto y mes se suman los clientes morosos de todos los
-- bancos; luego se promedian los 36 meses. Se compara el primer producto
-- con el segundo.
-- Qué debería salir: tarjetas de crédito con 625.637, libre inversión con
-- 451.094 y una diferencia de 38,7 %.

WITH mensual AS (
    SELECT
        unicap,
        fecha_corte,
        MAX(descrip_uc) AS producto,
        SUM(clientes_morosos) AS morosos_mes
    FROM `estudia-datos-515116.mart.fct_cartera`
    WHERE tipo_entidad = 1
        AND renglon = 5
        AND fecha_corte >= '2023-01-01'
        AND fecha_corte < '2026-01-01'
    GROUP BY unicap, fecha_corte
),

ranking AS (
    SELECT
        unicap,
        MAX(producto) AS producto,
        COUNT(*) AS meses,
        AVG(morosos_mes) AS promedio_morosos,
        RANK() OVER (ORDER BY AVG(morosos_mes) DESC) AS posicion
    FROM mensual
    GROUP BY unicap
)

SELECT
    posicion,
    producto,
    meses,
    ROUND(promedio_morosos, 0) AS promedio_mensual_morosos,
    ROUND((promedio_morosos / LEAD(promedio_morosos) OVER (ORDER BY posicion) - 1) * 100, 1)
        AS diferencia_con_siguiente_pct
FROM ranking
WHERE posicion <= 2
ORDER BY posicion;
