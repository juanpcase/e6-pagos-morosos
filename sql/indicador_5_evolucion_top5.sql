-- Evolucion anual y posicion competitiva
-- Ranking calculado sobre todos los bancos

WITH anual AS (
    SELECT
        anio,
        codigo_entidad,
        MAX(banco) AS banco,
        LOGICAL_OR(es_top5) AS es_top5,
        COUNT(*) AS meses,
        AVG(clientes_morosos) AS promedio_morosos,
        AVG(saldo_cartera) AS cartera_promedio,
        AVG(saldo_vencido_estimado) AS vencido_promedio,

        SAFE_DIVIDE(
            SUM(clientes_morosos),
            SUM(clientes_calificados)
        ) * 100 AS tasa_clientes_pct,

        SAFE_DIVIDE(
            SUM(saldo_vencido_estimado),
            SUM(saldo_cartera)
        ) * 100 AS tasa_monetaria_pct,

        AVG(participacion_mercado) * 100
            AS participacion_mercado_pct,

        AVG(participacion_cartera_vencida) * 100
            AS participacion_vencida_pct

    FROM `estudia-datos-515116.mart.vw_tarjetas_mensual`

    GROUP BY anio, codigo_entidad
),

ranking AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY anio
            ORDER BY promedio_morosos DESC
        ) AS posicion_sector,

        LAG(promedio_morosos) OVER (
            PARTITION BY codigo_entidad
            ORDER BY anio
        ) AS morosos_anterior

    FROM anual
)

SELECT
    anio,
    banco,
    meses,
    posicion_sector,
    ROUND(promedio_morosos, 0) AS promedio_morosos,

    ROUND(
        SAFE_DIVIDE(
            promedio_morosos - morosos_anterior,
            morosos_anterior
        ) * 100, 2
    ) AS variacion_anual_pct,

    ROUND(cartera_promedio, 2) AS cartera_promedio,
    ROUND(vencido_promedio, 2) AS vencido_promedio,
    ROUND(tasa_clientes_pct, 2) AS tasa_clientes_pct,
    ROUND(tasa_monetaria_pct, 2) AS tasa_monetaria_pct,
    ROUND(participacion_mercado_pct, 2) AS mercado_pct,
    ROUND(participacion_vencida_pct, 2) AS vencida_pct

FROM ranking
WHERE es_top5 = TRUE
ORDER BY anio, posicion_sector;
