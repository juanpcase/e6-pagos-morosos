-- Controles del mart (Sesión 7)
-- Une la tabla de hechos con la dimensión de entidades y comprueba que el
-- JOIN no pierde ni duplica filas.
-- Esperado: 01 = 04 (28.866), 02 = 0, 03 = 0 y 05 = 06
-- (suma de clientes morosos igual antes y después del JOIN).

WITH unido AS (
    SELECT
        f.clientes_morosos,
        d.codigo_entidad AS clave_dim
    FROM `estudia-datos-515116.mart.fct_cartera` AS f
    LEFT JOIN `estudia-datos-515116.mart.dim_entidad` AS d
        ON d.tipo_entidad = f.tipo_entidad
        AND d.codigo_entidad = f.codigo_entidad
)

SELECT '01 filas en el hecho' AS control, COUNT(*) AS valor
FROM `estudia-datos-515116.mart.fct_cartera`
UNION ALL
SELECT '02 claves repetidas en la dimension',
    COUNT(*) - COUNT(DISTINCT FORMAT('%d-%d', tipo_entidad, codigo_entidad))
FROM `estudia-datos-515116.mart.dim_entidad`
UNION ALL
SELECT '03 filas del hecho sin dimension', COUNTIF(clave_dim IS NULL)
FROM unido
UNION ALL
SELECT '04 filas despues del JOIN', COUNT(*)
FROM unido
UNION ALL
SELECT '05 suma de clientes morosos antes del JOIN', SUM(clientes_morosos)
FROM `estudia-datos-515116.mart.fct_cartera`
UNION ALL
SELECT '06 suma de clientes morosos despues del JOIN', SUM(clientes_morosos)
FROM unido
ORDER BY control;
