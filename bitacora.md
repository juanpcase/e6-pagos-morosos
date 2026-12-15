# Bitácora de decisiones

## Antecedentes: versión anterior del análisis (Sesión 6)

Estas decisiones corresponden a una versión anterior del análisis,
que usaba los datos desde 2020 (64.794 registros). Se conservan como
registro histórico; fueron reemplazadas por las decisiones del 10 de
diciembre de 2026.

- **Sesión 6 | Tabla de hechos.** Se decidió construir `fct_cartera`
  con la regla H1 (una fila por clave natural) y conservando todos
  los productos financieros. Evidencia: 64.794 filas, 64.794 claves
  distintas y ninguna clave repetida.
- **Sesión 6 | Ampliación del análisis.** Se decidió ampliar el
  análisis a ocho productos de consumo y microcrédito, con una
  referencia sectorial ponderada y un análisis de sensibilidad.
  Evidencia: 28 bancos, 81 fechas de corte y 11.782 registros
  seleccionados. Se identificó un registro atípico de Banco Finandina
  que modificaba la tasa sectorial de abril de 2026 del 5,56 % al
  6,31 % al excluirlo.

## Actualización del proyecto - 10 de diciembre de 2026

### Decisión 1. Delimitación del periodo

Se decidió trabajar con los años completos 2023, 2024 y 2025, para
facilitar la comparación anual y evitar periodos incompletos.

La extracción definitiva contiene 28.866 registros y 36 fechas de
corte mensuales.

### Decisión 2. Enfoque de investigación

Se decidió identificar primero el producto crediticio con mayor
cantidad promedio de clientes morosos en el sector bancario
colombiano, sin seleccionar previamente un producto.

Posteriormente, se profundizó en el comportamiento de los cinco
bancos con mayor cantidad promedio de clientes morosos.

### Decisión 3. Calidad y granularidad

Se validó la cantidad de registros esperados, extraídos, cargados y
transformados. Los conteos coinciden en 28.866 registros.

La clave técnica es `id_fila`. La clave natural está compuesta por
`tipo_entidad`, `codigo_entidad`, `fecha_corte`, `unicap`, `renglon`
y `desc_renglon`.

No fue necesario eliminar registros duplicados ni modificar los
valores financieros originales.

### Decisión 4. Construcción de la tabla de hechos

Se construyó `fct_cartera` conservando la granularidad de staging,
con nombres de columnas más claros para facilitar el análisis.

### Decisión 5. Selección del producto

Se compararon 32 categorías de productos crediticios.

Las tarjetas de crédito ocuparon el primer lugar durante los tres
años analizados, con un promedio mensual de 625.637 clientes morosos.

### Decisión 6. Selección de entidades

Se identificaron los cinco bancos con mayor promedio mensual de
clientes morosos en tarjetas de crédito:

- Banco de Bogotá.
- BBVA Colombia.
- Bancolombia.
- Banco Falabella.
- Banco Davivienda.

La referencia del sector bancario incluye todos los bancos que
reportan tarjetas, no solamente los cinco seleccionados.

### Decisión 7. Validación financiera

Se comparó la cartera vencida calculada por diferencia entre cartera
total y vigente con la suma de los tramos de mora.

Se identificaron 53 registros con diferencias iguales o superiores a
un peso. La diferencia absoluta acumulada fue de 106,09 pesos y no
alteró las tasas anuales a cuatro decimales.

Se decidió conservar los datos originales.

Las tasas se presentan como estimaciones, porque la fuente no cruza
los clientes en mora con los clientes calificados de A a E.

### Decisión 8. Resultados principales

Entre 2023 y 2025, el promedio mensual de clientes morosos en
tarjetas de crédito disminuyó aproximadamente un 34,9 %.

La tasa monetaria estimada del sector bancario pasó del 7,92 % en
2023 al 6,01 % en 2025.

BBVA presentó un comportamiento diferente al de los otros cuatro
bancos seleccionados, al aumentar su promedio de clientes morosos
entre 2023 y 2025.

### Decisión 9. Visualización

Se planteó construir un tablero en Power BI conectado a BigQuery para
presentar los indicadores. El tablero no se realizó en esta versión
del proyecto, por lo que Power BI no figura entre las herramientas
utilizadas.

## Actualización del proyecto - 14 de diciembre de 2026

### Decisión 10. Cambio de alcance

Se reemplazó el enfoque inicial del equipo (distribución de clientes
por calificación de riesgo A a E, desde 2020) por el análisis de
morosidad por producto en los bancos (`tipo_entidad = 1`, renglón
TOTAL) entre 2023 y 2025, con foco en tarjetas de crédito. Motivo:
responder qué producto concentra más clientes morosos y comparar a
los bancos en años completos.

### Decisión 11. Usuario del análisis

Se eligió como usuario al equipo de riesgo de crédito de BBVA
Colombia, y la pregunta de investigación se ajustó para comparar su
morosidad con la del resto del sector bancario. Las recomendaciones
se dirigen a ese usuario. Motivo: el profesor pidió escoger un solo
usuario y una sola recomendación.

### Decisión 12. Clave natural

Se comprobó que `desc_renglon` es necesaria en la clave natural. Sin
ella aparecen 244 combinaciones repetidas en compañías de
financiamiento, cuyos renglones 10 y 15 de tarjetas tienen dos
descripciones distintas. Con las seis columnas no hay duplicados.
Estos casos no afectan el análisis, que usa solo bancos y el renglón
TOTAL.

### Decisión 13. Señal de castigos de cartera

Como la fuente no informa los castigos, se construyó una señal
indirecta (`sql/analisis_senal_castigos.sql`) para Banco de Bogotá y Banco
Falabella. Se encontró un patrón compatible con un castigo en Banco
de Bogotá entre octubre y diciembre de 2023; en Falabella no se
observó un mes con esa señal. La señal no confirma castigos.
