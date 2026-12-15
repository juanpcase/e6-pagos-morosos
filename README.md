# Morosidad en tarjetas de crédito: BBVA frente al sector bancario colombiano (2023-2025)

Equipo E6 | Estud-IA | Análisis de Datos Intermedio

- **Para quién:** el equipo de riesgo de crédito de BBVA Colombia.
- **Pregunta:** ¿cuál es el producto de crédito con más clientes morosos en los bancos colombianos entre 2023 y 2025, y cómo se compara la morosidad de BBVA en ese producto con la del resto del sector bancario?
- **Datos:** «Distribución de cartera por producto» de la Superintendencia Financiera (`rvii-eis8`), 28.866 filas de enero de 2023 a diciembre de 2025.
- **Hallazgo:** las tarjetas de crédito son el producto con más clientes morosos (625.637 al mes en promedio); en 2025, BBVA tuvo el 30,03 % de la cartera vencida en tarjetas de los bancos con solo el 13,05 % del mercado.
- **Límite:** las tasas de clientes son estimadas y los datos no informan castigos de cartera ni causas de la mora.

## 1. El problema

**Usuario y decisión.** El equipo de riesgo de crédito de BBVA Colombia
decide, con un seguimiento mensual, si debe revisar su política de
crédito en el producto con más clientes morosos del sector bancario,
según cómo se compara su morosidad con la de los demás bancos.

**Pregunta.** ¿Cuál es el producto de crédito con más clientes morosos
en los bancos colombianos (tipo_entidad = 1, renglón TOTAL) entre
enero de 2023 y diciembre de 2025, y cómo se compara la morosidad de
BBVA en ese producto con la del resto del sector bancario?

**Con el indicador se quiere mostrar** si la morosidad de BBVA en ese
producto es mayor o menor que la que corresponde a su tamaño dentro
del sector bancario.

**Terminó bien si…** hay un ranking de productos por promedio mensual
de clientes morosos y una comparación de BBVA con el sector bancario
por año, y las cifras cuadran con la fuente: 28.866 registros en
todas las capas y ninguna clave repetida.

**No se va a construir:** un modelo predictivo, un análisis de causas
de la mora ni un análisis de clientes individuales. Tampoco se
analizan entidades distintas a los bancos.

## 2. La fuente

- **Conjunto de datos:** «Distribución de cartera por producto», Superintendencia Financiera de Colombia.
- **Ficha:** https://www.datos.gov.co/d/rvii-eis8
- **API:** https://www.datos.gov.co/resource/rvii-eis8.json
- **Filtro:** `$where=(fecha_corte >= '2023-01-01T00:00:00' AND fecha_corte < '2026-01-01T00:00:00')`
- **Qué es una fila:** la cartera de una entidad financiera en un producto de crédito en un mes: el total del producto (renglón 5) o, en algunos productos, una parte de su desglose.
- **Llave:** `tipo_entidad` + `codigo_entidad` + `fecha_corte` + `unicap` + `renglon` + `desc_renglon`.
- **Actualización:** mensual. Como el filtro cubre años cerrados, un mes nuevo publicado por la fuente no cambia la cifra; si la Superintendencia corrige un mes ya publicado, la cifra esperada de la API cambia y el control de conteo lo muestra.
- **Cifra de control:** esperadas 28.866 = traídas 28.866, con 28.866 identificadores únicos en 29 páginas (corrida completa del 10 de diciembre de 2026 a las 08:57, `conteos.csv`).

**Rareza vista en los datos.** En cuatro compañías de financiamiento
(Tuya, Coltefinanciera, Financiera Juriscoop y Nu), los renglones 10 y
15 de tarjetas de crédito aparecen dos veces en el mismo mes con
descripciones distintas (por ejemplo, «TARJETA DE CRÉDITO INGRESO HASTA
2 SMMLV» y «TARJ. DE CREDITO HASTA 2 SMMLV»): una fila trae los saldos
y la otra el número de clientes en mora. Por eso la llave necesita
`desc_renglon`. No afecta el análisis, que usa solo bancos y el
renglón TOTAL.

## 3. Cómo repetirlo

**Entrada.** Copiar `.env.example` como `.env`. El archivo ya trae la
URL de la API y el filtro 2023-2025; `SOCRATA_APP_TOKEN` es opcional.

**Entorno.** Google Cloud Shell con Python 3 (sin librerías extra) y
BigQuery. Los archivos SQL usan el proyecto `estudia-datos-515116`;
quien lo repita en otro proyecto debe reemplazar ese nombre.

**Orden de los comandos.**

```bash
cp .env.example .env
python3 extraer.py                 # API -> data/raw y una fila en conteos.csv
python3 preparar_carga.py          # data/raw -> data/bq (NDJSON y esquema)
bq mk --dataset --location=US bruto
bq mk --dataset --location=US staging
bq mk --dataset --location=US mart
bq load --replace --source_format=NEWLINE_DELIMITED_JSON \
  bruto.rvii_eis8 data/bq/rvii-eis8.ndjson data/bq/rvii-eis8_esquema.json
for f in stg_rvii_eis8 controles_stg fct_cartera granularidad \
         dim_entidad controles_mart \
         vw_productos_mensual \
         indicador_1_ranking_productos \
         indicador_1_ranking_productos_por_anio \
         indicador_2_top5_bancos_tarjetas \
         indicador_2_top5_bancos_desde_mart \
         vw_tarjetas_mensual_indicador_3 \
         indicador_4_sector_bancario_anual \
         indicador_5_evolucion_top5 \
         controles_indicador indicador_6_cartera_anual_tarjetas \
         hallazgo_1 hallazgo_2 analisis_senal_castigos; do
  bq query --use_legacy_sql=false < sql/$f.sql
done
```

