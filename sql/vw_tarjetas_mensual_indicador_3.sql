-- Vista analitica mensual de tarjetas de credito
-- Indicadores 2, 3, 4 y 5
-- Periodo 2023-2025

CREATE OR REPLACE VIEW
    `estudia-datos-515116.mart.vw_tarjetas_mensual` AS

WITH mensual AS (
    SELECT
        codigo_entidad,
        MAX(nombreentidad) AS banco,
        fecha_corte,
        EXTRACT(YEAR FROM fecha_corte) AS anio,

        SUM(clientes_morosos) AS clientes_morosos,

        SUM(clientes_a + clientes_b + clientes_c
            + clientes_d + clientes_e)
            AS clientes_calificados,

        SUM(saldo_cartera) AS saldo_cartera,
        SUM(saldo_vigente) AS saldo_vigente,

        SUM(saldo_cartera - saldo_vigente)
            AS saldo_vencido_estimado,

        SUM(
            _3_vencida_1_2_meses
            + _4_vencida_2_3_meses
            + _8_vencida_3_6_meses
            + _9_vencida_6_meses
        ) AS saldo_vencido_tramos

    FROM `estudia-datos-515116.mart.fct_cartera`

    WHERE tipo_entidad = 1
        AND unicap = 2
        AND renglon = 5
        AND fecha_corte >= '2023-01-01'
        AND fecha_corte < '2026-01-01'

    GROUP BY codigo_entidad, fecha_corte
),

sector AS (
    SELECT
        fecha_corte,
        SUM(clientes_morosos) AS morosos_sector,
        SUM(clientes_calificados) AS clientes_sector,
        SUM(saldo_cartera) AS cartera_sector,
        SUM(saldo_vencido_estimado) AS vencido_sector
    FROM mensual
    GROUP BY fecha_corte
)

SELECT
    m.*,

    CASE
        WHEN m.codigo_entidad IN (1,13,7,56,39)
        THEN TRUE
        ELSE FALSE
    END AS es_top5,

    SAFE_DIVIDE(
        m.clientes_morosos,
        m.clientes_calificados
    ) AS tasa_clientes_estimada,

    SAFE_DIVIDE(
        m.saldo_vencido_estimado,
        m.saldo_cartera
    ) AS tasa_monetaria_estimada,

    SAFE_DIVIDE(
        m.saldo_cartera,
        s.cartera_sector
    ) AS participacion_mercado,

    SAFE_DIVIDE(
        m.saldo_vencido_estimado,
        s.vencido_sector
    ) AS participacion_cartera_vencida,

    SAFE_DIVIDE(
        s.morosos_sector,
        s.clientes_sector
    ) AS tasa_clientes_sector_estimada,

    SAFE_DIVIDE(
        s.vencido_sector,
        s.cartera_sector
    ) AS tasa_monetaria_sector_estimada,

    RANK() OVER (
        PARTITION BY m.fecha_corte
        ORDER BY m.clientes_morosos DESC
    ) AS posicion_mensual,

    m.saldo_vencido_estimado - m.saldo_vencido_tramos
        AS diferencia_metodos

FROM mensual m
JOIN sector s
    ON m.fecha_corte = s.fecha_corte;
