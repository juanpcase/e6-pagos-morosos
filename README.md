
# Análisis de las categorías de mora

Equipo E__ · Análisis de Datos Intermedio · Estud-IA (Capa 2)

## Brief v1

| Campo | Respuesta |
|---|---|
| Usuario y decisión | **Usuarios:** Equipos de Riesgo de Crédito y Cartera (analistas o líderes de riesgo en entidades financieras o áreas de inteligencia de negocios) que monitorean cómo se distribuyen los clientes entre calificaciones A y E frente al resto del mercado; y Áreas de Estrategia, Producto o Banca (responsables de seguimiento competitivo) que contrastan el perfil de cartera de su entidad frente a pares del sector.<br>**Decisión:** Apoya el *benchmarking* o posicionamiento relativo para identificar qué entidades concentran mayor volumen o proporción de clientes en cada calificación (A a E) y cómo se ubica una entidad frente a las demás en un corte mensual. |
| Pregunta | ¿Qué entidad financiera presenta la mayor cantidad de clientes en cada categoría de calificación de riesgo (A a E) y cómo se comporta esta distribución frente a las demás entidades? |
| Fuente con API | https://www.datos.gov.co/resource/rvii-eis8.json |
| Qué representa una fila | El saldo mensual de cartera de un producto de crédito en una entidad financiera, con su altura de mora y su distribución por calificación de riesgo (número de clientes y saldo en A, B, C, D y E). |
| Campo que la identifica | `fecha_corte` + `tipo_entidad` + `codigo_entidad` + `unicap` + `renglon` |
| Cada cuánto se actualiza | Mensualmente |
| Dato a confirmar | Transformar los datos a su tipo correspondiente (la API entrega los números como texto). Confirmar que la combinación de campos que identifica la fila no se repite, y si la columna `renglon` incluye filas de subtotal. |
| Tres indicadores | 1. Cantidad de clientes por calificación de riesgo (A a E) en cada entidad. · 2. Participación de cada calificación dentro del total de clientes calificados de la entidad (%). · 3. de cartera por calificación de riesgo y participación de la cartera riesgosa (B a E) en el saldo total. |Saldo 
| Terminó bien si… | Hay una tabla con el número y el porcentaje de clientes en cada calificación (A a E) para cada entidad y mes, y los totales cuadran con la fuente (sin filas duplicadas). |
| No vamos a construir | No vamos a identificar qué factores influyen en la calificación de riesgo de los bancos. |

## Contrato de datos

- Una fila es: el saldo de cartera de un producto de crédito (`unicap` + `renglon`) en una entidad financiera (`tipo_entidad` + `codigo_entidad`) en un mes (`fecha_corte`), con su altura de mora, el número de clientes con mora mayor a 30 días y el número de clientes y el saldo en cada calificación de riesgo (A a E).
- La identifica: `fecha_corte` + `tipo_entidad` + `codigo_entidad` + `unicap` + `renglon`. Se incluye `tipo_entidad` porque el mismo código de entidad puede repetirse entre tipos de entidad (por ejemplo, un banco y una cooperativa financiera).
- Si llega una fila repetida: se conserva una sola (la última cargada) y se anota en la bitácora cuántas se descartaron.
- Si falta un campo: si falta un campo de identificación, la fila se descarta y se anota en la bitácora. Si falta un valor numérico, se deja vacío (no se reemplaza por 0) y la fila se excluye solo del indicador que use ese valor.

## Bitácora de decisiones

| Fecha | Decisión | Por qué |
|---|---|---|
| 2026-11-17 | Usar el dataset "Distribución de cartera por producto" de la Superintendencia Financiera (rvii-eis8). | Trae el número de clientes y el saldo en cada calificación de riesgo (A a E), la mora por altura y el número de clientes con mora mayor a 30 días, por entidad y producto, mensual desde 2015. |
| 2026-11-17 | Enfocar el proyecto en comparar la distribución de clientes por calificación de riesgo entre entidades, no en predecir ni en explicar las causas de la mora. | Los datos son agregados por entidad y producto; no hay datos de personas para estudiar perfiles ni causas. |
| 2026-11-17 | Usar el endpoint sin `?$limit=5`. | Con ese parámetro la API devuelve solo 5 filas. |
| 2026-11-17 | Medir los clientes por calificación (A a E), no "clientes morosos por calificación". | El dataset trae el número de clientes en cada calificación y, aparte, el total de clientes con mora mayor a 30 días; no cruza ambos datos. |
| 2026-11-24 | Filtrar los datos de la API a partir de 2020 (`fecha_corte` desde 2020). | Reduce el volumen de filas descargadas y procesadas frente a traer todo el histórico desde 2015, agilizando la limpieza y el análisis, mientras conserva una ventana amplia y reciente para comparar entidades. |

