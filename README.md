# Análisis de morosidad crediticia en Colombia

Equipo E6 | Estud-IA | Análisis de Datos Intermedio

Periodo de análisis: 2023-2025.

## Brief v1

### Contexto

Con este proyecto busco conocer el comportamiento de la
morosidad crediticia en el sector bancario colombiano,
identificar los productos con mayor cantidad de clientes
morosos y comparar el comportamiento de los bancos.

### Pregunta de investigación

¿Cuál es el producto crediticio con mayor cantidad promedio
de clientes morosos en el sector bancario colombiano
durante el periodo 2023-2025?

### Objetivo general

Analizar el comportamiento de la morosidad crediticia
en Colombia para generar información que contribuya
a la toma de decisiones comerciales y financieras.

### Objetivos específicos

- Identificar el producto con mayor cantidad promedio
  de clientes morosos.
- Identificar los cinco bancos con mayor cantidad
  promedio de clientes morosos en dicho producto.
- Comparar las tasas de morosidad y la participación
  de mercado de los bancos.
- Analizar su evolución durante los tres años.
- Generar conclusiones y recomendaciones.

### Criterios de éxito

Contar con información confiable, indicadores que
respondan la pregunta de investigación y una visualización
que facilite la interpretación de los resultados.

El proyecto se enfoca en el análisis descriptivo y
comparativo, sin desarrollar modelos predictivos.

## Contrato de datos

- Fuente: Datos Abiertos de Colombia.
- API: https://www.datos.gov.co/resource/rvii-eis8.json
- Periodo: enero de 2023 a diciembre de 2025.
- Frecuencia: mensual.
- Formato: JSON.
- Registros: 28.866.

Cada fila representa información agregada de una entidad
financiera, producto, concepto y fecha de corte.

La clave técnica es id_fila, proveniente del identificador
original de Socrata.

La clave natural está compuesta por tipo_entidad,
codigo_entidad, fecha_corte, unicap, renglon y desc_renglon.

## Bitácora de decisiones

Las decisiones tomadas durante el desarrollo del proyecto
se encuentran registradas en el archivo bitacora.md.

## Reglas del repositorio

- No compartir credenciales ni el archivo .env.
- Conservar los scripts originales de extracción y carga.
- Documentar las transformaciones realizadas.
- Conservar la información original.

## Carga y staging

Realicé la extracción de los datos mediante Python y
posteriormente los cargué en BigQuery.

En staging realicé la conversión de los tipos de datos,
la limpieza de campos de texto y los controles de calidad.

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

Representa información financiera de una entidad,
producto o concepto en una fecha determinada.

**¿Qué campo identifica una fila?**

El campo id_fila, que permite identificar cada registro
de manera única.

**¿Cómo compruebo que la extracción fue correcta?**

Comparando los registros esperados, extraídos, cargados
y transformados. En todos los casos obtuve 28.866 registros.

## Mi hecho (S6)

Construí la tabla fct_cartera a partir de staging,
conservando la granularidad y los valores originales.

Esta tabla reúne la información de las entidades,
productos, fechas, saldos de cartera y clientes morosos.

Validé que no existieran diferencias entre staging y
la tabla de hechos en los campos principales.

La regla H1 consiste en conservar un registro por cada
clave natural validada.

## Mi indicador (S6)

Para el análisis seleccioné las entidades bancarias
(tipo_entidad = 1) y el renglón principal (renglon = 5),
evitando contabilizar nuevamente las desagregaciones.

### 1. Ranking de productos crediticios

Comparé 32 categorías crediticias para identificar
aquella con mayor promedio mensual de clientes morosos.

| Producto | Promedio mensual |
|---|---:|
| Tarjetas de crédito | 625.637 |
| Libre inversión | 451.094 |
| Microcréditos hasta 25 SMMLV | 254.220 |

Las tarjetas de crédito ocuparon el primer lugar
durante los tres años analizados.

### 2. Morosidad de clientes

Identifiqué los cinco bancos con mayor promedio mensual
de clientes morosos en tarjetas de crédito.

| Banco | Promedio mensual |
|---|---:|
| Banco de Bogotá | 101.850 |
| BBVA Colombia | 96.245 |
| Bancolombia | 93.105 |
| Banco Falabella | 75.514 |
| Banco Davivienda | 58.054 |

Estos bancos representan aproximadamente el 67,9 %
del promedio mensual de clientes morosos del sector.