**Qué debería salir.**

| Paso | Resultado esperado |
|---|---|
| `extraer.py` | «Esperadas según la API: 28.866» y «COMPLETA»; una fila `completa` en `conteos.csv` |
| `bq load` y `SELECT COUNT(*) FROM bruto.rvii_eis8` | 28.866 |
| `stg_rvii_eis8` y `fct_cartera` | 28.866 filas cada una, 28.866 `id_fila` distintos |
| `granularidad.sql` | Ninguna clave natural repetida |
| `dim_entidad.sql` y `controles_mart.sql` | 53 entidades (30 bancos); 28.866 filas y 94.830.926 clientes morosos antes y después del JOIN |
| `indicador_2_top5_bancos_desde_mart.sql` | El mismo top 5 de `indicador_2_top5_bancos_tarjetas.sql`: 101.850 · 96.245 · 93.105 · 75.514 · 58.054 |
| `vw_tarjetas_mensual_indicador_3.sql` (vista `vw_tarjetas_mensual`) | 754 filas: 22 bancos y 36 meses |
| `hallazgo_1.sql` | Tarjetas de crédito 625.637; libre inversión 451.094; diferencia 38,7 % |
| `hallazgo_2.sql` | BBVA: 13,05 % del mercado, 30,03 % de la cartera vencida, +24,6 % de morosos |
| `controles_indicador.sql` | Tasa monetaria igual por ambos métodos: 7,9217 %, 8,2635 % y 6,0102 % |

## 4. La cadena

API → `extraer.py` → bruto (`data/raw`) → `preparar_carga.py` →
BigQuery `bruto` → staging → tabla de hechos → vista de tarjetas →
indicadores y hallazgos.

| Capa | Archivo | Filas |
|---|---|---:|
| API `rvii-eis8` con el filtro 2023-2025 | `extraer.py`, `conteos.csv` | 28.866 |
| `bruto.rvii_eis8` (todo texto) | `preparar_carga.py`, `bq load` | 28.866 |
| `staging.stg_rvii_eis8` (vista con tipos) | `sql/stg_rvii_eis8.sql` | 28.866 |
| `mart.fct_cartera` (tabla de hechos) | `sql/fct_cartera.sql` | 28.866 |
| `mart.dim_entidad` (dimensión: una fila por entidad) | `sql/dim_entidad.sql` | 53 |
| `mart.vw_tarjetas_mensual` (bancos, tarjetas, renglón TOTAL; una fila por banco y mes) | `sql/vw_tarjetas_mensual_indicador_3.sql` | 754 |
| Indicadores y hallazgos | `sql/indicador_1_ranking_productos.sql` a `sql/indicador_6_cartera_anual_tarjetas.sql`, `sql/hallazgo_1.sql`, `sql/hallazgo_2.sql` | — |

**Reglas, con su cifra.** Ninguna regla quita filas: 28.866 antes y
28.866 después en el staging y en el hecho. Ejemplo con la fila de
Bancolombia, tarjetas de crédito, renglón TOTAL, diciembre de 2025:

| Regla | Qué hace | Antes (texto de la API) | Después |
|---|---|---|---|
| T1 | Renombra el identificador de la API | `:id` | `id_fila` |
| T2 | Convierte códigos y cantidades a entero | `"7"`, `"65219"` | `7`, `65219` |
| T3 | Convierte saldos a número | `"9258020411083.07"` | `9258020411083.07` |
| T4 | Convierte la fecha de corte a fecha | `"2025-12-31T00:00:00.000"` | `2025-12-31` |
| T5 | Convierte las fechas de la API a fecha y hora | `:created_at`, `:updated_at` | `socrata_creado`, `socrata_actualizado` |
| T6 | Quita espacios sobrantes en los textos | `nombreentidad`, `descrip_uc`, `desc_renglon` | mismo texto sin espacios al inicio o al final |
| H1 | Una fila por clave natural en el hecho | 28.866 filas | 28.866 filas, 0 claves repetidas |
| Filtro | Solo bancos y renglón TOTAL, para no contar dos veces el desglose | Bancolombia: 65.219 = 33.685 + 31.534 | se usa solo el 65.219 |

**Diccionario del hecho** (solo las columnas que usan los indicadores):

| Columna | Tipo | Unidad | Qué es |
|---|---|---|---|
| `fecha_corte` | DATE | mes | Último día del mes reportado |
| `tipo_entidad` | INT64 | código | 1 = bancos |
| `codigo_entidad`, `nombreentidad` | INT64, STRING | código, texto | Banco |
| `unicap`, `descrip_uc` | INT64, STRING | código, texto | Producto (2 = tarjetas de crédito) |
| `renglon` | INT64 | código | Concepto (5 = TOTAL del producto) |
| `clientes_morosos` | INT64 | clientes | Clientes con mora mayor a 30 días |
| `clientes_a` a `clientes_e` | NUMERIC | clientes | Clientes en cada calificación de riesgo |
| `saldo_cartera` | NUMERIC | pesos | Cartera total |
| `saldo_vigente` | NUMERIC | pesos | Cartera al día |
| `_9_vencida_6_meses` | NUMERIC | pesos | Cartera con mora mayor a 6 meses |
| `saldo_e` | NUMERIC | pesos | Saldo en calificación E |

## 5. Calidad

