-- Indicadores sectoriales anuales
-- Tarjetas de credito, 2023-2025

WITH mensual AS (
    SELECT
        anio,
        fecha_corte,
        COUNT(DISTINCT codigo_entidad) AS bancos,
        SUM(clientes_morosos) AS morosos,
        SUM(clientes_calificados) AS clientes,
        SUM(saldo_cartera) AS cartera,
        SUM(saldo_vencido_estimado) AS vencido

    FROM `estudia-datos-515116.mart.vw_tarjetas_mensual`

    GROUP BY anio, fecha_corte
)

SELECT
    anio,
    COUNT(*) AS meses,
    ROUND(AVG(bancos), 1) AS bancos_promedio,
    ROUND(AVG(morosos), 0) AS promedio_morosos,
    ROUND(AVG(cartera), 2) AS cartera_promedio,
    ROUND(AVG(vencido), 2) AS vencido_promedio,

    ROUND(
        SAFE_DIVIDE(SUM(morosos), SUM(clientes)) * 100, 2
    ) AS tasa_clientes_estimada_pct,

    ROUND(
        SAFE_DIVIDE(SUM(vencido), SUM(cartera)) * 100, 2
    ) AS tasa_monetaria_estimada_pct

FROM mensual
GROUP BY anio
ORDER BY anio;
