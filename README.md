# Análisis de morosidad crediticia en Colombia

Equipo E6 | Estud-IA | Análisis de Datos Intermedio

Periodo de análisis: 2023-2025.

## Brief

### Contexto

La morosidad crediticia es un factor importante para las entidades
bancarias, ya que influye en la recuperación de cartera, la gestión
del riesgo y las decisiones de crecimiento comercial.

Esta investigación busca identificar los productos crediticios
con mayor cantidad de clientes morosos en los bancos colombianos y
comparar la morosidad de BBVA en ese producto con la de los demás
bancos. No incluye otras
entidades financieras, como compañías de financiamiento o
cooperativas.

### Usuario y decisión

**Usuario:** el equipo de riesgo de crédito de BBVA Colombia,
responsable de las políticas de otorgamiento, cupos y cobranza de
sus productos de crédito.

**Decisión que apoya:** si BBVA debe revisar su política de crédito
en el producto con más clientes morosos del sector bancario, según
cómo se compara su morosidad con la de los demás bancos.

### Pregunta de investigación

¿Cuál es el producto de crédito con más clientes morosos en los
bancos colombianos entre 2023 y 2025, y cómo se compara la morosidad
de BBVA en ese producto con la del resto del sector bancario?

### Objetivo general

Identificar el producto crediticio con mayor cantidad promedio
mensual de clientes morosos en el sector bancario colombiano
(`tipo_entidad = 1`, renglón TOTAL) entre enero de 2023 y
diciembre de 2025, a partir de los datos de la Superintendencia
Financiera (rvii-eis8) procesados en BigQuery, y comparar la
morosidad de BBVA en ese producto con la del resto del sector
bancario, generando información de valor para que su equipo de
riesgo de crédito tome decisiones sobre su política de crédito.

### Objetivos específicos

| # | Objetivo | Medible (indicador) | Alcanzable | Relevante | Plazo |
|---|---|---|---|---|---|
| 1 | Identificar el producto crediticio con mayor promedio mensual de clientes morosos entre las 32 categorías reportadas por los bancos. | Ranking de productos por promedio mensual de clientes morosos, total y por año (indicador 1). | Los clientes morosos por producto vienen en la fuente y la tabla `fct_cartera` está validada. | Define el producto en el que se enfoca el resto del análisis. | Periodo 2023-2025 |
| 2 | Identificar los cinco bancos con mayor promedio mensual de clientes morosos en el producto seleccionado. | Top 5 de bancos y su participación en el total de clientes morosos del sector bancario (indicador 2). | Se aplica el mismo filtro del objetivo 1 al producto seleccionado. | Delimita los bancos de referencia con los que se compara a BBVA. | Periodo 2023-2025 |
| 3 | Comparar las tasas de morosidad y la cartera vencida de BBVA y de los cinco bancos con más clientes morosos frente al sector bancario. | Tasa estimada de clientes morosos (indicador 2), tasa monetaria estimada y cartera vencida (indicador 3), por banco y por año. | Los saldos de cartera total, vigente y por tramos de mora vienen en la fuente. | Evita juzgar a un banco solo por la cantidad de morosos y permite ver su proporción de morosidad. | Anual, 2023-2025 |
| 4 | Analizar la participación de mercado y la evolución de BBVA frente a los cinco bancos con más clientes morosos. | Participación de mercado y participación en la cartera vencida (indicador 4); variación anual de clientes morosos y posición frente a todos los bancos (indicador 5). | Se calcula con una vista mensual por banco del producto seleccionado. | Muestra si un banco concentra más cartera vencida que su tamaño en el mercado y cómo cambia su posición en el tiempo. | Anual, 2023-2025 |
| 5 | Generar recomendaciones para BBVA a partir de los resultados obtenidos. | Recomendaciones sustentadas en los indicadores 1 a 5 (secciones Conclusiones y Recomendaciones). | Se apoyan en resultados ya calculados y controlados. | Convierte el análisis en información útil para la decisión del usuario. | Al cierre del análisis |

### Criterios de éxito

Obtener información confiable, garantizar la calidad de los datos
y construir indicadores que permitan responder la pregunta de
investigación y apoyar la toma de decisiones.

El proyecto se enfoca en el análisis descriptivo y comparativo,
sin desarrollar modelos predictivos ni analizar clientes individuales.

## Contrato de datos

- Fuente: Portal de Datos Abiertos de Colombia.
- API: https://www.datos.gov.co/resource/rvii-eis8.json
- Periodo: enero de 2023 a diciembre de 2025.
- Frecuencia: mensual.
- Formato: JSON.
- Registros: 28.866.

### Granularidad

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

## Bitácora de decisiones