| Dimensión | Control | Esperado | De dónde sale el esperado | Resultado |
|---|---|---:|---|---|
| Completitud | Filas del hecho sin fecha, entidad, clientes morosos o cartera | 0 | Toda fila reportada tiene fecha, entidad y saldo | 0 · OK |
| Completitud | Meses por año en el hecho | 12 | Decisión de usar años completos (bitácora, decisión 1) | 12, 12 y 12 · OK |
| Unicidad | Claves naturales repetidas en el hecho (`granularidad.sql`) | 0 | Regla H1: una fila por clave | 0 · OK |
| Consistencia | Filas: traídas, bruto, staging y hecho | 28.866 | `conteos.csv` (esperadas de la API) | 28.866 en todas · OK |
| Consistencia | Tasa monetaria por diferencia (total − vigente) frente a la suma de tramos (`controles_indicador.sql`) | Iguales | Son dos formas de medir lo mismo | Iguales a cuatro decimales · OK |
| Consistencia | Filas y suma de clientes morosos antes y después de unir el hecho con `dim_entidad` (`controles_mart.sql`) | Iguales | Un JOIN N:1 con clave única no agrega ni quita filas | 28.866 = 28.866 y 94.830.926 = 94.830.926 · OK |
| Unicidad | Claves repetidas en `dim_entidad` y filas del hecho sin entidad (`controles_mart.sql`) | 0 | Una fila por entidad; todas las entidades salen del mismo staging | 0 y 0 · OK |
| Validez | Valores que no se pudieron convertir a su tipo (`controles_stg.sql`) | 0 | La API entrega números y fechas como texto válido | 0 · OK |
| Validez | Meses con más morosos que clientes calificados, cartera ≤ 0 o cartera vencida negativa (`controles_indicador.sql`) | 0 | Una parte no puede superar el total ni ser negativa | 0 · OK |

**El control que se vio fallar.** Con la llave de cinco columnas
(sin `desc_renglon`), el control de unicidad dio 244 combinaciones
repetidas (488 filas), por la rareza descrita en la sección 2. No se
ajustó el esperado: se corrigió la llave, que con seis columnas da 0.

**Límites de calidad conocidos.**
- La cartera vencida se calculó de dos formas: cartera total menos vigente, y suma de los tramos de mora. En 53 de los 754 registros mensuales de tarjetas, las dos formas difieren en un peso o más, con 106,09 pesos en total frente a una cartera vencida de billones de pesos. Son diferencias de redondeo de la fuente: no cambian las tasas a cuatro decimales y se conservaron los valores originales.
- Las tasas de clientes son estimadas: la fuente no cruza los clientes en mora con los clientes calificados de A a E.
- Los datos no informan los castigos de cartera.

## 6. Conclusión
**Población y periodo.** Bancos colombianos (tipo_entidad = 1),
renglón TOTAL (renglon = 5), entre enero de 2023 y diciembre de 2025.
El análisis de tarjetas de crédito incluye 21 bancos en 2023, 21 en
2024 y 22 en 2025.

**Hallazgo 1. Las tarjetas de crédito son el producto con más
clientes morosos** (`sql/hallazgo_1.sql`): un promedio mensual de
625.637 clientes morosos, 38,7 % más que libre inversión, y el
primer lugar en los tres años.

**Hallazgo 2. BBVA concentra una cartera vencida mayor a su tamaño**
(`sql/hallazgo_2.sql`): en 2025 tuvo el 30,03 % de la cartera
vencida en tarjetas del sector bancario con solo el 13,05 % de la
cartera total. Es el único de los cinco bancos con más morosos cuyos
clientes morosos aumentaron entre 2023 y 2025 (+24,6 %).

**Contexto de los demás bancos.** Los otros cuatro bancos del top 5
redujeron sus clientes morosos: Bancolombia y Davivienda lo hicieron
mientras su cartera se mantuvo o creció, Falabella mientras su
cartera se reducía, y Banco de Bogotá, a pesar de su caída, mantiene
una tasa de clientes morosos superior a la del sector bancario. Esto
muestra que el desempeño de un banco no debe evaluarse solo por el
número de morosos, sino también por su tamaño y la calidad de su
cartera.

**Cuánto confiar.** Los indicadores son conteos (clientes morosos) y
proporciones (participaciones y tasas) calculados sobre el total
reportado por los bancos, no sobre una muestra, por lo que no
dependen del azar. La confianza se apoya en los controles de la
sección 5: las cifras cuadran en todas las capas (28.866 registros),
no hay claves repetidas y los dos métodos de cálculo de la cartera
vencida coinciden. Las tasas de clientes son estimadas, porque la
fuente no cruza los clientes en mora con los clientes calificados.

**Lo que no dicen los datos.** No informan los castigos de cartera,
por lo que una caída de morosos puede no reflejar una mejor cobranza.
Tampoco explican las causas de la mora, no permiten analizar
clientes individuales ni cosechas, y no incluyen entidades distintas
a los bancos.

**Recomendación.** Para el equipo de riesgo de crédito de BBVA,
revisar la política de otorgamiento de tarjetas de crédito (criterios
de aprobación, asignación de cupos y segmentos donde se concentra el
deterioro) y hacer seguimiento mensual a la diferencia entre su
participación en la cartera vencida y su participación de mercado,
porque en 2025 BBVA tuvo el 30,03 % de la cartera vencida en tarjetas
de los bancos con el 13,05 % del mercado, su tasa monetaria estimada
(13,82 %) duplicó la del sector bancario (6,01 %) y sus clientes
morosos aumentaron 24,6 % entre 2023 y 2025, mientras los del sector
bancario bajaron 34,9 %. Antes de decidir, falta verificar:

