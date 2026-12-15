CREATE OR REPLACE VIEW
`estudia-datos-515116.mart.vw_productos_mensual` AS

SELECT
    fecha_corte,
    EXTRACT(YEAR FROM fecha_corte) AS anio,
    unicap,
    MAX(descrip_uc) AS producto,
    SUM(clientes_morosos) AS clientes_morosos,
    COUNT(DISTINCT codigo_entidad) AS bancos

FROM `estudia-datos-515116.mart.fct_cartera`

WHERE tipo_entidad = 1
    AND renglon = 5
    AND fecha_corte >= '2023-01-01'
    AND fecha_corte < '2026-01-01'

GROUP BY fecha_corte, unicap;