## Reglas del repositorio

- Es público: nada de datos personales, contraseñas, tokens ni llaves.
- Las credenciales van en un archivo `.env`, que Git ignora (ver `.gitignore`). `.env.example` muestra qué variables hacen falta, sin valores.
- Cada commit explica en su mensaje qué se decidió y por qué.

## Carga y staging

Se creó la vista `staging.stg_rvii_eis8` a partir de `bruto.rvii_eis8`, conservando los registros originales y aplicando las reglas de transformación mediante SQL.

### Cifras de control

| Control | Bruto | Staging | ¿Es lo esperado? |
|---|---:|---:|---|
| Filas | 64.794 | 64.794 | Sí |
| Identificadores distintos | 64.794 | 64.794 | Sí |
| Nulos originales en campos convertidos | 0 | No aplica | Sí |
| Textos vacíos en campos convertidos | 0 | No aplica | Sí |
| Errores de conversión a INTEGER | No aplica | 0 | Sí |
| Errores de conversión a NUMERIC | No aplica | 0 | Sí |
| Errores de conversión a DATE | No aplica | 0 | Sí |
| Errores de conversión a TIMESTAMP | No aplica | 0 | Sí |
| Nombres de entidades distintos | 56 | 56 | Sí |

Se evaluaron las 33 columnas que utilizan SAFE_CAST. No se encontraron valores nulos originales, textos vacíos ni errores de conversión. Se conservaron los 64.794 registros y los 56 nombres de entidades distintos.

### Reglas de transformación

- T1: Renombrar socrata_id como id_fila.
- T2: Convertir códigos y cantidades a INTEGER.
- T3: Convertir saldos y campos de riesgo a NUMERIC.
- T4: Convertir la fecha de corte a DATE.
- T5: Convertir las fechas de Socrata a TIMESTAMP.
- T6: Eliminar espacios al inicio y al final de los campos de texto mediante TRIM.

Los tipos de los campos de riesgo quedan pendientes de confirmar con el diccionario de datos.

### Archivos SQL

- `sql/stg_rvii_eis8.sql`: creación de la vista y transformación de los datos.
- `sql/controles_stg.sql`: validación de registros, identificadores, valores vacíos y errores de conversión.

### Origen y transformación de las columnas

