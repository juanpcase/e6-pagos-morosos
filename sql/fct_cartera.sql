CREATE OR REPLACE TABLE
    `estudia-datos-515116.mart.fct_cartera` AS

WITH base AS (
    SELECT
        tipo_entidad,
        codigo_entidad,
        nombreentidad,
        fecha_corte,
        unicap,
        descrip_uc,
        renglon,
        desc_renglon,

        _1_saldo_de_la_cartera_a AS saldo_cartera,
        _2_vigente AS saldo_vigente,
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

        _16_n_mero_de_clientes_mora AS clientes_morosos,

        _17_calificaci_n_de_riesgo AS clientes_a,
        _18_calificaci_n_de_riesgo AS saldo_a,
        _19_calificaci_n_de_riesgo AS clientes_b,
        _20_calificaci_n_de_riesgo AS saldo_b,
        _21_calificaci_n_de_riesgo AS clientes_c,
        _22_calificaci_n_de_riesgo AS saldo_c,
        _23_calificaci_n_de_riesgo AS clientes_d,
        _24_calificaci_n_de_riesgo AS saldo_d,
        _25_calificaci_n_de_riesgo AS clientes_e,
        _26_calificaci_n_de_riesgo AS saldo_e,

        id_fila,
        socrata_actualizado,

        ROW_NUMBER() OVER (
            PARTITION BY
                tipo_entidad,
                codigo_entidad,
                fecha_corte,
                unicap,
                renglon,
                desc_renglon
            ORDER BY socrata_actualizado DESC, id_fila
        ) AS n_copia,

        COUNT(*) OVER (
            PARTITION BY
                tipo_entidad,
                codigo_entidad,
                fecha_corte,
                unicap,
                renglon,
                desc_renglon
        ) AS filas_en_staging

    FROM `estudia-datos-515116.staging.stg_rvii_eis8`
)

SELECT
    * EXCEPT(n_copia)
FROM base
WHERE n_copia = 1;