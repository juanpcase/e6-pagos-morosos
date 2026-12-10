-- Controles de calidad del staging rvii_eis8

WITH bruto AS (
    SELECT * FROM `estudia-datos-515116.bruto.rvii_eis8`
),
stg AS (
    SELECT * FROM `estudia-datos-515116.staging.stg_rvii_eis8`
),
campos AS (
    SELECT columna, valor
    FROM bruto
    UNPIVOT INCLUDE NULLS (
        valor FOR columna IN (
            tipo_entidad,
            codigo_entidad,
            unicap,
            renglon,
            _1_saldo_de_la_cartera_a,
            _2_vigente,
            _3_vencida_1_2_meses,
            _4_vencida_2_3_meses,
            _5_vencida_1_3_meses,
            _6_vencida_3_4_meses,
            _7_vencida_de_4_meses,
            _8_vencida_3_6_meses,
            _9_vencida_6_meses,
            _10_vencida_1_4_meses,
            _11_vencida_4_6_meses,
            _12_vencida_6_12_meses,
            _13_vencida_12_18_meses,
            _14_vencida_12_meses,
            _15_vencida_18_meses,
            _16_n_mero_de_clientes_mora,
            _17_calificaci_n_de_riesgo,
            _18_calificaci_n_de_riesgo,
            _19_calificaci_n_de_riesgo,
            _20_calificaci_n_de_riesgo,
            _21_calificaci_n_de_riesgo,
            _22_calificaci_n_de_riesgo,
            _23_calificaci_n_de_riesgo,
            _24_calificaci_n_de_riesgo,
            _25_calificaci_n_de_riesgo,
            _26_calificaci_n_de_riesgo,
            fecha_corte,
            socrata_creado,
            socrata_actualizado
        )
    )
),
conversiones AS (
    SELECT columna, valor,
        CASE
            WHEN columna IN (
                'tipo_entidad', 'codigo_entidad',
                'unicap', 'renglon',
                '_16_n_mero_de_clientes_mora'
            ) THEN SAFE_CAST(valor AS INT64) IS NULL
            WHEN columna = 'fecha_corte'
                THEN SAFE_CAST(SUBSTR(valor, 1, 10) AS DATE) IS NULL
            WHEN columna IN ('socrata_creado', 'socrata_actualizado')
                THEN SAFE_CAST(valor AS TIMESTAMP) IS NULL
            ELSE SAFE_CAST(valor AS NUMERIC) IS NULL
        END AS no_convierte
    FROM campos
)

SELECT '01 Filas en bruto' AS control, COUNT(*) AS valor
FROM bruto
UNION ALL
SELECT '02 Filas en staging', COUNT(*) FROM stg
UNION ALL
SELECT '03 T1: IDs distintos en bruto', COUNT(DISTINCT socrata_id)
FROM bruto
UNION ALL
SELECT '04 T1: IDs distintos en staging', COUNT(DISTINCT id_fila)
FROM stg
UNION ALL
SELECT '05 T6: Entidades antes', COUNT(DISTINCT nombreentidad)
FROM bruto
UNION ALL
SELECT '06 T6: Entidades despues', COUNT(DISTINCT nombreentidad)
FROM stg
UNION ALL
SELECT CONCAT('07 Nulos originales: ', columna),
    COUNTIF(valor IS NULL)
FROM conversiones
GROUP BY columna
UNION ALL
SELECT CONCAT('08 Textos vacios: ', columna),
    COUNTIF(TRIM(valor) = '')
FROM conversiones
GROUP BY columna
UNION ALL
SELECT CONCAT('09 Errores de conversion: ', columna),
    COUNTIF(valor IS NOT NULL AND TRIM(valor) != '' AND no_convierte)
FROM conversiones
GROUP BY columna
ORDER BY control;

-- Control de granularidad: clave natural compuesta

SELECT
    tipo_entidad,
    codigo_entidad,
    fecha_corte,
    unicap,
    renglon,
    desc_renglon,
    COUNT(*) AS repeticiones
FROM `estudia-datos-515116.staging.stg_rvii_eis8`
GROUP BY
    tipo_entidad,
    codigo_entidad,
    fecha_corte,
    unicap,
    renglon,
    desc_renglon
HAVING COUNT(*) > 1;

-- Control de campos descriptivos

SELECT
    COUNTIF(nombreentidad IS NULL OR nombreentidad = '') AS entidad_vacia,
    COUNTIF(descrip_uc IS NULL OR descrip_uc = '') AS producto_vacio,
    COUNTIF(desc_renglon IS NULL OR desc_renglon = '') AS concepto_vacio
FROM `estudia-datos-515116.staging.stg_rvii_eis8`;

-- Control de distribucion anual y cobertura mensual

SELECT
    EXTRACT(YEAR FROM fecha_corte) AS anio,
    COUNT(*) AS filas,
    COUNT(DISTINCT id_fila) AS ids_unicos,
    COUNT(DISTINCT fecha_corte) AS cortes,
    COUNT(DISTINCT DATE_TRUNC(fecha_corte, MONTH)) AS meses
FROM `estudia-datos-515116.staging.stg_rvii_eis8`
GROUP BY anio
ORDER BY anio;