Las decisiones tomadas durante el desarrollo del proyecto se
encuentran documentadas en bitacora.md.

## Reglas del repositorio

- El repositorio es público: no se suben datos personales, contraseñas, tokens ni llaves.
- Las credenciales van en un archivo `.env`, que Git ignora (ver `.gitignore`). `.env.example` muestra qué variables hacen falta.
- Cada commit explica en su mensaje qué se decidió y por qué.
- Conservar los scripts originales de extracción y preparación.
- Documentar las transformaciones realizadas.
- Conservar los valores originales de la fuente.

## Carga y staging

La extracción de los datos se realizó mediante Python y posteriormente
los datos se cargaron en BigQuery.

En staging se realizó la conversión de los tipos de datos, la limpieza
de campos de texto y los controles de calidad.

### Cifras de control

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

### Distribución de registros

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

## Consulta en 3 respuestas (Sesión 4)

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

## Tabla de hechos (Sesión 6)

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

## Indicadores (Sesión 6)

Para el análisis se seleccionaron solo los bancos
(tipo_entidad = 1) y el renglón principal (renglon = 5),
evitando contabilizar nuevamente las desagregaciones.

### 1. Ranking de productos crediticios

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

### 2. Morosidad de clientes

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

### 3. Morosidad monetaria

Permite identificar qué proporción de la cartera se
encuentra vencida y comparar la exposición financiera
de los bancos.

Cartera vencida estimada = Cartera total - Cartera vigente.

Tasa monetaria estimada =
Cartera vencida estimada / Cartera total x 100.

### 4. Participación de mercado

Permite conocer el tamaño de la cartera de cada banco
frente al total de los bancos.

Participación de mercado =
Cartera del banco / Cartera del sector bancario x 100.

Participación en cartera vencida =
Cartera vencida del banco / Cartera vencida del sector bancario x 100.

La comparación de ambas participaciones permite identificar
si un banco concentra una proporción de cartera vencida
mayor o menor respecto a su tamaño en el mercado bancario.

### 5. Evolución y posición competitiva

Permite analizar los cambios en la cantidad promedio de
clientes morosos y la posición de cada banco frente a los demás bancos.

Variación anual =
(Promedio actual - Promedio anterior) / Promedio anterior x 100.

La posición se calcula considerando todos los bancos
reportantes y no únicamente los cinco seleccionados.

## Resultados de la investigación

### Comportamiento del sector bancario en tarjetas de crédito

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

### Cartera del sector bancario en tarjetas de crédito

Valores en billones de pesos (promedio mensual). Consulta:
`sql/cartera_anual.sql`.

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

### Evolución de clientes morosos por banco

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

### Comparación financiera 2025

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

### Cartera vencida promedio mensual en 2025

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

### Efecto de los castigos de cartera

Un castigo saca de la cartera las deudas que el banco considera
irrecuperables, por lo que los clientes morosos bajan sin que mejore
la cobranza. La fuente no informa los castigos, así que se buscó una
señal indirecta (`sql/senal_castigos.sql`): un mes en el que caen al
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

## Controles del indicador

Se comparó la cartera vencida calculada por diferencia entre
cartera total y vigente con la suma de los tramos de
vencimiento seleccionados.

Ambos métodos generaron las mismas tasas anuales al
redondear a cuatro decimales.

Se conservaron los valores originales de la fuente.

## Consulta en 3 respuestas (Sesión 6)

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

## Conclusiones

Las conclusiones 1 y 2 responden la pregunta de investigación; las
conclusiones 3 a 5 describen a los demás bancos como referencia
para BBVA.

1. Las tarjetas de crédito fueron el producto con mayor
   cantidad promedio mensual de clientes morosos, con 625.637
   durante el periodo analizado. Esto permite identificar
   una línea de crédito prioritaria para el seguimiento
   comercial y financiero.

2. Aunque el sector bancario redujo su promedio de clientes morosos
   en un 34,9 % entre 2023 y 2025, BBVA presentó un incremento
   del 24,6 %. Su tasa monetaria estimada alcanzó el 13,82 %,
   más del doble de la referencia del sector bancario, lo que representa
   una señal de alerta para su gestión crediticia.

3. Bancolombia aumentó el saldo promedio de su cartera
   mientras redujo sus niveles de morosidad. Este resultado
   demuestra que una mayor participación de mercado puede
   coexistir con menores niveles relativos de cartera vencida.

4. Falabella presentó la mayor reducción de clientes morosos
   entre los bancos seleccionados, pero también disminuyó
   el tamaño de su cartera y su participación de mercado.
   Por lo tanto, reducir la morosidad no necesariamente
   significa mejorar el desempeño comercial.