| Columna en staging | Viene de (bruto) | Regla |
|---|---|---|
| id_fila | socrata_id | T1: renombrar identificador. |
| socrata_creado | socrata_creado | T5: TIMESTAMP. |
| socrata_actualizado | socrata_actualizado | T5: TIMESTAMP. |
| socrata_version | socrata_version | Se conserva. |
| tipo_entidad | tipo_entidad | T2: INTEGER. |
| codigo_entidad | codigo_entidad | T2: INTEGER. |
| nombreentidad | nombreentidad | T6: TRIM. |
| fecha_corte | fecha_corte | T4: DATE. |
| unicap | unicap | T2: INTEGER. |
| descrip_uc | descrip_uc | T6: TRIM. |
| renglon | renglon | T2: INTEGER. |
| desc_renglon | desc_renglon | T6: TRIM. |
| _1_saldo_de_la_cartera_a | _1_saldo_de_la_cartera_a | T3: NUMERIC. |
| _2_vigente | _2_vigente | T3: NUMERIC. |
| _3_vencida_1_2_meses | _3_vencida_1_2_meses | T3: NUMERIC. |
| _4_vencida_2_3_meses | _4_vencida_2_3_meses | T3: NUMERIC. |
| _5_vencida_1_3_meses | _5_vencida_1_3_meses | T3: NUMERIC. |
| _6_vencida_3_4_meses | _6_vencida_3_4_meses | T3: NUMERIC. |
| _7_vencida_de_4_meses | _7_vencida_de_4_meses | T3: NUMERIC. |
| _8_vencida_3_6_meses | _8_vencida_3_6_meses | T3: NUMERIC. |
| _9_vencida_6_meses | _9_vencida_6_meses | T3: NUMERIC. |
| _10_vencida_1_4_meses | _10_vencida_1_4_meses | T3: NUMERIC. |
| _11_vencida_4_6_meses | _11_vencida_4_6_meses | T3: NUMERIC. |
| _12_vencida_6_12_meses | _12_vencida_6_12_meses | T3: NUMERIC. |
| _13_vencida_12_18_meses | _13_vencida_12_18_meses | T3: NUMERIC. |
| _14_vencida_12_meses | _14_vencida_12_meses | T3: NUMERIC. |
| _15_vencida_18_meses | _15_vencida_18_meses | T3: NUMERIC. |
| _16_n_mero_de_clientes_mora | _16_n_mero_de_clientes_mora | T2: INTEGER. |
| _17_calificaci_n_de_riesgo | _17_calificaci_n_de_riesgo | T3: NUMERIC. |
| _18_calificaci_n_de_riesgo | _18_calificaci_n_de_riesgo | T3: NUMERIC. |
| _19_calificaci_n_de_riesgo | _19_calificaci_n_de_riesgo | T3: NUMERIC. |
| _20_calificaci_n_de_riesgo | _20_calificaci_n_de_riesgo | T3: NUMERIC. |
| _21_calificaci_n_de_riesgo | _21_calificaci_n_de_riesgo | T3: NUMERIC. |
| _22_calificaci_n_de_riesgo | _22_calificaci_n_de_riesgo | T3: NUMERIC. |
| _23_calificaci_n_de_riesgo | _23_calificaci_n_de_riesgo | T3: NUMERIC. |
| _24_calificaci_n_de_riesgo | _24_calificaci_n_de_riesgo | T3: NUMERIC. |
| _25_calificaci_n_de_riesgo | _25_calificaci_n_de_riesgo | T3: NUMERIC. |
| _26_calificaci_n_de_riesgo | _26_calificaci_n_de_riesgo | T3: NUMERIC. |
| archivo_origen | archivo_origen | Se conserva para garantizar la trazabilidad. |

## Mi consulta en 3 respuestas (S4)

Consulta: `sql/stg_rvii_eis8.sql`

**1. ¿Qué significa que los registros en bruto y staging coincidan y que todos sus identificadores sean únicos?**

Significa que durante el proceso de transformación no perdí ni agregué registros. Los 64.794 registros tenían identificadores únicos y solamente realicé cambios en los tipos de datos y limpieza de algunos campos de texto.

**2. ¿Por qué utilicé SAFE_CAST en lugar de CAST para convertir los tipos de datos?**

Utilicé SAFE_CAST porque me permite convertir los tipos de datos sin que la consulta falle cuando encuentra un valor incompatible. En ese caso devuelve un valor nulo. En mi consulta comprobé que no se presentaron errores de conversión.

**3. ¿Qué pasaría si en una próxima extracción llega un texto en la columna de número de clientes morosos?**

Si llega un texto que no representa un número, SAFE_CAST devuelve un valor nulo sin detener la consulta. Con los controles de calidad puedo diferenciar los valores que ya venían vacíos de aquellos que no se pudieron convertir y revisar la información antes de calcular los indicadores.

## Mi indicador (S6)

### Granularidad

Una fila del staging representa la información consolidada de cartera de una entidad financiera para una fecha de corte, una unidad de captura y un concepto específico del producto financiero.

**Llave natural:** `tipo_entidad`, `codigo_entidad`, `fecha_corte`, `unicap`, `renglon` y `desc_renglon`.

**Periodo de análisis:** enero de 2020 a septiembre de 2026.

**Validación de granularidad:**

- Filas del staging: 64.794.
- Llaves naturales distintas: 64.794.
- Llaves con sus valores: 64.794.

La validación confirma que existe una fila por cada llave natural, por lo que se conserva la totalidad de los registros.

### Definición del indicador

