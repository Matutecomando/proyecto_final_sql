/* =====================================================================
   PROYECTO FINAL (CAPSTONE) - SQL / PostgreSQL
   Archivo : analisis.sql
   Base    : capstone_project  (ejecutar antes estructura.sql)
   Autor   : <Matias Comando>  |  Comisión: <#93630>
   Docentes: <Alfredo Parente Aun>  <Leaandro Lo Presti>
   
   
   PROBLEMA DE NEGOCIO
   Los directivos de la empresa de cine quieren saber:
   (1) consumidores que más gastaron en entradas de cine y rango etario.
   (2) ingresos de entradas de cine en los periodos analizados.
   (3) peliculas con menos cantidad de entradas vendidas.
   (4) ranking de peliculas por genero cinematográfico.
   (5) Porcentaje de ocupación por ciudad.
   (6) segmentación de consumdores por nivel de gasto.

   REGLAS DE NEGOCIO (decisiones explícitas sobre los datos)
   - Se usará una base de datos sinténtica descargada de kaggle
   - Periodo de analisis: 25 de septiembre al 10 de octubre de 2026, 
     abarcando un total de 16 dias calendario.
   - Para el analisis de ingresos, únicamente los pagos exitosos (Paid).
   - Los meses analizados son incompletos, por lo que no representan el 
     rendimiento mensual total.
   
   ===================================================================== */


/* ====   =================================================================
   1.0 AUDITORÍA DE CALIDAD 
   ===================================================================== */

-- 1.1 Verificación de tipo de datos: se verifican los tipo de datos para 
-- garantizar que sean adecuados para el analisis basado en fechas

select table_name, column_name, data_type
from information_schema.columns
where table_schema= 'public'
and table_name= 'moves'
and column_name= 'release_date';

select table_name, column_name, data_type
from information_schema.columns
where table_schema= 'public'
and table_name= 'shows'
and column_name= 'show_datetime';

select table_name, column_name, data_type
from information_schema.columns
where table_schema= 'public'
and table_name= 'orders'
and column_name= 'booking_date';

-- 1.2 Nulos en columnas críticas. IS NULL. 
-- Mostrar si hay datos desconocidos en tablas cuya relaciÓn
-- mantiene la integriad referencial: tickets, customers y payments.

select *
from tickets 
where order_id is null;

select *
from customers 
where customer_id is null;

select *
from payments 
where payment_id is null;

-- Importe de los pagos es importante porque podría afectar
-- el calculo de los ingresos y el gasto promedio de los
-- clientes.
select *
from payments
where payment_amount is null;

-- Analisis de ingresos menusal  es importate porque podría afectar
-- el rendimiento de la empresa y la toma de decisiónes comerciales.
select *
from orders 
where booking_date is null;

-- Porcentaje de ocupación en salas es importante porque identifica
-- la capacidad disponible,y optimiza la programación de funciones.

select *
from shows
where seat_capacity is null;

-- Cantidad de entradas reservadas es importante porque permite medir
-- la demanda del público y orientar estrategias comerciales.

select *
from orders 
where ticket_quantity is null;

-- 1.3 Validación de valores numericos

-- En la tabla payments considerar sospechoso los valores
-- menores o iguales a 0.

select *
from payments 
where payment_amount <=0;

-- En la tabla shows se va a  detectar:
-- que no haya asientos vacios ni cantidad negativa debido a la carga
-- de datos.

select *
from shows
where seat_capacity <=0;

-- En la tabla orders se va a detectar:
-- que la reserva contenga al menos una entrada y que no hayan
-- valores negaivos que podria afectar la ocupación en salas.

select *
from orders 
where ticket_quantity<=0;

-- En la tabla shows se va a detectar:
-- que el precio de las entradas no sea 0 y que no
-- hayan valores negativos que perjudiquen el negocio.

select *
from shows 
where ticket_price<=0;

-- 1.4 Detección de registros duplicados

-- Evitar una contabilidad incorrecta de las 
-- entradas reservadas y aleterar el ranking de las 
-- peliculas por genero.
select 
count (movie_id)
from movies
group by movie_id
having count (movie_id)>1;

-- Evitar una contabilidad incorrecta de las reservass y
-- los ingresos.
select 
count (order_id)
from orders
group by order_id
having count (order_id)>1;


-- Evitar el duplicado de los ingresos que puedan afectar el
-- el calculo.
select 
count (payment_id)
from payments
group by payment_id
having count (payment_id)>1;

-- evitar la segmentación de los consumidores.
select 
count (customer_id)
from customers
group by customer_id
having count (customer_id)>1;

-- Evitar afectar el calculo de porcentaje 
-- de ubicación.

select 
count (show_id)
from shows
group by show_id
having count (show_id)>1;

