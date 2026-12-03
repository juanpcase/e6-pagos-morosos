- S6 | Decisión: construir la tabla de hechos fct_cartera aplicando la regla H1 y conservando todos los productos financieros. Motivo: garantizar una fila por llave natural y facilitar futuros análisis. Evidencia: 64794 filas, 64794 llaves distintas y 0 llaves con copias.
## Mi consulta en 3 respuestas (S6)

Consulta: sql/indicador_1.sql

1. ¿Por qué el staging contiene 64794 registros, pero mi indicador solamente devuelve 1606?

Respuesta: Porque el staging contiene información de diferentes entidades y productos financieros, mientras que mi indicador está enfocado únicamente en la cartera de tarjetas de crédito de los bancos colombianos desde el año 2020. Al aplicar estos filtros obtuve 1606 registros correspondientes a 22 bancos.

2. ¿Por qué utilicé la regla H1 y qué podría pasar con mi indicador si no la aplicara?

Respuesta: Utilicé esta regla para garantizar que exista un solo registro por cada llave natural. Aunque en mis datos no encontré llaves repetidas después de definir la granularidad, considero importante mantener esta regla para evitar que futuras actualizaciones generen duplicados que puedan alterar los resultados del indicador.

3. ¿Qué información sobre los clientes morosos no puedo conocer a partir de mi indicador?

Respuesta: Puedo conocer la cantidad de clientes con mora superior a 30 días y calcular su participación sobre el total de clientes clasificados. Sin embargo, no puedo identificar cuántos clientes morosos pertenecen específicamente a cada categoría de riesgo, porque la fuente no relaciona directamente estas dos variables.
- S6 | Decisión: ampliar el análisis de morosidad a ocho productos de consumo y microcrédito e incorporar una referencia sectorial ponderada y un análisis de sensibilidad. Motivo: comparar el comportamiento de las entidades bancarias e identificar el impacto de datos atípicos sin alterar la información original. Evidencia: 28 bancos, 81 fechas de corte, 11.782 registros seleccionados, 2.088 resultados consolidados y cero diferencias entre los indicadores calculados desde staging y MART. Se identificó un registro atípico de Banco Finandina que modifica la tasa sectorial de abril de 2026 del 5,56 % al 6,31 % al excluirlo en el escenario alternativo.