**Pregunta de análisis:** ¿Qué entidades bancarias colombianas presentan mayores tasas de morosidad y exposición al riesgo crediticio en sus productos de consumo y microcrédito, y cómo ha evolucionado su comportamiento frente a las demás entidades desde 2020?

**Objetivo:** analizar el comportamiento mensual de la morosidad bancaria, la distribución de clientes por calificación de riesgo y la participación de cada entidad frente al sector analizado.

**Indicador principal:** tasa estimada de clientes con mora superior a 30 días por entidad bancaria y fecha de corte.

### Alcance y filtros

- Tipo de entidad: establecimientos bancarios (`tipo_entidad = 1`).
- Productos financieros: unidades de captura del 1 al 8.
- Concepto: total reportado por producto (`renglon = 5`).
- Fecha de corte: desde el 1 de enero de 2020.

| Código | Producto financiero |
|---:|---|
| 1 | Crédito rotativo |
| 2 | Tarjetas de crédito |
| 3 | Libre inversión |
| 4 | Libranza de consumo |
| 5 | Crédito de vehículos |
| 6 | Otros créditos de consumo |
| 7 | Microcrédito hasta 25 SMMLV |
| 8 | Microcrédito superior a 25 SMMLV |

Se seleccionó el concepto total de cada producto para evitar sumar nuevamente sus desagregaciones.

**Población del análisis:**

- 28 entidades bancarias.
- 8 productos financieros.
- 81 fechas de corte mensuales.
- 11.782 registros seleccionados.
- 2.088 resultados consolidados.

**Granularidad del indicador:** una fila por entidad bancaria y fecha de corte.

### Indicadores y fórmulas

| Indicador | Fórmula |
|---|---|
| Clientes totales reportados | Clientes A + B + C + D + E |
| Clientes morosos | Clientes con mora superior a 30 días |
| Clientes sin mora superior a 30 días | Clientes totales - clientes morosos |
| Tasa de morosidad bancaria | (Morosos del banco / Clientes totales del banco) x 100 |
| Tasa de morosidad sectorial | (Total morosos del sector / Total clientes del sector) x 100 |
| Brecha de morosidad | Tasa bancaria - tasa sectorial |
| Participación de clientes en el sector | (Clientes del banco / Clientes del sector) x 100 |
| Participación de morosos en el sector | (Morosos del banco / Morosos del sector) x 100 |
| Participación por calificación de riesgo | (Clientes de la categoría / Clientes totales del banco) x 100 |
| Productos reportados | Cantidad de productos distintos reportados por banco y mes |
| Productos con clientes | Cantidad de productos reportados con clientes superiores a cero |
| Productos sin clientes | Productos reportados - productos con clientes |

La tasa sectorial se calcula mediante la división de los totales de clientes morosos y clientes calificados, evitando utilizar un promedio simple de las tasas individuales de los bancos.

La brecha de morosidad se expresa en puntos porcentuales y permite identificar si una entidad se encuentra por encima, por debajo o al mismo nivel de la referencia sectorial, considerando una precisión de dos decimales.

Se utiliza SAFE_DIVIDE para evitar errores cuando el denominador es cero.

### Regla H1

Se conserva un registro por llave natural mediante ROW_NUMBER(), priorizando la fecha de actualización más reciente y utilizando id_fila como criterio de desempate.

La aplicación de esta regla no descartó registros, debido a que las 64.794 llaves naturales son únicas.

### Controles del indicador

| Control | Esperado | Obtenido |
|---|---:|---:|
| Filas del staging | 64.794 | 64.794 |
| Llaves distintas | 64.794 | 64.794 |
| Filas después de H1 | 64.794 | 64.794 |
| Registros seleccionados | 11.782 | 11.782 |
| Registros con clientes | 11.699 | 11.699 |
| Registros sin clientes | 83 | 83 |
| Inconsistencias de morosidad | 0 | 0 |
| Registros con nulos | 0 | 0 |
| Registros negativos | 0 | 0 |
| Bancos distintos | 28 | 28 |
| Productos distintos | 8 | 8 |
| Meses distintos | 81 | 81 |
| Registros atípicos identificados | 1 | 1 |
| Registros sin atípico identificado | 11.781 | 11.781 |
| Filas del indicador | 2.088 | 2.088 |