1. **Crecimiento de la cartera.** La cartera promedio de tarjetas de
   BBVA pasó de 3,70 a 4,52 billones de pesos entre 2023 y 2025;
   parte del aumento de morosos puede venir de ese crecimiento. Hace
   falta un análisis por cosechas (fecha de otorgamiento), que la
   fuente no trae.
2. **Tasas estimadas.** La tasa de clientes es una aproximación.
3. **Castigos de cartera.** La caída de morosos de Banco de Bogotá y
   Falabella puede deberse en parte a castigos (ver «Efecto de los
   castigos de cartera» en el anexo), no solo a una mejor cobranza.
   Antes de tomar a otros bancos como referencia, BBVA debería revisar
   el reporte de castigos de la Superintendencia Financiera.

## 7. Qué sigue

**Mejora siguiente.** Cruzar estos resultados con el reporte de
castigos de la Superintendencia Financiera para confirmar si la caída
de morosos de Banco de Bogotá y Falabella viene de castigos, y repetir
la comparación de BBVA descontando ese efecto.

**Lo que no se alcanzó.**
- El tablero en Power BI planteado en la bitácora (decisión 9).
- El análisis por cosechas, que requiere datos que la fuente no publica.
- Comparar la estrategia de BBVA con la de Bancolombia y Davivienda, que redujeron su morosidad mientras su cartera se mantuvo o creció.

**Lo simulado.** En `conteos.csv`, la corrida del 19 de noviembre de
2026 a las 12:08 quedó incompleta a propósito (88.655 de 89.655
filas), para probar que `extraer.py` no guarda una extracción a
medias. Las corridas con estado `error` del 24 de noviembre se deben
a un filtro mal escrito y quedan como historial.

## Datos y permisos

Los datos son públicos y agregados por entidad, producto y mes: no
contienen datos personales. El archivo `.env` y la carpeta `data/` no
se suben al repositorio (ver `.gitignore`); `.env.example` muestra las
variables sin secretos.

# Anexo: el camino del curso

Lo que se construyó en cada sesión, en el orden del curso. Las decisiones están en `bitacora.md`.

### Brief (Sesión 2)

#### Contexto

La morosidad crediticia es un factor importante para las entidades
bancarias, ya que influye en la recuperación de cartera, la gestión
del riesgo y las decisiones de crecimiento comercial.

Esta investigación busca identificar los productos crediticios
con mayor cantidad de clientes morosos en los bancos colombianos y
comparar la morosidad de BBVA en ese producto con la de los demás
bancos. No incluye otras
entidades financieras, como compañías de financiamiento o
cooperativas.

#### Usuario y decisión

**Usuario:** el equipo de riesgo de crédito de BBVA Colombia,
responsable de las políticas de otorgamiento, cupos y cobranza de
sus productos de crédito.

**Decisión que apoya:** si BBVA debe revisar su política de crédito
en el producto con más clientes morosos del sector bancario, según
cómo se compara su morosidad con la de los demás bancos.

#### Pregunta de investigación

¿Cuál es el producto de crédito con más clientes morosos en los
bancos colombianos entre 2023 y 2025, y cómo se compara la morosidad
de BBVA en ese producto con la del resto del sector bancario?

#### Objetivo general

Identificar el producto crediticio con mayor cantidad promedio
mensual de clientes morosos en el sector bancario colombiano
(`tipo_entidad = 1`, renglón TOTAL) entre enero de 2023 y
diciembre de 2025, a partir de los datos de la Superintendencia
Financiera (rvii-eis8) procesados en BigQuery, y comparar la
morosidad de BBVA en ese producto con la del resto del sector
bancario, generando información de valor para que su equipo de
riesgo de crédito tome decisiones sobre su política de crédito.

#### Objetivos específicos

| # | Objetivo | Medible (indicador) | Alcanzable | Relevante | Plazo |
|---|---|---|---|---|---|
| 1 | Identificar el producto crediticio con mayor promedio mensual de clientes morosos entre las 32 categorías reportadas por los bancos. | Ranking de productos por promedio mensual de clientes morosos, total y por año (indicador 1). | Los clientes morosos por producto vienen en la fuente y la tabla `fct_cartera` está validada. | Define el producto en el que se enfoca el resto del análisis. | Periodo 2023-2025 |
| 2 | Identificar los cinco bancos con mayor promedio mensual de clientes morosos en el producto seleccionado. | Top 5 de bancos y su participación en el total de clientes morosos del sector bancario (indicador 2). | Se aplica el mismo filtro del objetivo 1 al producto seleccionado. | Delimita los bancos de referencia con los que se compara a BBVA. | Periodo 2023-2025 |
| 3 | Comparar las tasas de morosidad y la cartera vencida de BBVA y de los cinco bancos con más clientes morosos frente al sector bancario. | Tasa estimada de clientes morosos (indicador 2), tasa monetaria estimada y cartera vencida (indicador 3), por banco y por año. | Los saldos de cartera total, vigente y por tramos de mora vienen en la fuente. | Evita juzgar a un banco solo por la cantidad de morosos y permite ver su proporción de morosidad. | Anual, 2023-2025 |
| 4 | Analizar la participación de mercado y la evolución de BBVA frente a los cinco bancos con más clientes morosos. | Participación de mercado y participación en la cartera vencida (indicador 4); variación anual de clientes morosos y posición frente a todos los bancos (indicador 5). | Se calcula con una vista mensual por banco del producto seleccionado. | Muestra si un banco concentra más cartera vencida que su tamaño en el mercado y cómo cambia su posición en el tiempo. | Anual, 2023-2025 |
| 5 | Generar recomendaciones para BBVA a partir de los resultados obtenidos. | Recomendaciones sustentadas en los indicadores 1 a 6 (sección Conclusión). | Se apoyan en resultados ya calculados y controlados. | Convierte el análisis en información útil para la decisión del usuario. | Al cierre del análisis |