Tasa estimada de clientes morosos =
Clientes morosos / Total reportado en categorías A-E x 100.

### 3. Morosidad monetaria

Permite conocer qué proporción de la cartera se
encuentra vencida.

Saldo vencido estimado = Cartera total - Cartera vigente.

Tasa monetaria estimada =
Saldo vencido estimado / Cartera total x 100.

### 4. Participación de mercado

Permite comparar el tamaño de la cartera de cada banco
frente al total del sector.

Participación de mercado =
Cartera del banco / Cartera del sector x 100.

También comparé la participación de cada banco
en la cartera vencida del sector.

### 5. Evolución y posición competitiva

Analicé los cambios anuales en la cantidad promedio
de clientes morosos y la posición de cada banco
frente a las demás entidades.

## Resultados

### Comportamiento sectorial de tarjetas de crédito

| Año | Promedio de morosos | Tasa clientes estimada | Tasa monetaria estimada |
|---|---:|---:|---:|
| 2023 | 726.195 | 7,83 % | 7,92 % |
| 2024 | 678.202 | 7,84 % | 8,26 % |
| 2025 | 472.515 | 5,82 % | 6,01 % |

Entre 2023 y 2025, el promedio mensual de clientes
morosos disminuyó aproximadamente un 34,9 %.

### Evolución por banco

| Banco | 2023 | 2024 | 2025 |
|---|---:|---:|---:|
| Banco de Bogotá | 133.376 | 107.895 | 64.278 |
| BBVA Colombia | 82.812 | 102.741 | 103.183 |
| Bancolombia | 106.495 | 104.436 | 68.385 |
| Banco Falabella | 112.838 | 73.061 | 40.642 |
| Banco Davivienda | 73.992 | 61.505 | 38.665 |

### Comparación financiera 2025

| Banco | Tasa monetaria estimada | Participación mercado | Participación vencida |
|---|---:|---:|---:|
| BBVA Colombia | 13,82 % | 13,05 % | 30,03 % |
| Bancolombia | 3,91 % | 23,35 % | 15,20 % |
| Banco de Bogotá | 5,81 % | 9,85 % | 9,52 % |
| Banco Falabella | 5,12 % | 7,79 % | 6,59 % |
| Banco Davivienda | 3,80 % | 16,42 % | 10,44 % |

## Controles del indicador

Comparé el saldo vencido calculado por diferencia
con la suma de los tramos de vencimiento.

Ambos métodos generaron las mismas tasas anuales
al redondear a cuatro decimales, por lo que conservé
los valores originales.

## Mi consulta en 3 respuestas (S6)

**¿Por qué seleccioné las tarjetas de crédito?**

Porque fue el producto con mayor cantidad promedio
de clientes morosos durante los tres años.

**¿Por qué es importante comparar cantidades y tasas?**

Porque un banco puede tener más clientes morosos
debido al tamaño de su cartera, sin que necesariamente
presente una mayor tasa de morosidad.

**¿Qué información no puedo conocer con estos datos?**

No puedo identificar clientes individuales ni conocer
las causas específicas por las cuales incumplen sus pagos.

## Conclusiones

Las tarjetas de crédito fueron el producto con mayor
cantidad promedio de clientes morosos en el periodo
analizado.

Aunque la morosidad del sector disminuyó entre 2023
y 2025, BBVA presentó un comportamiento diferente,
con un incremento aproximado del 24,6 % en su promedio
de clientes morosos.

Por otra parte, Bancolombia presentó una mayor
participación de mercado entre los bancos seleccionados
y una tasa monetaria inferior a la del sector en 2025.

Considero que analizar conjuntamente la cantidad de
clientes morosos, las tasas y la participación de mercado
permite comprender mejor el comportamiento de los bancos.

## Recomendaciones

- Fortalecer el seguimiento de la cartera de tarjetas
  de crédito.
- Implementar estrategias preventivas de cobranza.
- Comparar periódicamente los indicadores de cada banco
  frente al comportamiento del sector.
- Revisar las estrategias de otorgamiento y seguimiento
  de créditos cuando aumenten los niveles de morosidad.

## Herramientas utilizadas

Python, API Socrata, Google Cloud Shell, BigQuery,
SQL, Git y GitHub.

## Fuente de información

Portal de Datos Abiertos de Colombia.

https://www.datos.gov.co/d/rvii-eis8