Los 83 registros sin clientes corresponden a productos reportados con valores de clientes iguales a cero. Se conservaron porque hacen parte de la información original y no afectan el cálculo de la tasa ponderada de morosidad.

### Hallazgo de calidad de datos

Durante la validación de la evolución mensual de la morosidad sectorial, se identificó un incremento atípico en la cantidad de clientes reportados por Banco Finandina en abril de 2026.

El registro corresponde al producto de crédito de vehículos, específicamente a la cantidad de clientes clasificados en la categoría de riesgo D.

| Fecha de corte | Clientes categoría D |
|---|---:|
| 31/03/2026 | 3.428 |
| 30/04/2026 | 2.449.842 |
| 31/05/2026 | 3.329 |

**Identificador del registro:** `row-6ydg_3q5w_nhif`.

Se verificó que este valor se encuentra en la tabla bruto, por lo que no fue generado por las transformaciones del staging ni por la construcción de la tabla de hechos.

### Análisis de sensibilidad

Para determinar el impacto del registro atípico, se comparó la tasa sectorial original con un escenario alternativo que excluye únicamente dicho registro.

Fecha de corte: 30 de abril de 2026.

| Indicador | Original | Sin registro atípico |
|---|---:|---:|
| Registros | 148 | 147 |
| Clientes reportados | 20.330.080 | 17.839.068 |
| Clientes morosos | 1.129.353 | 1.125.882 |
| Tasa de morosidad | 5,56 % | 6,31 % |

La diferencia entre ambos escenarios es de 0,75 puntos porcentuales.

Se decidió conservar la información original e incorporar una alerta de calidad y tasas alternativas de morosidad bancaria y sectorial.

La exclusión del registro se utiliza únicamente como análisis de sensibilidad. No representa una corrección oficial del dato, ya que no se conoce su valor correcto.

### Resultados del indicador

Fecha de corte: 30 de septiembre de 2026.

Tasa de morosidad del sector analizado: 6,30 %.

| Banco | Clientes reportados | Clientes morosos | Tasa de morosidad | Brecha sectorial (pp) |
|---|---:|---:|---:|---:|
| Itaú | 57 | 21 | 36,84 % | 30,54 |
| Banco Agrario | 1.225.724 | 159.881 | 13,04 % | 6,75 |
| Mibanco | 201.198 | 21.253 | 10,56 % | 4,26 |
| Bancolombia | 3.184.897 | 207.971 | 6,53 % | 0,23 |
| Finandina | 117.739 | 6.462 | 5,49 % | -0,81 |
| Davivienda | 2.699.725 | 125.074 | 4,63 % | -1,67 |
| Banco de Occidente | 562.056 | 18.054 | 3,21 % | -3,09 |
| GNB Sudameris | 194.276 | 3.284 | 1,69 % | -4,61 |

Los resultados permiten identificar diferencias importantes entre la tasa de morosidad de cada entidad y su participación dentro del sector.

Por ejemplo, Itaú presenta una tasa de morosidad elevada, pero sobre una población reportada de solamente 57 clientes. Por su parte, Bancolombia presenta una tasa cercana a la referencia sectorial, aunque concentra el 18,57 % de los clientes morosos reportados en los productos analizados.

Esto demuestra la importancia de analizar tanto los porcentajes como las cantidades reportadas antes de establecer conclusiones sobre el comportamiento de una entidad.

### Limitaciones del análisis

- La información corresponde a reportes consolidados de las entidades bancarias y no a registros individuales de clientes.
- Un mismo cliente puede estar reportado en diferentes productos financieros, por lo que los totales no representan necesariamente clientes únicos.
- La fuente no permite identificar directamente los clientes morosos dentro de cada categoría de riesgo.
- La tasa de morosidad se estima utilizando como denominador los clientes calificados en A, B, C, D y E. La equivalencia poblacional entre el numerador y el denominador no ha sido confirmada de manera independiente.
- Las entidades bancarias pueden tener diferentes combinaciones de productos financieros, lo que debe considerarse al comparar sus tasas.
- La referencia sectorial corresponde exclusivamente a los ocho productos seleccionados y no a la totalidad del sistema financiero colombiano.
- Los valores sectoriales se repiten por entidad dentro de cada fecha de corte, por lo que no deben sumarse nuevamente al construir visualizaciones.
- Las alertas de calidad corresponden al registro atípico identificado y no garantizan la ausencia de otras anomalías.

