-- Hallazgo 2 (Sesión 8)
-- BBVA (codigo_entidad = 13) concentra en 2025 una parte de la cartera
-- vencida en tarjetas mayor que su participación de mercado, y es el único
-- de los cinco bancos con más morosos cuyos clientes morosos aumentaron
-- entre 2023 y 2025.
--
-- Usa la vista mensual de tarjetas (sql/indicador_3_vista_tarjetas_mensual.sql).
-- Participaciones: promedio de los 12 meses de 2025.
-- Variación: promedio mensual de morosos 2025 frente a 2023.
-- Qué debería salir: 30,03 % de la cartera vencida, 13,05 % del mercado
-- y +24,6 % de clientes morosos.

WITH anual AS (
    SELECT
        codigo_entidad,
        MAX(banco) AS banco,
        anio,
        AVG(clientes_morosos) AS promedio_morosos,
        AVG(participacion_mercado) * 100 AS mercado_pct,
        AVG(participacion_cartera_vencida) * 100 AS vencida_pct
    FROM `estudia-datos-515116.mart.vw_tarjetas_mensual`
    GROUP BY codigo_entidad, anio
)

SELECT
    a25.banco,
    ROUND(a25.mercado_pct, 2) AS participacion_mercado_2025_pct,
    ROUND(a25.vencida_pct, 2) AS participacion_vencida_2025_pct,
    ROUND(a25.vencida_pct / a25.mercado_pct, 2) AS veces_su_tamano,
    ROUND(a23.promedio_morosos, 0) AS morosos_2023,
    ROUND(a25.promedio_morosos, 0) AS morosos_2025,
    ROUND((a25.promedio_morosos / a23.promedio_morosos - 1) * 100, 1)
        AS variacion_morosos_pct
FROM anual a25
JOIN anual a23
    ON a23.codigo_entidad = a25.codigo_entidad
    AND a23.anio = 2023
WHERE a25.anio = 2025
    AND a25.codigo_entidad IN (1, 13, 7, 56, 39)
ORDER BY variacion_morosos_pct DESC;