#### Criterios de éxito

Obtener información confiable, garantizar la calidad de los datos
y construir indicadores que permitan responder la pregunta de
investigación y apoyar la toma de decisiones.

El proyecto se enfoca en el análisis descriptivo y comparativo,
sin desarrollar modelos predictivos ni analizar clientes individuales.

### Contrato de datos (Sesión 2)

- Fuente: Portal de Datos Abiertos de Colombia.
- API: https://www.datos.gov.co/resource/rvii-eis8.json
- Periodo: enero de 2023 a diciembre de 2025.
- Frecuencia: mensual.
- Formato: JSON.
- Registros: 28.866.

### Extracción (Sesión 3)

La extracción se hizo con `extraer.py`, que trae la API página por
página, compara las filas traídas con las esperadas y solo guarda el
bruto si la corrida está completa. Cada corrida queda en
`conteos.csv`. La corrida definitiva (10 de diciembre de 2026, 08:57)
trajo 28.866 de 28.866 filas con el filtro 2023-2025. La rareza vista
en el bruto está descrita en la sección 2.

### Carga y staging (Sesión 4)

La extracción de los datos se realizó mediante Python y posteriormente
los datos se cargaron en BigQuery.

En staging se realizó la conversión de los tipos de datos, la limpieza
de campos de texto y los controles de calidad.

#### Cifras de control

| Control | Resultado |
|---|---:|
| Registros esperados | 28.866 |
| Registros extraídos | 28.866 |
| Registros cargados | 28.866 |
| Registros en staging | 28.866 |
| Identificadores únicos | 28.866 |
| Errores de conversión | 0 |
| Meses analizados | 36 |

Todas las etapas conservan los 28.866 registros, por lo que no se
perdieron ni se duplicaron filas entre la API y BigQuery.

*Cálculo:* los registros esperados son el conteo que informa la API
(`count(*)`) para el periodo; los extraídos, las filas descargadas
por `extraer.py`; los cargados y los de staging, un `COUNT(*)` sobre
cada tabla. Los identificadores únicos son `COUNT(DISTINCT id_fila)`,
los errores de conversión cuentan los valores no vacíos que
`SAFE_CAST` no pudo convertir (`controles_stg.sql`) y los meses son
`COUNT(DISTINCT fecha_corte)`.

#### Distribución de registros

| Año | Registros |
|---|---:|
| 2023 | 9.660 |
| 2024 | 9.537 |
| 2025 | 9.669 |
| Total | 28.866 |

Los tres años tienen un volumen similar de registros; las pequeñas
diferencias se deben a que no todas las entidades reportan los
mismos productos cada mes.

*Cálculo:* número de filas por año de `fecha_corte`.

### Consulta en 3 respuestas (Sesión 4)

**¿Qué representa una fila?**

Representa la cartera de una entidad financiera en un producto de
crédito durante un mes: el total del producto (renglón 5) o, en
algunos productos, una parte de su desglose.

**¿Qué campo identifica una fila?**

El campo id_fila, que permite identificar cada registro de
manera única.

**¿Cómo se comprueba que la extracción fue correcta?**

Comparando los registros esperados, extraídos, cargados y
transformados. En todos los casos se obtuvieron 28.866 registros.

### Granularidad (Sesión 5)

El conjunto de datos «Distribución de cartera por producto» de la
Superintendencia Financiera recopila, cada mes, la cartera de crédito
que reportan las entidades vigiladas (bancos, compañías de
financiamiento, cooperativas financieras, entre otras): saldo total,
cartera vigente, cartera vencida por tramos de mora, número de clientes en
mora y número de clientes y saldo en cada calificación de riesgo
(A a E). El análisis de este proyecto usa solo los bancos
(tipo_entidad = 1): 30 bancos en total, de los cuales 22 reportan
tarjetas de crédito en algún momento del periodo: 21 en 2023, 21 en
2024 y 22 en 2025. El número cambia porque Banco W (desde julio de
2023), Ban100 (desde septiembre de 2023) y Lulo Bank (desde enero de
2025) empezaron a reportar tarjetas durante el periodo.

Cada fila representa la cartera de una entidad financiera en un
producto de crédito en una fecha de corte mensual. Cada producto
tiene una fila con su total (renglón 5) y algunos tienen filas
adicionales con su desglose (por ejemplo, tarjetas de crédito por
nivel de ingreso). Es información agregada: cada valor es la suma
de todos los clientes de la entidad en ese producto y mes (por
ejemplo, el total de clientes en mora), sin datos de personas. Esto
permite comparar entidades y productos, pero no analizar clientes
individuales.

La clave técnica es id_fila, proveniente del identificador original
de Socrata.

La clave natural identifica una fila por su significado (entidad,
mes, producto y concepto): tipo_entidad, codigo_entidad, fecha_corte,
unicap, renglon y desc_renglon.

**Control de granularidad** (`sql/granularidad.sql`): sobre
`fct_cartera` cuenta las filas, los `id_fila` distintos y las claves
naturales repetidas.

| Control | Esperado | Resultado |
|---|---:|---:|
| Filas | 28.866 | 28.866 |
| `id_fila` distintos | 28.866 | 28.866 |
| `id_fila` nulos | 0 | 0 |
| Claves naturales repetidas (6 columnas) | 0 | 0 |
| Claves repetidas sin `desc_renglon` (5 columnas) | 0 | 244 (488 filas) · falló |