### Archivos SQL

- `sql/granularidad.sql`: validación de la llave natural.
- `sql/indicador_1.sql`: cálculo de los indicadores desde staging.
- `sql/controles_indicador.sql`: validación de los controles del indicador.

## Mi hecho (S6)

### Construcción de la tabla de hechos

- Dataset: `mart`.
- Tabla: `mart.fct_cartera`.
- Origen: `staging.stg_rvii_eis8`.
- Granularidad: un registro consolidado de cartera por entidad financiera, fecha de corte, unidad de captura y concepto reportado.
- Llave natural: `tipo_entidad`, `codigo_entidad`, `fecha_corte`, `unicap`, `renglon` y `desc_renglon`.

Se construyó una tabla de hechos que conserva las medidas de cartera, los saldos y las cantidades de clientes por calificación de riesgo.

Se aplicó la regla H1, priorizando la fecha de actualización más reciente y utilizando el identificador de fila como criterio de desempate.

La tabla de hechos conserva todos los productos financieros disponibles en el staging, permitiendo realizar diferentes análisis sin limitar su estructura a los ocho productos seleccionados para este indicador.

### Controles de la tabla de hechos

| Control | Esperado | Obtenido |
|---|---:|---:|
| Filas del staging | 64.794 | 64.794 |
| Llaves naturales distintas | 64.794 | 64.794 |
| Filas de la tabla de hechos | 64.794 | 64.794 |
| Llaves con copias | 0 | 0 |
| Registros seleccionados para el indicador | 11.782 | 11.782 |
| Filas del indicador consolidado | 2.088 | 2.088 |

### Equivalencia del indicador

Se compararon los resultados del indicador calculado desde staging y desde la tabla de hechos mediante EXCEPT DISTINCT en ambas direcciones.

| Control | Resultado |
|---|---:|
| Filas del indicador desde staging | 2.088 |
| Filas del indicador desde el hecho | 2.088 |
| Diferencias desde staging | 0 |
| Diferencias desde el hecho | 0 |

Los resultados confirman que la tabla de hechos conserva la información necesaria para reproducir los indicadores sin diferencias.

### Archivos SQL

- `sql/fct_cartera.sql`: construcción de la tabla de hechos.
- `sql/indicador_1_desde_hecho.sql`: cálculo de los indicadores desde la tabla de hechos.

### Conclusión

La construcción de la tabla de hechos permite consultar la información de manera más sencilla, sin repetir la preparación de los datos ni la regla H1 en cada consulta.

Se conservaron los 64.794 registros originales del staging y se comprobó la equivalencia de los 2.088 resultados del indicador.

El análisis permite comparar el comportamiento mensual de la morosidad bancaria, identificar la concentración de clientes morosos, evaluar la distribución por calificación de riesgo y detectar situaciones que pueden afectar la interpretación de los resultados.

## Mi consulta en 3 respuestas (S6)

**Consulta:** `sql/indicador_1.sql`

**1. ¿Por qué el staging contiene 64.794 registros, pero mi indicador solamente devuelve 2.088?**

Porque el staging contiene información de diferentes entidades y productos financieros. Para mi análisis seleccioné únicamente establecimientos bancarios y ocho productos de consumo y microcrédito. Con estos filtros obtuve 11.782 registros, que posteriormente agrupé por entidad bancaria y fecha de corte, generando 2.088 resultados.

**2. ¿Por qué utilicé la regla H1 y qué podría pasar con mi indicador si no la aplicara?**

Utilicé esta regla para garantizar que exista un solo registro por llave natural. Aunque actualmente no se identificaron llaves duplicadas, considero importante mantener esta validación para evitar que futuras actualizaciones generen registros repetidos y alteren las cantidades de clientes o las tasas de morosidad.

**3. ¿Qué información sobre los clientes morosos no puedo conocer a partir de mi indicador?**

No puedo identificar individualmente a los clientes morosos ni determinar cuántos pertenecen a cada categoría de riesgo. La fuente contiene información consolidada por entidad y producto financiero, por lo que puedo analizar la morosidad general y la distribución por calificación de riesgo, pero no establecer un cruce directo entre ambas variables.
