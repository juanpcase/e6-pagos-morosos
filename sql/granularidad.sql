-- Validacion de granularidad
-- Periodo 2023-2025
-- Cada fila representa un registro agregado por entidad,
-- fecha de corte, unidad de captura y renglon.
-- No representa un cliente individual.

-- Control de clave tecnica

SELECT
    COUNT(*) AS total_filas,
    COUNT(DISTINCT id_fila) AS ids_unicos,
    COUNTIF(id_fila IS NULL) AS ids_nulos
FROM `estudia-datos-515116.mart.fct_cartera`;

-- Control de clave natural

SELECT
    tipo_entidad,
    codigo_entidad,
    fecha_corte,
    unicap,
    renglon,
    desc_renglon,
    COUNT(*) AS repeticiones
FROM `estudia-datos-515116.mart.fct_cartera`
GROUP BY
    tipo_entidad,
    codigo_entidad,
    fecha_corte,
    unicap,
    renglon,
    desc_renglon
HAVING COUNT(*) > 1;
