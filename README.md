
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

**Llave natural:** tipo_entidad, codigo_entidad, fecha_corte, unicap, renglon y desc_renglon.

**Periodo de análisis:** desde el 1 de enero de 2020.

**Validación de granularidad:**

- Filas del staging: 64.794.
- Llaves distintas: 64.794.
- Llaves con sus valores: 64.794.

La validación confirma que existe una fila por cada llave natural en los datos actuales, por lo que se conserva la totalidad de los registros.
### Definición del indicador

**Pregunta de análisis:** ¿Cómo se comporta la morosidad y la distribución de clientes por calificación de riesgo en la cartera de tarjetas de crédito de los bancos colombianos para cada fecha de corte?

**Indicador principal:** tasa de clientes con mora superior a 30 días en tarjetas de crédito por banco y mes.

**Fórmula:** número de clientes con mora superior a 30 días dividido entre el total de clientes calificados en A, B, C, D y E, multiplicado por 100.

**Filtros:**

- Tipo de entidad: establecimientos bancarios (tipo_entidad = 1).
- Producto: tarjetas de crédito (unicap = 2).
- Concepto: total tarjetas de crédito (renglon = 5).
- Fecha de corte: desde enero de 2020.

**Agrupación:** entidad financiera y fecha de corte.

**Registros esperados:** 1.606.

**Validación:** se identificaron 22 bancos, 81 fechas de corte, cero registros con clientes morosos superiores al total de clientes calificados y cero registros sin clientes calificados.

**Limitación:** la fuente no permite identificar directamente los clientes morosos dentro de cada calificación de riesgo. La distribución por calificación y la morosidad general se analizarán por separado.
### Regla H1

Se conserva un registro por llave natural mediante ROW_NUMBER(), priorizando la fecha de actualización más reciente y utilizando id_fila como criterio de desempate. La aplicación de esta regla no descartó registros, debido a que las 64.794 llaves son únicas.

### Controles del indicador

| Control | Esperado | Obtenido |
|---|---:|---:|
| Filas del staging | 64.794 | 64.794 |
| Llaves distintas | 64.794 | 64.794 |
| Filas después de H1 | 64.794 | 64.794 |
| Filas del indicador | 1.606 | 1.606 |

### Resultados del indicador

Fecha de corte: 30 de septiembre de 2026.

| Banco | Clientes calificados | Clientes morosos | Tasa de morosidad estimada |
|---|---:|---:|---:|
| Itaú | 49 | 20 | 40,82 % |
| Banco Pichincha | 649 | 114 | 17,57 % |
| Banco W | 12.276 | 1.809 | 14,74 % |
| Bancolombia | 1.849.380 | 91.299 | 4,94 % |
| Davivienda | 1.394.041 | 53.048 | 3,81 % |

Los resultados permiten observar que una mayor cantidad de clientes morosos no necesariamente representa una mayor tasa de morosidad, debido a las diferencias en el tamaño de la cartera de clientes de cada entidad.

La tasa se estima utilizando como denominador los clientes calificados en A, B, C, D y E, cuya equivalencia poblacional con los clientes reportados en mora queda pendiente de confirmar.

### Archivos SQL

- `sql/granularidad.sql`: validación de la llave natural.
- `sql/indicador_1.sql`: cálculo del indicador.
- `sql/controles_indicador.sql`: validación de los controles del indicador. 
## Mi hecho (S6)

### Construcción de la tabla de hechos

- Dataset: `mart`.
- Tabla: `mart.fct_cartera`.
- Origen: `staging.stg_rvii_eis8`.
- Granularidad: un registro consolidado de cartera por entidad financiera, fecha de corte, unidad y concepto reportado.
- Llave natural: `tipo_entidad`, `codigo_entidad`, `fecha_corte`, `unicap`, `renglon` y `desc_renglon`.

Se construyó una tabla de hechos que conserva las medidas de cartera, los saldos y las cantidades de clientes por calificación de riesgo. Se aplicó la regla H1, priorizando la fecha de actualización más reciente y utilizando el identificador de fila como criterio de desempate.

Se conservaron todos los productos financieros para permitir futuros análisis sin limitar la tabla al indicador de tarjetas de crédito.

### Controles de la tabla de hechos

| Control | Esperado | Obtenido |
|---|---:|---:|
| Filas del staging | 64794 | 64794 |
| Llaves naturales distintas | 64794 | 64794 |
| Filas de la tabla de hechos | 64794 | 64794 |
| Llaves con copias | 0 | 0 |
| Filas del indicador | 1606 | 1606 |

### Equivalencia del indicador

Se compararon los resultados del indicador calculado desde el staging y desde la tabla de hechos mediante EXCEPT DISTINCT en ambas direcciones.

| Control | Resultado |
|---|---:|
| Filas del indicador desde staging | 1606 |
| Filas del indicador desde el hecho | 1606 |
| Diferencias desde staging | 0 |
| Diferencias desde el hecho | 0 |

Los resultados confirman que la tabla de hechos conserva la información necesaria para reproducir el indicador sin diferencias.

### Archivos SQL

- `sql/fct_cartera.sql`: construcción de la tabla de hechos.
- `sql/indicador_1_desde_hecho.sql`: cálculo del indicador desde la tabla de hechos.

### Conclusión

La tabla de hechos permite consultar la información de manera más sencilla, sin repetir la preparación de los datos ni la regla H1 en cada consulta. Se conservaron los 64794 registros y se comprobó la equivalencia de los 1606 resultados del indicador de morosidad en tarjetas de crédito.