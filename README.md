# Análisis de morosidad crediticia en Colombia

Equipo E6 | Estud-IA | Análisis de Datos Intermedio

Periodo de análisis: 2023-2025.

## Brief v1

### Contexto

La morosidad crediticia es un factor importante para las entidades
bancarias, ya que influye en la recuperación de cartera, la gestión
del riesgo y las decisiones de crecimiento comercial.

Con esta investigación busco identificar los productos crediticios
con mayor cantidad de clientes morosos y analizar el comportamiento
de los bancos colombianos.

### Pregunta de investigación

¿Cuál es el producto crediticio con mayor cantidad promedio de
clientes morosos en el sector bancario colombiano durante el
periodo 2023-2025?

### Objetivo general

Identificar el producto crediticio con mayor cantidad promedio
de clientes morosos en el sector bancario colombiano durante
el periodo 2023-2025, generando información de valor para la
toma de decisiones comerciales, financieras y de gestión
del riesgo crediticio.

### Objetivos específicos

- Identificar el producto con mayor cantidad promedio de clientes morosos.
- Identificar los cinco bancos con mayor promedio de clientes morosos
  en el producto seleccionado.
- Comparar las tasas de morosidad y los saldos de cartera vencida.
- Analizar la participación de mercado y la evolución de los bancos.
- Generar recomendaciones a partir de los resultados obtenidos.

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

Cada fila representa información agregada de una entidad financiera,
producto, concepto y fecha de corte.

La clave técnica es id_fila, proveniente del identificador original
de Socrata.

La clave natural está compuesta por tipo_entidad, codigo_entidad,
fecha_corte, unicap, renglon y desc_renglon.

## Bitácora de decisiones

Las decisiones tomadas durante el desarrollo del proyecto se
encuentran documentadas en bitacora.md.

## Reglas del repositorio

- No compartir credenciales ni el archivo .env.
- Conservar los scripts originales de extracción y preparación.
- Documentar las transformaciones realizadas.
- Conservar los valores originales de la fuente.

## Carga y staging

Realicé la extracción de los datos mediante Python y posteriormente
los cargué en BigQuery.

En staging realicé la conversión de los tipos de datos, la limpieza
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

### Distribución de registros

| Año | Registros |
|---|---:|
| 2023 | 9.660 |
| 2024 | 9.537 |
| 2025 | 9.669 |
| Total | 28.866 |

## Mi consulta en 3 respuestas (S4)

**¿Qué representa una fila?**

Representa información financiera agregada de una entidad,
producto o concepto en una fecha determinada.

**¿Qué campo identifica una fila?**

El campo id_fila, que permite identificar cada registro de
manera única.

**¿Cómo compruebo que la extracción fue correcta?**

Comparando los registros esperados, extraídos, cargados y
transformados. En todos los casos obtuve 28.866 registros.

## Mi hecho (S6)

Construí la tabla fct_cartera a partir de staging, conservando
la granularidad y los valores originales.

Esta tabla reúne la información de las entidades, productos,
fechas, saldos de cartera y clientes morosos.

La regla H1 consiste en conservar un registro por cada clave
natural validada.

Comprobé que no existieran registros faltantes ni diferencias
entre staging y la tabla de hechos en los campos principales.

## Mi indicador (S6)

Para el análisis seleccioné las entidades bancarias
(tipo_entidad = 1) y el renglón principal (renglon = 5),
evitando contabilizar nuevamente las desagregaciones.

### 1. Ranking de productos crediticios

Comparé 32 categorías crediticias para identificar aquella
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

A partir de este resultado enfoqué los demás indicadores
en las tarjetas de crédito.

### 2. Morosidad de clientes

Identifiqué los cinco bancos con mayor promedio mensual
de clientes morosos en tarjetas de crédito.

| Posición | Banco | Promedio mensual |
|---:|---|---:|
| 1 | Banco de Bogotá | 101.850 |
| 2 | BBVA Colombia | 96.245 |
| 3 | Bancolombia | 93.105 |
| 4 | Banco Falabella | 75.514 |
| 5 | Banco Davivienda | 58.054 |