La prueba con cinco columnas falló porque en cuatro compañías de
financiamiento los renglones 10 y 15 de tarjetas aparecen dos veces
con descripciones distintas (ver la rareza en la sección 2). Por eso
`desc_renglon` forma parte de la clave.

### Tabla de hechos (Sesión 6)

La tabla de hechos `fct_cartera` es la base sobre la que se calculan
todos los indicadores. Se construyó a partir de staging, con la misma
granularidad (una fila por entidad, producto, concepto y mes) y sin
modificar ningún valor. Solo se renombraron las columnas para que
fueran fáciles de leer. En la fuente, todas las columnas de
calificación se llaman `calificaci_n_de_riesgo` y solo se distinguen
por su número; según el diccionario del conjunto de datos, cada par
corresponde a una calificación (A a E):

| Columna original | Significado (diccionario) | Nombre en `fct_cartera` |
|---|---|---|
| `_16_n_mero_de_clientes_mora` | Número de clientes con mora mayor a 30 días | `clientes_morosos` |
| `_17_calificaci_n_de_riesgo` | Calificación de riesgo A: número de clientes | `clientes_a` |
| `_18_calificaci_n_de_riesgo` | Calificación de riesgo A: saldo | `saldo_a` |
| `_19_` y `_20_` | Calificación de riesgo B: clientes y saldo | `clientes_b`, `saldo_b` |
| `_21_` y `_22_` | Calificación de riesgo C: clientes y saldo | `clientes_c`, `saldo_c` |
| `_23_` y `_24_` | Calificación de riesgo D: clientes y saldo | `clientes_d`, `saldo_d` |
| `_25_` y `_26_` | Calificación de riesgo E: clientes y saldo | `clientes_e`, `saldo_e` |

La tabla reúne, para cada fila, la entidad, el producto, la fecha de
corte, los saldos de cartera (total, vigente y vencida por tramos),
los clientes en mora y los clientes y saldos por calificación de
riesgo (A a E).

**Regla H1: una fila por clave natural.** No puede haber dos filas con
la misma entidad, mes, producto y concepto, porque se contarían dos
veces los mismos clientes y saldos. La regla se verificó con
`granularidad.sql`, que no encontró claves repetidas.

**Control de completitud.** Se comprobó que `fct_cartera` tiene las
mismas 28.866 filas que staging, sin registros faltantes ni
diferencias en los campos principales.

### Indicadores (Sesión 6)

Para el análisis se seleccionaron solo los bancos
(tipo_entidad = 1) y el renglón principal (renglon = 5),
evitando contabilizar nuevamente las desagregaciones.

#### 1. Ranking de productos crediticios

Se compararon 32 categorías crediticias para identificar aquella
con mayor promedio mensual de clientes morosos.

| Posición | Producto | Promedio mensual |
|---:|---|---:|
| 1 | Tarjetas de crédito | 625.637 |
| 2 | Libre inversión | 451.094 |
| 3 | Microcréditos hasta 25 SMMLV | 254.220 |
| 4 | Cartera comercial microempresa | 60.932 |
| 5 | Libranza | 60.638 |

Las tarjetas de crédito ocuparon el primer lugar durante los
tres años, superando aproximadamente en un 38,7 % a libre
inversión.

A partir de este resultado se enfocaron los demás indicadores
en las tarjetas de crédito.

*Cálculo:* para cada producto y mes se suman los clientes morosos
(`clientes_morosos`) de todos los bancos en el renglón TOTAL; luego
se promedian los 36 meses. El 38,7 % es 625.637 / 451.094 − 1.

#### 2. Morosidad de clientes

Se identificaron los cinco bancos con mayor promedio mensual
de clientes morosos en tarjetas de crédito.

| Posición | Banco | Promedio mensual |
|---:|---|---:|
| 1 | Banco de Bogotá | 101.850 |
| 2 | BBVA Colombia | 96.245 |
| 3 | Bancolombia | 93.105 |
| 4 | Banco Falabella | 75.514 |
| 5 | Banco Davivienda | 58.054 |

Estos cinco bancos concentran aproximadamente el 67,9 % del
promedio mensual de clientes morosos en tarjetas de crédito
reportados por los bancos. BBVA ocupa el segundo lugar, muy cerca
de Banco de Bogotá.

*Cálculo:* para cada banco se promedian sus clientes morosos en
tarjetas de crédito de los 36 meses. El 67,9 % es la suma de los
promedios mensuales de clientes morosos de los cinco bancos
(424.768) dividida por el promedio mensual de clientes morosos en
tarjetas de todos los bancos (625.637) x 100. Es decir, de cada 100
clientes morosos en tarjetas, unos 68 están en estos cinco bancos.

Tasa estimada de morosidad de clientes =
Clientes morosos (mora mayor a 30 días) / Total de clientes
calificados en A, B, C, D y E (todos los clientes del producto,
estén o no en mora) x 100.

#### 3. Morosidad monetaria

Permite identificar qué proporción de la cartera se
encuentra vencida y comparar la exposición financiera
de los bancos.

Cartera vencida estimada = Cartera total - Cartera vigente.

Tasa monetaria estimada =
Cartera vencida estimada / Cartera total x 100.

#### 4. Participación de mercado

Permite conocer el tamaño de la cartera de cada banco
frente al total de los bancos.

Participación de mercado =
Cartera del banco / Cartera del sector bancario x 100.

Participación en cartera vencida =
Cartera vencida del banco / Cartera vencida del sector bancario x 100.

