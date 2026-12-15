-- Dimensión de entidades (Sesión 7)
-- Una fila por entidad financiera que reporta en el periodo 2023-2025.
-- Clave: tipo_entidad + codigo_entidad (no se repite). Se usan las dos
-- columnas porque el mismo código puede existir en distintos tipos de entidad.
-- Regla de la clave: se toma tal como llega del staging; cada clave tiene
-- un solo nombre en el periodo, por lo que no hace falta un criterio de desempate.
-- Atributos: nombre de la entidad y descripción del tipo de entidad.

CREATE OR REPLACE TABLE
    `estudia-datos-515116.mart.dim_entidad` AS

SELECT DISTINCT
    tipo_entidad,
    codigo_entidad,
    nombreentidad AS nombre_entidad,
    CASE tipo_entidad
        WHEN 1 THEN 'Bancos'
        WHEN 2 THEN 'Corporaciones financieras'
        WHEN 4 THEN 'Compañías de financiamiento'
        WHEN 22 THEN 'Instituciones oficiales especiales'
        WHEN 32 THEN 'Cooperativas financieras'
        ELSE 'Otro'
    END AS tipo_entidad_descripcion
FROM `estudia-datos-515116.staging.stg_rvii_eis8`;
