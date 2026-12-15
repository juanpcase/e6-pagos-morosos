-- Indicador 2 desde el mart (Sesión 7)
-- Top 5 de bancos por promedio mensual de clientes morosos en tarjetas de
-- crédito, 2023-2025, ahora con el nombre que trae la dimensión de entidades.
-- Esperado: los mismos valores de indicador_2_top5_bancos_tarjetas.sql
-- (101.850 · 96.245 · 93.105 · 75.514 · 58.054).

WITH mensual AS (
    SELECT
        f.tipo_entidad,
        f.codigo_entidad,
        f.fecha_corte,
        SUM(f.clientes_morosos) AS morosos_mes
    FROM `estudia-datos-515116.mart.fct_cartera` AS f
    WHERE f.tipo_entidad = 1
        AND f.unicap = 2
        AND f.renglon = 5
        AND f.fecha_corte >= '2023-01-01'
        AND f.fecha_corte < '2026-01-01'
    GROUP BY f.tipo_entidad, f.codigo_entidad, f.fecha_corte
)

SELECT
    d.nombre_entidad,
    d.tipo_entidad_descripcion,
    COUNT(*) AS meses,
    ROUND(AVG(m.morosos_mes), 0) AS promedio_clientes_morosos
FROM mensual AS m
JOIN `estudia-datos-515116.mart.dim_entidad` AS d
    ON d.tipo_entidad = m.tipo_entidad
    AND d.codigo_entidad = m.codigo_entidad
GROUP BY d.nombre_entidad, d.tipo_entidad_descripcion
ORDER BY promedio_clientes_morosos DESC
LIMIT 5;