La comparación de ambas participaciones permite identificar
si un banco concentra una proporción de cartera vencida
mayor o menor respecto a su tamaño en el mercado bancario.

#### 5. Evolución y posición competitiva

Permite analizar los cambios en la cantidad promedio de
clientes morosos y la posición de cada banco frente a los demás bancos.

Variación anual =
(Promedio actual - Promedio anterior) / Promedio anterior x 100.

La posición se calcula considerando todos los bancos
reportantes y no únicamente los cinco seleccionados.

### Consulta en 3 respuestas (Sesión 6)

**¿Por qué se seleccionaron las tarjetas de crédito?**

Porque fue el producto con mayor cantidad promedio de
clientes morosos durante los tres años analizados.

**¿Por qué es importante comparar cantidades y tasas?**

Porque un banco con mayor cantidad de clientes morosos
no necesariamente presenta una mayor proporción de morosidad
ni una peor calidad de cartera.

**¿Qué información no se puede conocer con estos datos?**

No es posible identificar clientes individuales ni determinar
las causas específicas del incumplimiento de sus obligaciones.

### Resultados de la investigación (Sesiones 6 a 8)

#### Comportamiento del sector bancario en tarjetas de crédito

Las cifras corresponden a los bancos que reportan tarjetas de crédito
(21 en 2023, 21 en 2024 y 22 en 2025), no a todo el sistema
financiero. El promedio
de morosos es el promedio mensual del total de clientes con mora
mayor a 30 días en tarjetas de crédito de esos bancos.

| Año | Promedio de morosos | Tasa clientes estimada | Tasa monetaria estimada |
|---|---:|---:|---:|
| 2023 | 726.195 | 7,83 % | 7,92 % |
| 2024 | 678.202 | 7,84 % | 8,26 % |
| 2025 | 472.515 | 5,82 % | 6,01 % |

Entre 2023 y 2025, el promedio mensual de clientes morosos
disminuyó un 34,9 % y la tasa monetaria estimada se redujo
1,91 puntos porcentuales.

En 2024 disminuyó la cantidad de clientes morosos, pero
aumentó la tasa monetaria, lo que demuestra la importancia
de analizar conjuntamente ambos indicadores.

*Cálculo:*
- Promedio de morosos: suma mensual de `clientes_morosos` de todos
  los bancos, promediada en los 12 meses del año.
- Tasa de clientes estimada: suma de clientes morosos del año /
  suma de todos los clientes calificados de A a E del año (estén o
  no en mora) x 100.
- Tasa monetaria estimada: suma de la cartera vencida del año
  (cartera total − cartera vigente) / suma de la cartera total del
  año x 100.

#### Cartera del sector bancario en tarjetas de crédito

Valores en billones de pesos (promedio mensual). Consulta:
`sql/indicador_6_cartera_anual_tarjetas.sql`.

| Año | Cartera total | Cartera vigente | Cartera vencida | % vencida |
|---|---:|---:|---:|---:|
| 2023 | 34,73 | 31,98 | 2,75 | 7,92 % |
| 2024 | 34,95 | 32,06 | 2,89 | 8,26 % |
| 2025 | 34,65 | 32,57 | 2,08 | 6,01 % |

La cartera total de tarjetas de los bancos se mantuvo estable en los
tres años; lo que cambió fue la cartera vencida, que bajó en 2025.
El porcentaje vencido coincide con la tasa monetaria estimada.

*Cálculo:* para cada mes se suman la cartera total
(`saldo_cartera`) y la cartera vigente (`saldo_vigente`) de todos
los bancos, y se promedian los 12 meses del año. La cartera vencida
es la cartera total menos la vigente, y el % vencido es la suma de
la cartera vencida del año / suma de la cartera total del año x 100.
Un billón equivale a un millón de millones de pesos.

#### Evolución de clientes morosos por banco

| Banco | 2023 | 2024 | 2025 | Variación 2023-2025 |
|---|---:|---:|---:|---:|
| Banco de Bogotá | 133.376 | 107.895 | 64.278 | -51,8 % |
| BBVA Colombia | 82.812 | 102.741 | 103.183 | +24,6 % |
| Bancolombia | 106.495 | 104.436 | 68.385 | -35,8 % |
| Banco Falabella | 112.838 | 73.061 | 40.642 | -64,0 % |
| Banco Davivienda | 73.992 | 61.505 | 38.665 | -47,7 % |

BBVA es el único de los cinco bancos cuyos clientes morosos
aumentaron entre 2023 y 2025; los otros cuatro los redujeron, con la
mayor caída en Banco Falabella.

*Cálculo:* cada año muestra el promedio mensual de clientes morosos
del banco en tarjetas de crédito. La variación es (promedio 2025 −
promedio 2023) / promedio 2023 x 100.

#### Comparación financiera 2025

| Banco | Tasa clientes estimada | Tasa monetaria estimada | Participación mercado | Participación vencida |
|---|---:|---:|---:|---:|
| BBVA Colombia | 12,54 % | 13,82 % | 13,05 % | 30,03 % |
| Bancolombia | 4,19 % | 3,91 % | 23,35 % | 15,20 % |
| Banco de Bogotá | 8,07 % | 5,81 % | 9,85 % | 9,52 % |
| Banco Falabella | 4,47 % | 5,12 % | 7,79 % | 6,59 % |
| Banco Davivienda | 3,22 % | 3,80 % | 16,42 % | 10,44 % |
| Sector bancario | 5,82 % | 6,01 % | 100 % | 100 % |