Estas entidades concentran aproximadamente el 67,9 % del
promedio mensual de clientes morosos reportados por el sector.

Tasa estimada de morosidad de clientes =
Clientes morosos / Total reportado en categorías A-E x 100.

### 3. Morosidad monetaria

Permite identificar qué proporción de la cartera se
encuentra vencida y comparar la exposición financiera
de los bancos.

Saldo vencido estimado = Cartera total - Cartera vigente.

Tasa monetaria estimada =
Saldo vencido estimado / Cartera total x 100.

### 4. Participación de mercado

Permite conocer el tamaño de la cartera de cada banco
frente al total del sector.

Participación de mercado =
Cartera del banco / Cartera del sector x 100.

Participación en cartera vencida =
Cartera vencida del banco / Cartera vencida del sector x 100.

La comparación de ambas participaciones permite identificar
si una entidad concentra una proporción de cartera vencida
mayor o menor respecto a su tamaño en el mercado.

### 5. Evolución y posición competitiva

Permite analizar los cambios en la cantidad promedio de
clientes morosos y la posición de cada banco frente al sector.

Variación anual =
(Promedio actual - Promedio anterior) / Promedio anterior x 100.

La posición se calcula considerando todos los bancos
reportantes y no únicamente los cinco seleccionados.

## Resultados de la investigación

### Comportamiento sectorial de tarjetas de crédito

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

### Evolución de clientes morosos por banco

| Banco | 2023 | 2024 | 2025 | Variación 2023-2025 |
|---|---:|---:|---:|---:|
| Banco de Bogotá | 133.376 | 107.895 | 64.278 | -51,8 % |
| BBVA Colombia | 82.812 | 102.741 | 103.183 | +24,6 % |
| Bancolombia | 106.495 | 104.436 | 68.385 | -35,8 % |
| Banco Falabella | 112.838 | 73.061 | 40.642 | -64,0 % |
| Banco Davivienda | 73.992 | 61.505 | 38.665 | -47,7 % |

### Comparación financiera 2025

| Banco | Tasa clientes estimada | Tasa monetaria estimada | Participación mercado | Participación vencida |
|---|---:|---:|---:|---:|
| BBVA Colombia | 12,54 % | 13,82 % | 13,05 % | 30,03 % |
| Bancolombia | 4,19 % | 3,91 % | 23,35 % | 15,20 % |
| Banco de Bogotá | 8,07 % | 5,81 % | 9,85 % | 9,52 % |
| Banco Falabella | 4,47 % | 5,12 % | 7,79 % | 6,59 % |
| Banco Davivienda | 3,22 % | 3,80 % | 16,42 % | 10,44 % |
| Sector | 5,82 % | 6,01 % | 100 % | 100 % |

### Cartera vencida promedio mensual en 2025

Valores expresados en miles de millones de unidades monetarias
reportadas por la fuente.

| Banco | Cartera vencida estimada |
|---|---:|
| BBVA Colombia | 625,34 |
| Bancolombia | 316,83 |
| Banco Davivienda | 216,48 |
| Banco de Bogotá | 198,19 |
| Banco Falabella | 138,12 |

BBVA concentra el mayor saldo vencido promedio entre los
cinco bancos seleccionados durante 2025.

## Controles del indicador

Comparé el saldo vencido calculado por diferencia entre
cartera total y vigente con la suma de los tramos de
vencimiento seleccionados.

Ambos métodos generaron las mismas tasas anuales al
redondear a cuatro decimales.

Conservé los valores originales de la fuente.

## Mi consulta en 3 respuestas (S6)

**¿Por qué seleccioné las tarjetas de crédito?**

Porque fue el producto con mayor cantidad promedio de
clientes morosos durante los tres años analizados.

**¿Por qué es importante comparar cantidades y tasas?**

Porque una entidad con mayor cantidad de clientes morosos
no necesariamente presenta una mayor proporción de morosidad
ni una peor calidad de cartera.

