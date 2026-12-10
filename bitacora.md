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

## Actualizacion del proyecto - 10 de diciembre de 2026

### Decision 1. Delimitacion del periodo

Decidi trabajar con los años completos 2023, 2024 y 2025,
para facilitar la comparacion anual y evitar periodos incompletos.

La extraccion definitiva contiene 28.866 registros y 36 fechas
de corte mensuales.

### Decision 2. Enfoque de investigacion

Decidi identificar primero el producto crediticio con mayor
cantidad promedio de clientes morosos en el sector bancario
colombiano, sin seleccionar previamente un producto.

Posteriormente, profundice en el comportamiento de los cinco
bancos con mayor cantidad promedio de clientes morosos.

### Decision 3. Calidad y granularidad

Valide la cantidad de registros esperados, extraidos, cargados
y transformados.

Los conteos coinciden en 28.866 registros.

La clave tecnica es id_fila. La clave natural esta compuesta
por tipo_entidad, codigo_entidad, fecha_corte, unicap, renglon
y desc_renglon.

No fue necesario eliminar registros duplicados ni modificar
los valores financieros originales.

### Decision 4. Construccion de la tabla de hechos

Construi fct_cartera conservando la granularidad de staging,
con nombres de columnas mas claros para facilitar el analisis.

### Decision 5. Seleccion del producto

Compare 32 categorias de productos crediticios.

Las tarjetas de credito ocuparon el primer lugar durante
los tres años analizados, con un promedio mensual de
625.637 clientes morosos reportados.

### Decision 6. Seleccion de entidades

Identifique los cinco bancos con mayor promedio mensual
de clientes morosos en tarjetas de credito:

- Banco de Bogota.
- BBVA Colombia.
- Bancolombia.
- Banco Falabella.
- Banco Davivienda.

La referencia sectorial incluye todos los bancos reportantes,
no solamente los cinco seleccionados.

### Decision 7. Validacion financiera

Compare el saldo vencido calculado por diferencia entre
cartera total y vigente con la suma de los tramos de mora.

Se identificaron 53 registros con diferencias iguales o
superiores a una unidad monetaria.

La diferencia absoluta acumulada fue de 106,09 unidades
monetarias y no altero las tasas anuales a cuatro decimales.

Decidi conservar los datos originales.

Las tasas se presentan como estimaciones mientras no se
confirme completamente la definicion oficial de los campos.

### Decision 8. Resultados principales

Entre 2023 y 2025, el promedio mensual de clientes morosos
en tarjetas de credito disminuyo aproximadamente un 34,9 %.

La tasa monetaria estimada del sector paso del 7,92 %
en 2023 al 6,01 % en 2025.

BBVA presento un comportamiento diferente al de los otros
cuatro bancos seleccionados, aumentando su promedio de
clientes morosos entre 2023 y 2025.

### Decision 9. Visualizacion

Se plantea construir un tablero en Power BI conectado a
BigQuery para presentar los indicadores, comparar entidades
y facilitar la interpretacion de los resultados.
