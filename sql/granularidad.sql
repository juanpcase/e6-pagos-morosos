-- S6-A: Validacion de granularidad del staging.
-- Una fila representa informacion consolidada de cartera
-- por entidad, fecha de corte, unidad y concepto reportado.
-- Llave natural: tipo_entidad, codigo_entidad, fecha_corte,
-- unicap, renglon y desc_renglon.

SELECT
    COUNT(*) AS filas,

    COUNT(DISTINCT FORMAT('%t', (
        tipo_entidad,
        codigo_entidad,
        fecha_corte,
        unicap,
        renglon,
        desc_renglon
    ))) AS llaves,

    COUNT(DISTINCT FORMAT('%t', (
        tipo_entidad,
        codigo_entidad,
        fecha_corte,
        unicap,
        renglon,
        desc_renglon,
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
        _26_calificaci_n_de_riesgo
    ))) AS llaves_con_sus_valores

FROM `estudia-datos-515116.staging.stg_rvii_eis8`
WHERE fecha_corte >= DATE '2020-01-01';