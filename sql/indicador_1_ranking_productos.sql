-- Indicador 1
-- Ranking de productos por promedio mensual de clientes morosos
-- Sector bancario colombiano, 2023-2025

WITH mensual AS (
    SELECT
        unicap,
        fecha_corte,
        SUM(clientes_morosos) AS morosos_mes,
        COUNT(DISTINCT codigo_entidad) AS bancos_mes

    FROM `estudia-datos-515116.mart.fct_cartera`

    WHERE tipo_entidad = 1
        AND renglon = 5
        AND fecha_corte >= '2023-01-01'
        AND fecha_corte < '2026-01-01'

    GROUP BY unicap, fecha_corte
),

productos AS (
    SELECT
        unicap,
        MAX(descrip_uc) AS producto
    FROM `estudia-datos-515116.mart.fct_cartera`
    WHERE tipo_entidad = 1
        AND renglon = 5
        AND fecha_corte >= '2023-01-01'
        AND fecha_corte < '2026-01-01'
    GROUP BY unicap
),

resumen AS (
    SELECT
        unicap,
        COUNT(*) AS meses_reportados,
        AVG(morosos_mes) AS promedio_mensual,
        AVG(bancos_mes) AS promedio_bancos
    FROM mensual
    GROUP BY unicap
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY r.promedio_mensual DESC
    ) AS posicion,

    r.unicap,
    p.producto,
    r.meses_reportados,

    ROUND(r.promedio_mensual, 0)
        AS promedio_clientes_morosos,

    ROUND(r.promedio_bancos, 1)
        AS promedio_bancos_reportantes

FROM resumen r
JOIN productos p
    ON r.unicap = p.unicap

ORDER BY posicion;