-- Evitar la contabilidad incorrecta en la capacidad de entradas
-- y entradas reservadas.

select 
count (cinema_id)
from cinemas
group by cinema_id
having count (cinema_id)>1;

-- Evitar calculos incorrecto en el ingreso.
select 
count (ticket_id)
from tickets
group by ticket_id
having count (ticket_id)>1;


-- 1.5 verificación de la inntegridad referencial

-- Verificar que todas las ordenes esten asociadas a 
-- consumidores existentes.
select *
from orders o
left join customers c
on o.customer_id = c.customer_id
where c.customer_id is null;

-- verificar que todas las reservaas correspondan a 
--una función existente.
select *
from orders o
left join shows s
on o.show_id = s.show_id
where s.show_id is null;

-- verificar que todas las funciones esten asociadas a una
-- película existente.
select *
from shows s
left join movies m
on s.movie_id = m.movie_id
where m.movie_id is null;

-- verificar que todas las funciones corrrespondan a salas de
-- cine existentes.

select *
from shows s
left join cinemas c
on s.cinema_id = c.cinema_id
where c.cinema_id is null;

--- verificar que todos los pagos tengan una reserva exsitente.
select *
from payments p
left join orders o
on p.order_id = o.order_id
where o.order_id is null;

-- verificar que todas las entradas tengan una reserva existente.
select *
from tickets t
left join orders o
on t.order_id = o.order_id
where o.order_id is null;

-- 1.6 Evaluación rendmiento indices
-- Se utiliza explain analyze para evaluar los tiempos de ejecución
-- y comprarlos antes y despues de los indices

explain analyze
select
c.customer_id, 
c.age_group ,
SUM (p.payment_amount) as gasto_total
from customers c
inner join orders o
on  c.customer_id = o.customer_id
inner join payments p
on  o.order_id = p.order_id
where p.payment_status = 'Paid'
group by c.customer_id, c.age_group 
order by gasto_total desc
limit 5 ;


explain analyze
select
m.movie_name,
coalesce (SUM (o.ticket_quantity),0) as total_entradas
from movies m
left join shows s
on s.movie_id = m.movie_id
left join orders o
on s.show_id = o.show_id 
and o.status ='Confirmed'
group by m.movie_name
order by total_entradas asc
limit 3;


explain analyze
select
m.movie_name,
m.genre,
count (o.order_id) as cantidad_ordenes,
rank() over(partition by m.genre
order by count(o.order_id)desc) as genero_ordenes
from movies m
left join shows s
on s.movie_id = m.movie_id 
left join orders o
on s.show_id = o.show_id
group by m.genre, m.movie_name
order by m.genre, genero_ordenes
;



/* =====================================================================
   CONSULTA 1 - TOP 5 consumidores 
   Pregunta: ¿cuáles son los 5 consumidores que mas gastaron en entradas
   de cine y a que grupo etario pertenecen?
    -- Objetivo: concentrar la comunicación a los consumidores de mayor valor
    -- y desarrollar estrategia de fidelización.
    -- Justificación técnica: se utilizo INNER JOIN porque se considera unicamente
    -- los pagos asociados, se utiliza el GROUP BY para conocer el gasto acumulado
    -- de cada cliente y se utiliza ORDER BY de manera descendente porque se necesita
    -- los consumidores de mayor valor económico.
   ===================================================================== */

select 
c.customer_id, 
c.age_group ,
SUM (p.payment_amount) as gasto_total
from customers c
inner join orders o
on  c.customer_id = o.customer_id
inner join payments p
on  o.order_id = p.order_id
where p.payment_status = 'Paid'
group by c.customer_id, c.age_group 
order by gasto_total desc
limit 5 ;



/* =====================================================================
   CONSULTA 2 - Ingresos por venta
   Pregunta: ¿Cuáles fueron los ingresos por venta de entradas de cine
   en cada mes del periodo analizado?
   -- Objetivo: conocer los resultados para aplicar las acciones apropiadas.
   -- Justificación técnica: se utilizo DATE_TRUNC para agrupar las reservas por mes,
   -- se utilizo INNER JOIN porque se considera unicamente las ordenes que tiene pagos
   -- confirmados , se utiliza el GROUP BY para calcular los ingresos acumulados
   -- en cada mes y se utiliza ORDER BY porque  permite visualizar los resultados
   -- de manera cronológica.
   ===================================================================== */

select 
date_trunc('month', o.booking_date) as mes_reporte,
SUM (p.payment_amount) as total_ventas
from payments p
inner join orders o
on p.order_id = o.order_id
where p.payment_status = 'Paid'
group by mes_reporte 
order by mes_reporte asc;