5. Davivienda presentó las menores tasas estimadas de
   morosidad entre los cinco bancos en 2025, mientras que
   Banco de Bogotá, a pesar de su recuperación, continúa
   con una tasa de clientes morosos superior a la del sector bancario.

El principal aporte de esta investigación
es comprender que el desempeño comercial de un banco
no debe evaluarse únicamente por el crecimiento de su
cartera, sino también por la calidad de esta y su capacidad
de mantener niveles de riesgo controlados.

## Recomendaciones

Las recomendaciones están dirigidas al equipo de riesgo de crédito
de BBVA Colombia.

**Recomendación principal: revisar la política de otorgamiento de
tarjetas de crédito.**

En 2025, BBVA concentró el 30,03 % de la cartera vencida en tarjetas
de crédito del sector bancario, con solo el 13,05 % de participación
de mercado; es decir, su cartera vencida es más del doble de lo que
corresponde a su tamaño. Además, su tasa monetaria estimada (13,82 %)
duplica la del sector bancario (6,01 %) y sus clientes morosos
aumentaron un 24,6 % entre 2023 y 2025, mientras los del sector
bancario bajaron un 34,9 %.

Se recomienda revisar los criterios de aprobación, la asignación de
cupos y los segmentos de clientes donde se concentra el deterioro,
y priorizar la recuperación de las obligaciones vencidas según su
monto y antigüedad.

**Seguimiento: alerta mensual de participación.** Se propone
monitorear cada mes la diferencia entre la participación de BBVA en
la cartera vencida y su participación de mercado. Mientras la
primera sea considerablemente mayor, la señal de alerta se mantiene.

### Qué falta verificar antes de decidir

1. **Crecimiento de la cartera.** La cartera promedio de tarjetas
   de BBVA pasó de 3,70 a 4,52 billones de pesos entre 2023 y 2025.
   Parte del aumento de morosos puede venir de ese crecimiento.
   Hace falta analizar por cosechas (fecha de otorgamiento) si el
   deterioro se concentra en los créditos nuevos, información que
   la fuente no trae.
2. **Tasas estimadas.** La tasa de clientes divide los clientes con
   mora mayor a 30 días entre los clientes calificados de A a E;
   la fuente no cruza ambos datos, por lo que es una aproximación.
3. **Castigos de cartera.** La caída de morosos de Banco de Bogotá
   y Falabella puede deberse en parte a castigos (ver «Efecto de
   los castigos de cartera»), no solo a una mejor cobranza. Antes
   de tomar a otros bancos como referencia, BBVA debería revisar el
   reporte de castigos de la Superintendencia Financiera, incluidos
   los suyos.

### Líneas futuras

Con más información se podría comparar la estrategia de BBVA con la
de Bancolombia y Davivienda, que redujeron su morosidad manteniendo
o aumentando su cartera, y estudiar si la reducción de Falabella
responde a una menor colocación.

## Conclusión (Sesión 8)

**Población y periodo.** Bancos colombianos (tipo_entidad = 1),
renglón TOTAL (renglon = 5), entre enero de 2023 y diciembre de 2025.
El análisis de tarjetas de crédito incluye 21 bancos en 2023, 21 en
2024 y 22 en 2025.

**Hallazgo 1. Las tarjetas de crédito son el producto con más
clientes morosos** (`sql/indicador_1.sql`): un promedio mensual de
625.637 clientes morosos, 38,7 % más que libre inversión, y el
primer lugar en los tres años.

**Hallazgo 2. BBVA concentra una cartera vencida mayor a su tamaño**
(`sql/indicador_5.sql`): en 2025 tuvo el 30,03 % de la cartera
vencida en tarjetas del sector bancario con solo el 13,05 % de la
cartera total. Es el único de los cinco bancos con más morosos cuyos
clientes morosos aumentaron entre 2023 y 2025 (+24,6 %).

**Cuánto confiar.** Las cifras cuadran en todas las etapas (28.866
registros en API, carga, staging y tabla de hechos), no hay claves
repetidas y los dos métodos de cálculo de la cartera vencida
coinciden. Las tasas de clientes son estimadas, porque la fuente no
cruza los clientes en mora con los clientes calificados.

**Lo que no dicen los datos.** No informan los castigos de cartera,
por lo que una caída de morosos puede no reflejar una mejor cobranza.
Tampoco explican las causas de la mora, no permiten analizar
clientes individuales ni cosechas, y no incluyen entidades distintas
a los bancos.

## Herramientas utilizadas

Python, API Socrata, Google Cloud Shell, BigQuery,
SQL, Git y GitHub.

## Fuente de información

Portal de Datos Abiertos de Colombia.

https://www.datos.gov.co/d/rvii-eis8
