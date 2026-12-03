WITH base AS (
    SELECT
        tipo_entidad,
        codigo_entidad,
        nombreentidad,
        fecha_corte,
        unicap,
        renglon,
        desc_renglon,
        id_fila,
        _16_n_mero_de_clientes_mora AS clientes_morosos,
        _17_calificaci_n_de_riesgo +
        _19_calificaci_n_de_riesgo +
        _21_calificaci_n_de_riesgo +
        _23_calificaci_n_de_riesgo +
        _25_calificaci_n_de_riesgo AS clientes_totales,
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

poblacion AS (
    SELECT *
    FROM base
    WHERE n_copia = 1
        AND tipo_entidad = 1
        AND unicap IN (1, 2, 3, 4, 5, 6, 7, 8)
        AND renglon = 5
        AND fecha_corte >= DATE '2020-01-01'
)

SELECT
    '01. Filas staging' AS control,
    COUNT(*) AS valor
FROM base

UNION ALL

SELECT
    '02. Llaves distintas',
    COUNT(DISTINCT FORMAT('%t', (
        tipo_entidad,
        codigo_entidad,
        fecha_corte,
        unicap,
        renglon,
        desc_renglon
    )))
FROM base

UNION ALL

SELECT
    '03. Filas despues de H1',
    COUNTIF(n_copia = 1)
FROM base

UNION ALL

SELECT
    '04. Registros seleccionados',
    COUNT(*)
FROM poblacion

UNION ALL

SELECT
    '05. Registros con clientes',
    COUNTIF(clientes_totales > 0)
FROM poblacion

UNION ALL

SELECT
    '06. Registros sin clientes',
    COUNTIF(clientes_totales = 0)
FROM poblacion

UNION ALL

SELECT
    '07. Inconsistencias de morosidad',
    COUNTIF(clientes_morosos > clientes_totales)
FROM poblacion

UNION ALL

SELECT
    '08. Registros con nulos',
    COUNTIF(
        clientes_totales IS NULL
        OR clientes_morosos IS NULL
    )
FROM poblacion

UNION ALL

SELECT
    '09. Registros negativos',
    COUNTIF(
        clientes_totales < 0
        OR clientes_morosos < 0
    )
FROM poblacion

UNION ALL

SELECT
    '10. Bancos distintos',
    COUNT(DISTINCT codigo_entidad)
FROM poblacion

UNION ALL

SELECT
    '11. Productos distintos',
    COUNT(DISTINCT unicap)
FROM poblacion

UNION ALL

SELECT
    '12. Meses distintos',
    COUNT(DISTINCT fecha_corte)
FROM poblacion

UNION ALL

SELECT
    '13. Registros atipicos identificados',
    COUNTIF(id_fila = 'row-6ydg_3q5w_nhif')
FROM poblacion

UNION ALL

SELECT
    '14. Registros sin atipico identificado',
    COUNTIF(id_fila != 'row-6ydg_3q5w_nhif')
FROM poblacion

UNION ALL

SELECT
    '15. Filas esperadas del indicador',
    COUNT(DISTINCT FORMAT('%t', (
        codigo_entidad,
        nombreentidad,
        fecha_corte
    )))
FROM poblacion

ORDER BY control;