**¿Qué información no puedo conocer con estos datos?**

No puedo identificar clientes individuales ni determinar
las causas específicas del incumplimiento de sus obligaciones.

## Conclusiones

1. Las tarjetas de crédito fueron el producto con mayor
   cantidad promedio mensual de clientes morosos, con 625.637
   durante el periodo analizado. Esto permite identificar
   una línea de crédito prioritaria para el seguimiento
   comercial y financiero.

2. Aunque el sector redujo su promedio de clientes morosos
   en un 34,9 % entre 2023 y 2025, BBVA presentó un incremento
   del 24,6 %. Su tasa monetaria estimada alcanzó el 13,82 %,
   más del doble de la referencia sectorial, lo que representa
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
   con una tasa de clientes morosos superior a la sectorial.

Considero que el principal aporte de esta investigación
es comprender que el desempeño comercial de un banco
no debe evaluarse únicamente por el crecimiento de su
cartera, sino también por la calidad de esta y su capacidad
de mantener niveles de riesgo controlados.

## Recomendaciones

**BBVA - Revisar las políticas de otorgamiento de crédito.**

Su elevada tasa de morosidad y el incremento de clientes
morosos justifican revisar los criterios de aprobación,
la capacidad de endeudamiento, la asignación de cupos y
los segmentos de clientes donde se concentra el deterioro.

Además, al concentrar el 30,03 % de la cartera vencida
con una participación de mercado del 13,05 %, recomiendo
priorizar la recuperación de obligaciones según su monto,
antigüedad y posibilidad de recuperación.

**Bancolombia - Identificar buenas prácticas de gestión.**

Recomiendo tomar sus resultados como referencia para
realizar benchmarking, estudiando sus estrategias de
otorgamiento, seguimiento y recuperación de cartera.

Su crecimiento de cartera acompañado de una reducción
de la morosidad representa un comportamiento favorable
para evaluar prácticas de crecimiento sostenible.

**Banco de Bogotá - Optimizar las estrategias de cobranza.**

Aunque redujo considerablemente su cantidad de clientes
morosos, su tasa estimada de clientes continúa por encima
del sector.

Recomiendo analizar la distribución de las obligaciones
vencidas por cuantía y segmentar las estrategias de
cobranza, utilizando canales digitales para obligaciones
de menor valor y atención especializada para aquellas
con mayor exposición financiera.

**Banco Falabella - Recuperar participación de mercado.**

La reducción de la morosidad estuvo acompañada de una
disminución de su cartera.

Recomiendo evaluar las causas de esta contracción y
diseñar estrategias de reactivación comercial, fidelización
y colocación de tarjetas dirigidas a clientes con buen
comportamiento financiero, sin deteriorar los avances
alcanzados en morosidad.

**Banco Davivienda - Evaluar oportunidades de crecimiento.**

Sus menores tasas estimadas de morosidad representan
una oportunidad para estudiar estrategias de expansión
comercial mediante venta cruzada, tarjetas preaprobadas
y ampliación selectiva de cupos, manteniendo los controles
de riesgo y evaluando la rentabilidad de los segmentos.

**Sector bancario - Implementar alertas de seguimiento.**

Propongo monitorear periódicamente la relación entre
la participación de mercado y la participación en
cartera vencida.

Cuando un banco concentra una proporción de cartera
vencida considerablemente superior a su participación
de mercado, se genera una señal para revisar sus
estrategias comerciales, financieras y crediticias.

Estas recomendaciones buscan contribuir al crecimiento
comercial sostenible, la recuperación de cartera y la
gestión del riesgo, utilizando los resultados del análisis
como punto de partida para la toma de decisiones.

## Herramientas utilizadas

Python, API Socrata, Google Cloud Shell, BigQuery,
SQL, Git, GitHub y Power BI.

## Fuente de información

Portal de Datos Abiertos de Colombia.

https://www.datos.gov.co/d/rvii-eis8
