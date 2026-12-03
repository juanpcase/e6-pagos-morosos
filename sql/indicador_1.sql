WITH base AS (
    SELECT
        tipo_entidad,
        codigo_entidad,
        nombreentidad,
        fecha_corte,
        unicap,
        renglon,
        id_fila,
        _16_n_mero_de_clientes_mora AS clientes_morosos,
        _17_calificaci_n_de_riesgo AS clientes_a,
        _19_calificaci_n_de_riesgo AS clientes_b,
        _21_calificaci_n_de_riesgo AS clientes_c,
        _23_calificaci_n_de_riesgo AS clientes_d,
        _25_calificaci_n_de_riesgo AS clientes_e,
        ROW_NUMBER() OVER (
            PARTITION BY
                tipo_entidad,
                codigo_entidad,
                fecha_corte,
                unicap,
                renglon,
                desc_renglon
            ORDER BY socrata_actualizado DESC, id_fila
        ) AS n_copia
    FROM `estudia-datos-515116.staging.stg_rvii_eis8`
),

productos AS (
    SELECT
        *,
        clientes_a + clientes_b + clientes_c +
        clientes_d + clientes_e AS clientes_totales,
        CASE
            WHEN id_fila = 'row-6ydg_3q5w_nhif'
                THEN 1
            ELSE 0
        END AS registro_atipico
    FROM base
    WHERE n_copia = 1
        AND tipo_entidad = 1
        AND unicap IN (1, 2, 3, 4, 5, 6, 7, 8)
        AND renglon = 5
        AND fecha_corte >= DATE '2020-01-01'
),

indicador AS (
    SELECT
        codigo_entidad,
        nombreentidad,
        fecha_corte,
        COUNT(*) AS registros,
        COUNT(DISTINCT unicap) AS productos_reportados,
        COUNT(DISTINCT IF(
            clientes_totales > 0, unicap, NULL
        )) AS productos_con_clientes,
        SUM(clientes_totales) AS clientes_totales,
        SUM(clientes_morosos) AS clientes_morosos,
        SUM(clientes_a) AS clientes_a,
        SUM(clientes_b) AS clientes_b,
        SUM(clientes_c) AS clientes_c,
        SUM(clientes_d) AS clientes_d,
        SUM(clientes_e) AS clientes_e,
        SUM(registro_atipico) AS registros_atipicos,
        SUM(IF(
            registro_atipico = 0,
            clientes_totales, 0
        )) AS clientes_sin_atipicos,
        SUM(IF(
            registro_atipico = 0,
            clientes_morosos, 0
        )) AS morosos_sin_atipicos
    FROM productos
    GROUP BY
        codigo_entidad,
        nombreentidad,
        fecha_corte
),

sector AS (
    SELECT
        *,
        SUM(clientes_totales) OVER (
            PARTITION BY fecha_corte
        ) AS clientes_sector,
        SUM(clientes_morosos) OVER (
            PARTITION BY fecha_corte
        ) AS morosos_sector,
        SUM(clientes_sin_atipicos) OVER (
            PARTITION BY fecha_corte
        ) AS clientes_sector_sin_atipicos,
        SUM(morosos_sin_atipicos) OVER (
            PARTITION BY fecha_corte
        ) AS morosos_sector_sin_atipicos,
        SUM(registros_atipicos) OVER (
            PARTITION BY fecha_corte
        ) AS registros_atipicos_sector
    FROM indicador
),

tasas AS (
    SELECT
        *,
        SAFE_DIVIDE(
            clientes_morosos, clientes_totales
        ) * 100 AS tasa_banco,
        SAFE_DIVIDE(
            morosos_sector, clientes_sector
        ) * 100 AS tasa_sector,
        SAFE_DIVIDE(
            morosos_sin_atipicos,
            clientes_sin_atipicos
        ) * 100 AS tasa_banco_alternativa,
        SAFE_DIVIDE(
            morosos_sector_sin_atipicos,
            clientes_sector_sin_atipicos
        ) * 100 AS tasa_sector_alternativa
    FROM sector
)

SELECT
    codigo_entidad,
    nombreentidad,
    fecha_corte,

    -- Cobertura de productos
    registros,
    productos_reportados,
    productos_con_clientes,
    productos_reportados - productos_con_clientes
        AS productos_sin_clientes,

    -- Clientes y morosidad
    clientes_totales,
    clientes_morosos,
    clientes_totales - clientes_morosos
        AS clientes_sin_mora_mayor_30_dias,
    ROUND(tasa_banco, 2)
        AS tasa_morosidad_pct,

    -- Comparacion sectorial
    clientes_sector,
    morosos_sector,
    ROUND(tasa_sector, 2)
        AS tasa_morosidad_sector_pct,
    ROUND(tasa_banco - tasa_sector, 2)
        AS brecha_morosidad_pp,

    CASE
        WHEN tasa_banco IS NULL
            OR tasa_sector IS NULL
            THEN 'Sin datos suficientes'
        WHEN ROUND(tasa_banco - tasa_sector, 2) > 0
            THEN 'Por encima del sector'
        WHEN ROUND(tasa_banco - tasa_sector, 2) < 0
            THEN 'Por debajo del sector'
        ELSE 'Igual al sector'
    END AS posicion_frente_sector,

    ROUND(SAFE_DIVIDE(
        clientes_totales, clientes_sector
    ) * 100, 2) AS participacion_clientes_sector_pct,

    ROUND(SAFE_DIVIDE(
        clientes_morosos, morosos_sector
    ) * 100, 2) AS participacion_morosos_sector_pct,

    -- Distribucion por calificacion de riesgo
    clientes_a,
    clientes_b,
    clientes_c,
    clientes_d,
    clientes_e,

    ROUND(SAFE_DIVIDE(
        clientes_a, clientes_totales
    ) * 100, 2) AS participacion_a_pct,

    ROUND(SAFE_DIVIDE(
        clientes_b, clientes_totales
    ) * 100, 2) AS participacion_b_pct,

    ROUND(SAFE_DIVIDE(
        clientes_c, clientes_totales
    ) * 100, 2) AS participacion_c_pct,

    ROUND(SAFE_DIVIDE(
        clientes_d, clientes_totales
    ) * 100, 2) AS participacion_d_pct,

    ROUND(SAFE_DIVIDE(
        clientes_e, clientes_totales
    ) * 100, 2) AS participacion_e_pct,

    -- Control de calidad
    registros_atipicos,
    registros_atipicos_sector,

    CASE
        WHEN registros_atipicos > 0
            THEN 'Registro atipico identificado'
        WHEN registros_atipicos_sector > 0
            THEN 'Referencia sectorial afectada'
        ELSE 'Sin alerta identificada'
    END AS alerta_calidad,

    -- Analisis de sensibilidad
    ROUND(tasa_banco_alternativa, 2)
        AS tasa_banco_sin_atipicos_pct,

    ROUND(tasa_sector_alternativa, 2)
        AS tasa_sector_sin_atipicos_pct,

    ROUND(
        tasa_banco_alternativa -
        tasa_sector_alternativa, 2
    ) AS brecha_sin_atipicos_pp,

    ROUND(
        tasa_sector_alternativa - tasa_sector, 2
    ) AS impacto_atipicos_sector_pp

FROM tasas
ORDER BY
    fecha_corte DESC,
    tasa_morosidad_pct DESC;