/* =====================================================================
   CONSULTA 3 - Peliculas con menor cantidad de entradas vendidas
   Pregunta: ¿cuáles son las tres películas con menor cantidad de entradas
   vendidas durante el periodo analizado?
   -- Objetivo: conocer las películas menos vistas para no seguir invirtiendo en ellas
   -- Justificación técnica: se utilizo LEFT JOIN para incuir todas las peliculas
   -- independientemente de que hayan registrado  reservas .
   -- se utiliza el COALESCE porque se quiere remplazar con 0 la ausencias de 
   -- entradas reservadas.
   ===================================================================== */

select
m.movie_name,
coalesce (SUM (o.ticket_quantity),0) as total_entradas
from movies m
left join shows s
on s.movie_id = m.movie_id
left join orders o
on s.show_id = o.show_id 
and o.status ='Confirmed'
group by m.movie_name
order by total_entradas asc
limit 3;

/* =====================================================================
   CONSULTA 4 - RANKING de peliculas por género cinematográfico
   Pregunta:¿Cuál es el ranking de peliculas por cantida de resrvas
   dentro de cada genero cinematografico?
   -- Objetivo: identificar la preferencia del público detro de cada genero 
   -- cinematográfico.
   -- Justificación técnica: se utiliza LEF JOIN porque se quieren incluir
   -- todas las películas independientemente si registraron ordenes
   -- se utilizo RANK junto con PARTITION BY porque se quiere clasificar 
   -- las peliculas dentro de cada genero.
   ===================================================================== */
select
m.movie_name,
m.genre,
count (o.order_id) as cantidad_ordenes,
rank() over(partition by m.genre
order by count(o.order_id)desc) as genero_ordenes
from movies m
left join shows s
on s.movie_id = m.movie_id 
left join orders o
on s.show_id = o.show_id
group by m.genre, m.movie_name
order by m.genre, genero_ordenes
;


/* =====================================================================
   CONSULTA 5 - Porcentaje de ocupacion por ciudad 
   Pregunta: ¿cuáles son las 5 ciudades con mayor porcentaje de ocuapación
   estimada de sus salas de cine?
    -- Objetivo: identificar las ciudades mayor porcentaje de ocupacion para
    -- evaluar la capacidad disponible
    -- Justificación técnica: se utiliza la funcion VIEW para reutilizar la 
    -- información de cada función, se utiliza COALESCE para tener en cuentaa
    -- funciones sin reserva y NULLIF evitar divisiones por cero.
   ===================================================================== */
create view v_funciones_cinematograficas as
select
s.show_id,
s.seat_capacity,
c.city,
coalesce(sum(o.ticket_quantity),0) as entradas_reservadas,
coalesce(SUM (o.ticket_quantity),0)*100.0/nullif (s.seat_capacity,0) as porcentaje_ocupacion
from shows s
left join cinemas c
on s.cinema_id = c.cinema_id
left join orders o
on s.show_id = o.show_id and o.status = 'Confirmed'
group by s.show_id, c.city  
;

select 
city,
Round (sum(entradas_reservadas)*100.00 /nullif(sum(seat_capacity),0),2) as ocupacion_ciudad
from v_funciones_cinematograficas
group by city
order by ocupacion_ciudad desc
limit 5
;




/* =====================================================================
   CONSULTA 6 - Segmentación de consumidores por nivel de gasto
   Pregunta: ¿cómo se distribuyen los consumidores segun su nivel de gasto
   y cual es el gasto en promedio de cada segmento?
    -- Objetivo: adaptar estrategias comerciales a cada segmento.
    -- Justificación técnica: se utilizo una CTE para dividir el analisis
    -- en etapas y facilitar la interpretación
    -- Se utilizo MAX, MIN y AVG para orientar la condición de gasto
    -- se utilizo CASE WHEN para establecer las condiciónes de los rangos
    -- gold, silver y bronze.
   ===================================================================== */


with gasto_consumidores as (
select
c.customer_id,
sum(payment_amount)as gasto_total
from payments p
inner join orders o
on p.order_id = o.order_id 
inner join customers c
on o.customer_id = c.customer_id 
where payment_status = 'Paid'
group by c.customer_id),
informacion_consumidores as (
select
customer_id,
gasto_total,
case
when gasto_total > 7000 then 'Consumidor gold'
when gasto_total >= 4000 and gasto_total <= 7000 then 'Consumidor silver'
when gasto_total < 4000 then 'Consumidor bronze'
else 'otro'
end as segmento_consumidores
from gasto_consumidores)
select
segmento_consumidores,
round (count(customer_id),2) as cantidad_consumidores,
round (avg (gasto_total), 2) as gasto_promedio
from informacion_consumidores
group by segmento_consumidores;





