-- Cartera de tarjetas de crédito del sector bancario por año
-- Bancos (tipo_entidad = 1), tarjetas de crédito (unicap = 2),
-- renglón TOTAL (renglon = 5), periodo 2023-2025.
--
-- Para cada mes se suma la cartera de todos los bancos; luego se
-- promedian los 12 meses de cada año. Valores en pesos.
-- Cartera vencida = cartera total - cartera vigente.
-- El porcentaje vencido coincide con la tasa monetaria estimada.

WITH mensual AS (
    SELECT
        fecha_corte,
        EXTRACT(YEAR FROM fecha_corte) AS anio,
        SUM(saldo_cartera) AS cartera_total,
        SUM(saldo_vigente) AS cartera_vigente,
        SUM(saldo_cartera - saldo_vigente) AS cartera_vencida
    FROM `estudia-datos-515116.mart.fct_cartera`
    WHERE tipo_entidad = 1
        AND unicap = 2
        AND renglon = 5
        AND fecha_corte >= '2023-01-01'
        AND fecha_corte < '2026-01-01'
    GROUP BY fecha_corte
)

SELECT
    anio,
    COUNT(*) AS meses,
    ROUND(AVG(cartera_total), 0) AS cartera_total_promedio,
    ROUND(AVG(cartera_vigente), 0) AS cartera_vigente_promedio,
    ROUND(AVG(cartera_vencida), 0) AS cartera_vencida_promedio,
    ROUND(SAFE_DIVIDE(SUM(cartera_vencida), SUM(cartera_total)) * 100, 2)
        AS porcentaje_vencido
FROM mensual
GROUP BY anio
ORDER BY anio;
