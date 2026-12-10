-- Controles financieros de tarjetas de credito
-- Periodo 2023-2025

SELECT
    anio,
    COUNT(*) AS registros,
    COUNT(DISTINCT codigo_entidad) AS bancos,
    COUNT(DISTINCT fecha_corte) AS meses,

    COUNTIF(clientes_calificados <= 0)
        AS denominador_invalido,

    COUNTIF(clientes_morosos > clientes_calificados)
        AS morosos_mayor_clientes,

    COUNTIF(saldo_cartera <= 0)
        AS cartera_invalida,

    COUNTIF(saldo_vencido_estimado < 0)
        AS vencidos_negativos,

    COUNTIF(ABS(diferencia_metodos) >= 1)
        AS registros_diferentes,

    ROUND(SUM(ABS(diferencia_metodos)), 2)
        AS diferencia_absoluta,

    ROUND(MAX(ABS(diferencia_metodos)), 2)
        AS diferencia_maxima,

    ROUND(
        SAFE_DIVIDE(
            SUM(saldo_vencido_tramos),
            SUM(saldo_cartera)
        ) * 100, 4
    ) AS tasa_por_tramos_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(saldo_vencido_estimado),
            SUM(saldo_cartera)
        ) * 100, 4
    ) AS tasa_por_diferencia_pct

FROM `estudia-datos-515116.mart.vw_tarjetas_mensual`

GROUP BY anio
ORDER BY anio;