BBVA tiene las tasas de morosidad más altas y es el único banco
cuya participación en la cartera vencida (30,03 %) supera con
amplitud su participación de mercado (13,05 %), más del doble.
Bancolombia y Davivienda, en cambio, tienen una participación en la
cartera vencida menor que su tamaño.

*Cálculo:*
- Las tasas se calculan igual que en la tabla del sector bancario,
  con los datos de cada banco en 2025.
- Participación de mercado: cartera total del banco / cartera total
  en tarjetas de todos los bancos x 100, calculada cada mes y
  promediada en el año.
- Participación vencida: cartera vencida del banco / cartera vencida
  en tarjetas de todos los bancos x 100, calculada de la misma forma.

#### Cartera vencida promedio mensual en 2025

Valores expresados en miles de millones de pesos.

| Banco | Cartera vencida estimada |
|---|---:|
| BBVA Colombia | 625,34 |
| Bancolombia | 316,83 |
| Banco Davivienda | 216,48 |
| Banco de Bogotá | 198,19 |
| Banco Falabella | 138,12 |

BBVA concentra la mayor cartera vencida promedio entre los
cinco bancos seleccionados durante 2025: casi el doble que
Bancolombia, aunque su cartera total es menor.

*Cálculo:* cartera total − cartera vigente de cada mes de 2025,
promediada en los 12 meses.

#### Efecto de los castigos de cartera

Un castigo saca de la cartera las deudas que el banco considera
irrecuperables, por lo que los clientes morosos bajan sin que mejore
la cobranza. La fuente no informa los castigos, así que se buscó una
señal indirecta (`sql/analisis_senal_castigos.sql`): un mes en el que caen al
mismo tiempo la cartera con mora mayor a 6 meses y el saldo en
calificación E (20 % o más), bajan los clientes morosos y la cartera
vigente no crece.

| Banco | Mes | Clientes morosos | Mora > 6 meses | Saldo E | Cartera vigente |
|---|---|---:|---:|---:|---:|
| Banco de Bogotá | oct 2023 | +13,9 % | +89,0 % | +83,3 % | +0,9 % |
| Banco de Bogotá | nov 2023 | −5,9 % | −20,1 % | −19,1 % | +2,8 % |
| Banco de Bogotá | dic 2023 | −12,8 % | −26,8 % | −25,8 % | +0,3 % |

*Cálculo:* cada porcentaje es la variación frente al mes anterior:
(valor del mes − valor del mes anterior) / valor del mes anterior
x 100. La mora mayor a 6 meses corresponde a la columna
`_9_vencida_6_meses` y el saldo E a `saldo_e`.

- **Banco de Bogotá:** a finales de 2023 la mora mayor a 6 meses se
  acumula en octubre y desaparece en noviembre y diciembre sin que
  crezca la cartera vigente, un patrón compatible con un castigo. En
  2024 y 2025 la reducción de morosos es gradual, sin saltos.
- **Banco Falabella:** no se observa ningún mes con señal de castigo.
  Los clientes morosos bajan de forma gradual (de 109.728 en enero de
  2023 a 31.887 en diciembre de 2025) junto con la reducción de su
  cartera, lo que es más compatible con una menor colocación.

Esta señal no confirma castigos: una reducción gradual también puede
deberse a castigos pequeños y frecuentes. Para confirmarlo se requiere
la información de castigos que la Superintendencia Financiera publica
en otros reportes.

### Modelo (Sesión 7)

Una fila de `mart.dim_entidad` = una entidad financiera que reporta
entre 2023 y 2025. Clave: `tipo_entidad` + `codigo_entidad`, porque el
mismo código puede existir en distintos tipos de entidad. Regla de la
clave: se toma tal como llega del staging; cada clave tiene un solo
nombre en el periodo. Atributos: nombre de la entidad y descripción
del tipo (bancos, corporaciones financieras, compañías de
financiamiento, instituciones oficiales especiales y cooperativas
financieras). Tiene 53 filas, de las cuales 30 son bancos.

| Control (`sql/controles_mart.sql`) | Valor | ¿Es lo esperado? |
|---|---:|---|
| 01 Filas en el hecho | 28.866 | Sí |
| 02 Claves repetidas en la dimensión | 0 | Sí |
| 03 Filas del hecho sin dimensión | 0 | Sí |
| 04 Filas después del JOIN | 28.866 | Sí (igual a 01) |
| 05 Suma de clientes morosos antes del JOIN | 94.830.926 | Sí |
| 06 Suma de clientes morosos después del JOIN | 94.830.926 | Sí (igual a 05) |

El indicador desde el mart (`sql/indicador_2_top5_bancos_desde_mart.sql`) da el mismo
top 5 que el de la Sesión 6, ahora con el nombre y el tipo de entidad
que trae la dimensión: **Sí**.

### Controles del indicador (Sesión 7)

Se comparó la cartera vencida calculada por diferencia entre
cartera total y vigente con la suma de los tramos de
vencimiento seleccionados.

Ambos métodos generaron las mismas tasas anuales al
redondear a cuatro decimales.

Se conservaron los valores originales de la fuente.

### Conclusión (Sesión 8)

La conclusión, con sus dos hallazgos (`sql/hallazgo_1.sql` y
`sql/hallazgo_2.sql`), cuánto confiar, lo que no dice y la
recomendación, está en la sección 6.

### Cierre (Sesión 9)

El README final se organizó con las siete secciones de la guía de
cierre; este anexo conserva lo construido en cada sesión.

## Herramientas utilizadas

Python, API Socrata, Google Cloud Shell, BigQuery,
SQL, Git y GitHub.

## Fuente de información

Portal de Datos Abiertos de Colombia.

https://www.datos.gov.co/d/rvii-eis8
