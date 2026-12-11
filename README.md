# CAPSTONE SQL

## Funcionamiento comercial de una empresa de cine con PostgreSQL
Proyecto final del curso de SQL de Coderhouse.

## Documentación del proyecto

La documentación incluye:

- Problema de negocio
- Descripción del dataset.
- Instrucciones para ejecutar el código
- Estructura del repositorio
- Limpieza y calidad de datos
- Resultados, hallazgos e interpretaciones de negocio
- Técnicas SQL utilizadas

## Pasos para ejecutar el código

- Conectarse a PostgreSQL
- Crear la base capstone_project
- Ejecutar estructura.sql
- Ejecutar analisis.sql


Los datos fueron importados originalmente desde archivos CSV.
Estructura.sql contiene sentencias INSERT INTO.
No es necesario volver a importar los archivos.

## Hallazgos e interpretaciones de negocio

### Consulta 1 - Top 5 consumidores con mayor gasto

**Hallazgos: en el resultado se detecto que dos de los cinco consumidores que figuran en el TOP  corresponden al mismo grupo etario: 45 años o más, esto significa que ese segmento tiene mayor representación en el ranking con un 40%. Sin embargo el puesto 1 lo ocupa un consumidor de 35 a 44 años.**

**Interpretación del negocio: estos resultados permiten conocer hacia donde va a estar centrado la comunicación, el target para generar acciones de marketing . Estas acciones se pueden interpretar como  entradas 2x1 , descuentos , promociones personalizadas con el objetivo de fidelizar al consumidores incentivando la frecuencia de compra y fortalecer la relación con la empresa.**

### Consulta 2 - Ingresos por ventas

**Hallazgos: Podemos concluir que en octubre hubieron más ingresos por venta de entradas sin embargo los días analizados no fueron los mismo en los dos meses. En ninguno de los dos casos se analizo los 30 días del mes.**.

**Interpretación del negocio: contar con información de meses completos permitiría realizar un análisis más representativos de los ingresos, facilitando la planificación del presupuesto y la asignación de recursos destinados a acciones comerciales y publicitarias.**


### Consulta 3 - Películas con menor cantidad de entradas vendidas

**Hallazgos: las tres películas presentan cantidad de entradas reservadas  similares, con una diferencia de 124 entradas entre la primera y la tercera del ranking.**.

**Interpretación del negocio: identificar las películas con menor cantidad de entradas reservadas permite orientar acciones comerciales especificas, como promociones 2x1, descuentos y entradas gratuitas, con el objetivo de aumentar la demanda y mejorar la ocupación de las salas cinematográficas.**.

### Consulta 4 - Ranking de películas por género cinematográfico

**Hallazgos: la película con mayor cantidad de reservas durante el periodo analizdo fue Animals del género Crime Thriller. Por otro lado,los géneros Thriller y Drama concentraron la mayor cantidad de reservas acumuladas, con 1479 y 932 respectivamente. Cabe destacar que ambos géneros cuentan con una mayor cantidad de películas.**.

**Interpretación del negocio: los resultados obtenidos permiten orientar estrategias de comunicación y las campañas publicitarias hacia los géneros Thriller y Drama, con el objetivo de potenciar las reservas. Esto contribuye a la planificación de la programación cinematográfica.**


### Consulta 5 - Porcentaje de ocupación por ciudad 

**Hallazgos: las cinco ciudades presentan porcentajes de ocupación relativamente similares, con una diferencia de 3,56 puntos porcentuales entre la primera y la última del ranking.**.

**Interpretación del negocio: implementar acciones de marketing orientadas a la promoción de películas y la venta de entradas, con el objetivo de estimular la demanda , incrementar el porcentaje de ocupación y aprovechar mejor la capacidad disponible de salas cinematográficas en las ciudades analizadas.**

### Consulta 6 - Segmentación de consumidores por nivel de gasto 

**Hallazgos: el segmento Silver concentra la mayor cantidad de consumidores, seguido por los segmentos Bronze y Gold. El segmento Gold cuenta con una menor cantidad de consumidores, presenta el mayor gasto promedio individual durante el periodo analiza.**.

**Interpretación del negocio: la segmentación de consumidores permite desarrollar estrategias de marketing diferenciadas según su nivel de gasto. Para el segmento Gold, se recomienda implementar beneficios exclusivos que favorezcan la fidelización. Para el segmento Silver, promociones que incentiven un mayor consumo. Para el segmento Bronze, descuentos que estimulen la frecuencia de compra.**



[ver documentación completa en PDF](README.md.pdf)
