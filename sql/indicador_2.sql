-- Indicador 2
-- Top 5 bancos por clientes morosos en tarjetas de credito
-- Periodo 2023-2025

WITH mensual AS (
    SELECT
        codigo_entidad,
        fecha_corte,
        SUM(clientes_morosos) AS morosos_mes

    FROM `estudia-datos-515116.mart.fct_cartera`

    WHERE tipo_entidad = 1
        AND unicap = 2
        AND renglon = 5
        AND fecha_corte >= '2023-01-01'
        AND fecha_corte < '2026-01-01'

    GROUP BY codigo_entidad, fecha_corte
),

bancos AS (
    SELECT
        codigo_entidad,
        ARRAY_AGG(
            nombreentidad
            ORDER BY fecha_corte DESC, id_fila
            LIMIT 1
        )[OFFSET(0)] AS banco

    FROM `estudia-datos-515116.mart.fct_cartera`

    WHERE tipo_entidad = 1
        AND unicap = 2
        AND renglon = 5

    GROUP BY codigo_entidad
)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY AVG(m.morosos_mes) DESC, m.codigo_entidad
    ) AS posicion,

    m.codigo_entidad,
    b.banco,
    COUNT(*) AS meses_reportados,

    ROUND(AVG(m.morosos_mes), 0)
        AS promedio_clientes_morosos

FROM mensual m

JOIN bancos b
    ON m.codigo_entidad = b.codigo_entidad

GROUP BY m.codigo_entidad, b.banco

ORDER BY posicion
LIMIT 5;
