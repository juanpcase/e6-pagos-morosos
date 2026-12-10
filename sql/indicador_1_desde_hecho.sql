-- Ranking anual de productos crediticios
-- Sector bancario colombiano, 2023-2025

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

anual AS (
    SELECT
        EXTRACT(YEAR FROM fecha_corte) AS anio,
        unicap,
        MAX(producto) AS producto,
        COUNT(*) AS meses,
        AVG(morosos_mes) AS promedio_morosos

    FROM mensual
    GROUP BY anio, unicap
)

SELECT
    anio,

    RANK() OVER (
        PARTITION BY anio
        ORDER BY promedio_morosos DESC
    ) AS posicion,

    unicap,
    producto,
    meses,
    ROUND(promedio_morosos, 0) AS promedio_morosos

FROM anual
ORDER BY anio, posicion;
