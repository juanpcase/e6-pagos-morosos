-- Cifras de control del staging rvii_eis8
-- Validacion de filas y reglas de transformacion.

SELECT
    '01. Filas en bruto' AS control,
    COUNT(*) AS valor
FROM `estudia-datos-515116.bruto.rvii_eis8`

UNION ALL

SELECT
    '02. Filas en staging',
    COUNT(*)
FROM `estudia-datos-515116.staging.stg_rvii_eis8`

UNION ALL

SELECT
    '03. T1: identificadores distintos en bruto',
    COUNT(DISTINCT socrata_id)
FROM `estudia-datos-515116.bruto.rvii_eis8`

UNION ALL

SELECT
    '04. T1: identificadores distintos en staging',
    COUNT(DISTINCT id_fila)
FROM `estudia-datos-515116.staging.stg_rvii_eis8`

UNION ALL

SELECT
    '05. T2: errores de conversion a entero',
    COUNTIF(tipo_entidad IS NOT NULL AND SAFE_CAST(tipo_entidad AS INT64) IS NULL)
    + COUNTIF(codigo_entidad IS NOT NULL AND SAFE_CAST(codigo_entidad AS INT64) IS NULL)
    + COUNTIF(unicap IS NOT NULL AND SAFE_CAST(unicap AS INT64) IS NULL)
    + COUNTIF(renglon IS NOT NULL AND SAFE_CAST(renglon AS INT64) IS NULL)
    + COUNTIF(_16_n_mero_de_clientes_mora IS NOT NULL AND SAFE_CAST(_16_n_mero_de_clientes_mora AS INT64) IS NULL)
FROM `estudia-datos-515116.bruto.rvii_eis8`

UNION ALL

SELECT
    '06. T3: errores de conversion a NUMERIC',
    COUNTIF(campo IS NOT NULL AND SAFE_CAST(campo AS NUMERIC) IS NULL)
FROM `estudia-datos-515116.bruto.rvii_eis8`,
UNNEST([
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
    _17_calificaci_n_de_riesgo,
    _18_calificaci_n_de_riesgo,
    _19_calificaci_n_de_riesgo,
    _20_calificaci_n_de_riesgo,
    _21_calificaci_n_de_riesgo,
    _22_calificaci_n_de_riesgo,
    _23_calificaci_n_de_riesgo,
    _24_calificaci_n_de_riesgo,
    _25_calificaci_n_de_riesgo,
    _26_calificaci_n_de_riesgo
]) AS campo

UNION ALL

SELECT
    '07. T4: errores de conversion a DATE',
    COUNTIF(
        fecha_corte IS NOT NULL
        AND SAFE_CAST(SUBSTR(fecha_corte, 1, 10) AS DATE) IS NULL
    )
FROM `estudia-datos-515116.bruto.rvii_eis8`

UNION ALL

SELECT
    '08. T5: errores de conversion a TIMESTAMP',
    COUNTIF(socrata_creado IS NOT NULL AND SAFE_CAST(socrata_creado AS TIMESTAMP) IS NULL)
    + COUNTIF(socrata_actualizado IS NOT NULL AND SAFE_CAST(socrata_actualizado AS TIMESTAMP) IS NULL)
FROM `estudia-datos-515116.bruto.rvii_eis8`

UNION ALL

SELECT
    '09. T6: nombres de entidades distintos en bruto',
    COUNT(DISTINCT nombreentidad)
FROM `estudia-datos-515116.bruto.rvii_eis8`

UNION ALL

SELECT
    '10. T6: nombres de entidades distintos en staging',
    COUNT(DISTINCT nombreentidad)
FROM `estudia-datos-515116.staging.stg_rvii_eis8`

ORDER BY control;
