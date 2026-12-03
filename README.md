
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

Se creó la vista staging.stg_rvii_eis8 a partir de
bruto.rvii_eis8, conservando los datos originales
y aplicando las reglas de transformación mediante SQL.

### Cifras de control

| Control | Bruto | Staging | ¿Es lo esperado? |
|---|---:|---:|---|
| Filas | 64.794 | 64.794 | Sí, no se eliminaron registros. |
| Identificadores distintos | 64.794 | 64.794 | Sí, cada registro tiene un identificador único. |
| Errores de conversión a INTEGER | No aplica | 0 | Sí, no se generaron nulos nuevos. |
| Errores de conversión a NUMERIC | No aplica | 0 | Sí, la conversión fue correcta. |
| Errores de conversión a DATE | No aplica | 0 | Sí, la conversión fue correcta. |
| Errores de conversión a TIMESTAMP | No aplica | 0 | Sí, la conversión fue correcta. |
| Nombres de entidades distintos | 56 | 56 | Sí, se conserva la cantidad de nombres distintos. |

Los resultados muestran que las transformaciones
conservaron los 64.794 registros originales y no
generaron errores de conversión.

### Reglas de transformación

- T1: Renombrar socrata_id como id_fila.
- T2: Convertir códigos y cantidades a INTEGER.
- T3: Convertir saldos y campos de riesgo a NUMERIC.
- T4: Convertir la fecha de corte a DATE.
- T5: Convertir las fechas de Socrata a TIMESTAMP.
- T6: Eliminar espacios al inicio y al final de
  los campos de texto mediante TRIM.

Los tipos de los campos de riesgo quedan pendientes
de confirmar con el diccionario de datos.

### Archivos SQL

- sql/stg_rvii_eis8.sql: creación de la vista y
  transformación de los datos.
- sql/controles_stg.sql: validación de las cifras
  de control.

### Origen y transformación de las columnas

| Columna en el staging | Viene de (bruto) | Regla |
|---|---|---|
| id_fila | socrata_id | T1: renombrar identificador. |
| socrata_creado | socrata_creado | T5: convertir a TIMESTAMP. |
| socrata_actualizado | socrata_actualizado | T5: convertir a TIMESTAMP. |
| socrata_version | socrata_version | Se conserva como texto. |
| tipo_entidad | tipo_entidad | T2: convertir a INTEGER. |
| codigo_entidad | codigo_entidad | T2: convertir a INTEGER. |
| nombreentidad | nombreentidad | T6: eliminar espacios externos. |
| fecha_corte | fecha_corte | T4: convertir a DATE. |
| unicap | unicap | T2: convertir a INTEGER. |
| descrip_uc | descrip_uc | T6: eliminar espacios externos. |
| renglon | renglon | T2: convertir a INTEGER. |
| desc_renglon | desc_renglon | T6: eliminar espacios externos. |
| _1_saldo_de_la_cartera_a | _1_saldo_de_la_cartera_a | T3: convertir a NUMERIC. |
| _2_vigente | _2_vigente | T3: convertir a NUMERIC. |
| _3_vencida_1_2_meses | _3_vencida_1_2_meses | T3: convertir a NUMERIC. |
| _4_vencida_2_3_meses | _4_vencida_2_3_meses | T3: convertir a NUMERIC. |
| _5_vencida_1_3_meses | _5_vencida_1_3_meses | T3: convertir a NUMERIC. |
| _6_vencida_3_4_meses | _6_vencida_3_4_meses | T3: convertir a NUMERIC. |

## Mi consulta en 3 respuestas (S4)

Consulta: `sql/stg_rvii_eis8.sql`

**1. ¿Qué significa que los registros en bruto y staging coincidan y que todos sus identificadores sean únicos?**

Respuesta: Significa que durante el proceso de transformación no perdí ni agregué registros. Los 64.794 registros tenían identificadores únicos y solamente realicé cambios en los tipos de datos y limpieza de algunos campos de texto.

**2. ¿Por qué utilicé SAFE_CAST en lugar de CAST para convertir los tipos de datos?**

Respuesta: Utilicé SAFE_CAST porque me permite convertir los tipos de datos sin que la consulta falle cuando encuentra un valor incompatible. En caso de encontrar un dato incorrecto, devuelve un valor nulo. En mi consulta comprobé que no se presentaron errores de conversión.

**3. ¿Qué pasaría si en una próxima extracción llega un texto en la columna de número de clientes morosos?**

Respuesta: Si llega un texto en lugar de un número, SAFE_CAST lo convertiría en un valor nulo sin detener la consulta. Con los controles de calidad que realicé podría identificar ese error y revisar la información antes de utilizarla para calcular los indicadores.| _7_vencida_de_4_meses | _7_vencida_de_4_meses | T3: convertir a NUMERIC. |
| _8_vencida_3_6_meses | _8_vencida_3_6_meses | T3: convertir a NUMERIC. |
| _9_vencida_6_meses | _9_vencida_6_meses | T3: convertir a NUMERIC. |
| _10_vencida_1_4_meses | _10_vencida_1_4_meses | T3: convertir a NUMERIC. |
| _11_vencida_4_6_meses | _11_vencida_4_6_meses | T3: convertir a NUMERIC. |
| _12_vencida_6_12_meses | _12_vencida_6_12_meses | T3: convertir a NUMERIC. |
| _13_vencida_12_18_meses | _13_vencida_12_18_meses | T3: convertir a NUMERIC. |
| _14_vencida_12_meses | _14_vencida_12_meses | T3: convertir a NUMERIC. |
| _15_vencida_18_meses | _15_vencida_18_meses | T3: convertir a NUMERIC. |
| _16_n_mero_de_clientes_mora | _16_n_mero_de_clientes_mora | T2: convertir a INTEGER. |
| _17_calificaci_n_de_riesgo | _17_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _18_calificaci_n_de_riesgo | _18_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _19_calificaci_n_de_riesgo | _19_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _20_calificaci_n_de_riesgo | _20_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _21_calificaci_n_de_riesgo | _21_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _22_calificaci_n_de_riesgo | _22_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _23_calificaci_n_de_riesgo | _23_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _24_calificaci_n_de_riesgo | _24_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _25_calificaci_n_de_riesgo | _25_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| _26_calificaci_n_de_riesgo | _26_calificaci_n_de_riesgo | T3: convertir a NUMERIC. |
| archivo_origen | archivo_origen | Se conserva como texto para garantizar la trazabilidad. |
