WITH base AS (
    SELECT
        tipo_entidad,
        codigo_entidad,
        fecha_corte,
        unicap,
        renglon,
        desc_renglon,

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
)

SELECT
    '01. Filas del staging' AS control,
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
    '04. Filas del indicador',
    COUNTIF(
        n_copia = 1
        AND tipo_entidad = 1
        AND unicap = 2
        AND renglon = 5
        AND fecha_corte >= DATE '2020-01-01'
    )
FROM base

ORDER BY control;