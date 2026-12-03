WITH indicador AS (
    SELECT
        codigo_entidad,
        nombreentidad,
        fecha_corte,
        COUNT(*) AS registros,
        SUM(clientes_morosos) AS clientes_morosos,
        SUM(clientes_a) AS clientes_a,
        SUM(clientes_b) AS clientes_b,
        SUM(clientes_c) AS clientes_c,
        SUM(clientes_d) AS clientes_d,
        SUM(clientes_e) AS clientes_e,
        SUM(
            clientes_a + clientes_b + clientes_c +
            clientes_d + clientes_e
        ) AS clientes_totales

    FROM `estudia-datos-515116.mart.fct_cartera`

    WHERE tipo_entidad = 1
        AND unicap = 2
        AND renglon = 5
        AND fecha_corte >= DATE '2020-01-01'

    GROUP BY
        codigo_entidad,
        nombreentidad,
        fecha_corte
)

SELECT
    codigo_entidad,
    nombreentidad,
    fecha_corte,
    registros,
    clientes_totales,
    clientes_morosos,
    clientes_totales - clientes_morosos
        AS clientes_sin_mora_mayor_30_dias,

    ROUND(
        SAFE_DIVIDE(clientes_morosos, clientes_totales) * 100,
        2
    ) AS tasa_morosidad_pct,

    clientes_a,
    clientes_b,
    clientes_c,
    clientes_d,
    clientes_e,

    ROUND(SAFE_DIVIDE(clientes_a, clientes_totales) * 100, 2)
        AS participacion_a_pct,
    ROUND(SAFE_DIVIDE(clientes_b, clientes_totales) * 100, 2)
        AS participacion_b_pct,
    ROUND(SAFE_DIVIDE(clientes_c, clientes_totales) * 100, 2)
        AS participacion_c_pct,
    ROUND(SAFE_DIVIDE(clientes_d, clientes_totales) * 100, 2)
        AS participacion_d_pct,
    ROUND(SAFE_DIVIDE(clientes_e, clientes_totales) * 100, 2)
        AS participacion_e_pct

FROM indicador
ORDER BY fecha_corte DESC, tasa_morosidad_pct DESC;