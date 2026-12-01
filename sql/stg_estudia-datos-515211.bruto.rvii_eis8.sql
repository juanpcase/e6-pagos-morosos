-- Staging de stg_estudia-datos-515211.bruto.rvii_eis8
-- Origen: bruto.estudia-datos-515211.bruto.rvii_eis8, cargado tal como llegó (todo texto).
-- T1 tu primera regla, con palabras
-- T2 tu segunda regla, con palabras
CREATE OR REPLACE VIEW `staging.stg_estudia-datos-515211.bruto.rvii_eis8` AS
SELECT
socrata_id AS id_fila, -- el :id de la API: identifica la fila
columna_que_pasa_igual,
SAFE_CAST(columna_texto AS INT64) AS columna_numero, -- T1
CASE TRIM(columna) WHEN 'así llega' THEN 'así queda' ELSE TRIM(columna) END AS columna, --
T2
archivo_origen
FROM bruto.el;