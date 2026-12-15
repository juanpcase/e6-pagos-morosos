-- Staging de rvii_eis8
-- Origen: bruto.rvii_eis8, cargado como texto.
-- T1: Renombrar identificador de Socrata.
-- T2: Convertir codigos y cantidades a enteros.
-- T3: Convertir saldos y campos de riesgo a numericos.
-- T4: Convertir fecha de corte a DATE.
-- T5: Convertir fechas de Socrata a TIMESTAMP.
-- T6: Eliminar espacios innecesarios en textos.

CREATE OR REPLACE VIEW
`estudia-datos-515116.staging.stg_rvii_eis8` AS

SELECT
    socrata_id AS id_fila,
    SAFE_CAST(socrata_creado AS TIMESTAMP) AS socrata_creado,
    SAFE_CAST(socrata_actualizado AS TIMESTAMP) AS socrata_actualizado,
    socrata_version,
    SAFE_CAST(tipo_entidad AS INT64) AS tipo_entidad,
    SAFE_CAST(codigo_entidad AS INT64) AS codigo_entidad,
    TRIM(nombreentidad) AS nombreentidad,
    SAFE_CAST(SUBSTR(fecha_corte, 1, 10) AS DATE) AS fecha_corte,
    SAFE_CAST(unicap AS INT64) AS unicap,
    TRIM(descrip_uc) AS descrip_uc,
    SAFE_CAST(renglon AS INT64) AS renglon,
    TRIM(desc_renglon) AS desc_renglon,
    SAFE_CAST(_1_saldo_de_la_cartera_a AS NUMERIC) AS _1_saldo_de_la_cartera_a,
    SAFE_CAST(_2_vigente AS NUMERIC) AS _2_vigente,
    SAFE_CAST(_3_vencida_1_2_meses AS NUMERIC) AS _3_vencida_1_2_meses,
    SAFE_CAST(_4_vencida_2_3_meses AS NUMERIC) AS _4_vencida_2_3_meses,
    SAFE_CAST(_5_vencida_1_3_meses AS NUMERIC) AS _5_vencida_1_3_meses,
    SAFE_CAST(_6_vencida_3_4_meses AS NUMERIC) AS _6_vencida_3_4_meses,
    SAFE_CAST(_7_vencida_de_4_meses AS NUMERIC) AS _7_vencida_de_4_meses,
    SAFE_CAST(_8_vencida_3_6_meses AS NUMERIC) AS _8_vencida_3_6_meses,
    SAFE_CAST(_9_vencida_6_meses AS NUMERIC) AS _9_vencida_6_meses,
    SAFE_CAST(_10_vencida_1_4_meses AS NUMERIC) AS _10_vencida_1_4_meses,
    SAFE_CAST(_11_vencida_4_6_meses AS NUMERIC) AS _11_vencida_4_6_meses,
    SAFE_CAST(_12_vencida_6_12_meses AS NUMERIC) AS _12_vencida_6_12_meses,
    SAFE_CAST(_13_vencida_12_18_meses AS NUMERIC) AS _13_vencida_12_18_meses,
    SAFE_CAST(_14_vencida_12_meses AS NUMERIC) AS _14_vencida_12_meses,
    SAFE_CAST(_15_vencida_18_meses AS NUMERIC) AS _15_vencida_18_meses,
    SAFE_CAST(_16_n_mero_de_clientes_mora AS INT64) AS _16_n_mero_de_clientes_mora,
    SAFE_CAST(_17_calificaci_n_de_riesgo AS NUMERIC) AS _17_calificaci_n_de_riesgo,
    SAFE_CAST(_18_calificaci_n_de_riesgo AS NUMERIC) AS _18_calificaci_n_de_riesgo,
    SAFE_CAST(_19_calificaci_n_de_riesgo AS NUMERIC) AS _19_calificaci_n_de_riesgo,
    SAFE_CAST(_20_calificaci_n_de_riesgo AS NUMERIC) AS _20_calificaci_n_de_riesgo,
    SAFE_CAST(_21_calificaci_n_de_riesgo AS NUMERIC) AS _21_calificaci_n_de_riesgo,
    SAFE_CAST(_22_calificaci_n_de_riesgo AS NUMERIC) AS _22_calificaci_n_de_riesgo,
    SAFE_CAST(_23_calificaci_n_de_riesgo AS NUMERIC) AS _23_calificaci_n_de_riesgo,
    SAFE_CAST(_24_calificaci_n_de_riesgo AS NUMERIC) AS _24_calificaci_n_de_riesgo,
    SAFE_CAST(_25_calificaci_n_de_riesgo AS NUMERIC) AS _25_calificaci_n_de_riesgo,
    SAFE_CAST(_26_calificaci_n_de_riesgo AS NUMERIC) AS _26_calificaci_n_de_riesgo,
    archivo_origen

FROM `estudia-datos-515116.bruto.rvii_eis8`;
