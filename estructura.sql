  /* ---------------------------------------------------------------------

PROYECTO FINAL (CAPSTONE) - SQL / PostgreSQL
   Archivo   : estructura.sql
   Contenido : Importación del dataset desde kaggler, restricciones e índices
   Negocio   : Empresa cinematográfica que se dedica a la proyección de películas y venta de entradas a partir de la gestión
               de reservas.

   Fuente: Kaggle.
   Dataset: Movie Ticket Booking Analytics
   Enlace: https://www.kaggle.com/datasets?search=Movie+Ticket+Booking+Analytics


   CÓMO EJECUTARLO EN DBEAVER
   1. Conectarse al PostgreSQL
   2. Crear la base de datos Capstone_project 
   3. Conectarse a la base de datos creada
   4. Ejecutar el script estructura.sql
   4. Ejecutar el script analisis.sql

   1. ESTRUCTURA (DDL)
   - Modelo (7 tablas):
   - shows 1--N orders / movie 1--N shows / orders 1--N orders / shows 1--N orders / orders 1--N tickets
     / orders 1-- N payments
    
   1.0 Creación de la basse de datos  
   1.1 Estructura de las tablas
   1.2 Modificación tipo de datos
   1.3 Incorporacion de claves primarias y forraneas
   
   2.  Creación de índices
   3.  Verificacón de la carga

*/
 /* ---------------------------------------------------------------------     
1.0 Creación de la basse de datos  
 Ejecutar por separado desde la conexion postgres.
 
 CREATE DATABASE CAPSTONE_PROJECT;
 
 Una vez creada,conectarse a capstone_project y ejecutar
 el resto del archivo.
 */
/*  ---------------------------------------------------------------------
1.1 Estructura de las tablas 
Las tablas fueron creada mediante importación de archivos CSV en
DBeaver
Se importaron las sentencias CREATE TABLE para repdroducir la estructura 
final de la base de datos.
*/

 CREATE TABLE public.cinemas (
	cinema_id int4 NOT NULL,
	cinema_name varchar(50) NULL,
	city varchar(50) NULL,
	seat_capacity int4 NULL,
	CONSTRAINT cinemas_pkey PRIMARY KEY (cinema_id)
    ); 
 
 
 CREATE TABLE public.customers (
	customer_id int4 NOT NULL,
	age_group varchar(50) NULL,
	city varchar(50) NULL,
	CONSTRAINT customers_pkey PRIMARY KEY (customer_id)
    );


CREATE TABLE public.movies (
	movie_id int4 NOT NULL,
	movie_name varchar(50) NULL,
	genre varchar(50) NULL,
	"language" varchar(50) NULL,
	industry varchar(50) NULL,
	release_date date NULL,
	duration_minutes int4 NULL,
	CONSTRAINT movies_pkey PRIMARY KEY (movie_id)
	);

CREATE TABLE public.orders (
	order_id int4 NOT NULL,
	customer_id int4 NULL,
	show_id int4 NULL,
	booking_date timestamp NULL,
	ticket_quantity int4 NULL,
	status varchar(50) NULL,
	order_amount int4 NULL,
	CONSTRAINT orders_pkey PRIMARY KEY (order_id)
    );


CREATE TABLE public.payments (
	payment_id varchar(50) NOT NULL,
	order_id int4 NULL,
	payment_method varchar(50) NULL,
	payment_amount int4 NULL,
	payment_status varchar(50) NULL,
	CONSTRAINT payments_pkey PRIMARY KEY (payment_id)
	);
	
CREATE TABLE public.shows (
	show_id int4 NOT NULL,
	movie_id int4 NULL,
	cinema_id int4 NULL,
	show_datetime timestamp NULL,
	ticket_price int4 NULL,
	seat_capacity int4 NULL,
	CONSTRAINT shows_pkey PRIMARY KEY (show_id)
    );

CREATE TABLE public.tickets (
	ticket_id varchar(50) NOT NULL,
	order_id int4 NULL,
	seat_category varchar(50) NULL,
	ticket_price int4 NULL,
	CONSTRAINT tickets_pkey PRIMARY KEY (ticket_id)
    );
    
   
1.2 Modificación del tipo de dato
Se cambio el tipos de datos VARCHAR por DATE y tIMESTAMP.
  
   
ALTER TABLE movies
ALTER COLUMN release_date TYPE DATE
USING release_date :: DATE;

ALTER TABLE shows
ALTER COLUMN show_datetime TYPE timestamp
USING show_datetime :: timestamp;

ALTER TABLE orders
ALTER COLUMN booking_date TYPE timestamp
USING booking_date :: timestamp;

/* ---------------------------------------------------------------------
1.3 Incorporación de claves primarias y forraneas
Se restauro los registros que identifican a cada tabla y las relaciones
entre las mismas.
*/
-- claves primarias

ALTER TABLE cinemas
ADD CONSTRAINT cinemas_pkey
primary key (cinema_id);

ALTER TABLE customers
ADD CONSTRAINT customers_pkey
primary key (customer_id);

ALTER TABLE shows
ADD CONSTRAINT shows_pkey
primary key (show_id);

ALTER TABLE movies
ADD CONSTRAINT movies_pkey    
primary key (movie_id);

ALTER TABLE orders
ADD CONSTRAINT orders_pkey
primary key (order_id);

ALTER TABLE payments
ADD CONSTRAINT payments_pkey
primary key (payment_id);

ALTER TABLE tickets
ADD CONSTRAINT tickets_pkey
primary key (ticket_id);

-- claves forraneas

ALTER TABLE public.orders
ADD CONSTRAINT fk_orders_customers 
FOREIGN KEY (customer_id)
references public.customers (customer_id)
;
ALTER TABLE public.orders
ADD CONSTRAINT FK_orders_shows
FOREIGN KEY (show_id)
references public.shows (show_id)
;

ALTER TABLE public.shows
ADD CONSTRAINT fk_shows_movies
FOREIGN KEY (movies_id)
references public.movies (movie_id)
;
ALTER TABLE public.shows
ADD CONSTRAINT fk_shows_cinemas
FOREIGN KEY (cinema_id)
references public.cinemas (cinema_id)
;

ALTER TABLE public.payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
references public.orders (order_id)
;

ALTER TABLE public.tickets
ADD CONSTRAINT fk_tickets_orders
FOREIGN KEY (order_id)
references public.orders (order_id)
;


--1.5  Índices sobre columnas que se usan seguido en JOIN y WHERE 
CREATE INDEX idx_payment_status    on payments (payment_status);
CREATE INDEX Idx_o_show_id         on orders (show_id);
CREATE INDEX idx_s_movie_id        on shows (movie_id);

/* ---------------------------------------------------------------------
 2. Carga de datos
 
 Los datos fueron importados originalmente desde archivos CSV mediante
 DBeaver. Las sentencias INSERT INTO fueron exporadas para garantizar la
 reproductividad del proyecto.
   */
INSERT INTO public.cinemas (cinema_id,cinema_name,city,seat_capacity) VALUES
	 (201,'PVR Delhi Demo','Delhi',180),
	 (202,'INOX Gurugram Demo','Gurugram',160),
	 (203,'Cinepolis Mumbai Demo','Mumbai',200),
	 (204,'PVR Pune Demo','Pune',175),
	 (205,'INOX Bengaluru Demo','Bengaluru',190);

INSERT INTO public.customers (customer_id,age_group,city) VALUES
	 (1001,'18-24','Delhi'),
	 (1002,'35-44','Gurugram'),
	 (1003,'25-34','Gurugram'),
	 (1004,'18-24','Bengaluru'),
	 (1005,'18-24','Bengaluru'),
	 (1006,'45+','Delhi'),
	 (1007,'18-24','Delhi'),
	 (1008,'25-34','Gurugram'),
	 (1009,'18-24','Bengaluru'),
	 (1010,'25-34','Bengaluru');

INSERT INTO public.movies (movie_id,movie_name,genre,"language",industry,release_date,duration_minutes) VALUES
	 (101,'Drishyam: The Conclusion','Thriller','Hindi','Bollywood','2026-10-02',150),
	 (102,'Pooja Meri Jaan','Drama','Hindi','Bollywood','2026-10-02',130),
	 (103,'Prem Keetanu','Romance','Hindi','Bollywood','2026-10-02',138),
	 (104,'Reporting Live','Thriller','Hindi','Bollywood','2026-10-09',135),
	 (105,'Digger','Comedy','English','Hollywood','2026-10-02',130),
	 (106,'Verity','Thriller','English','Hollywood','2026-10-02',125),
	 (107,'The Social Reckoning','Drama','English','Hollywood','2026-10-09',135),
	 (108,'Animals','Crime Thriller','English','Hollywood','2026-10-09',130);


INSERT INTO public.shows (show_id,movie_id,cinema_id,show_datetime,ticket_price,seat_capacity) VALUES
	 (3001,108,203,'2026-10-10 19:00:00',250,200),
	 (3002,108,203,'2026-10-09 19:00:00',300,200),
	 (3003,102,202,'2026-10-08 22:00:00',250,160),
	 (3004,105,203,'2026-10-02 19:00:00',250,200),
	 (3005,101,205,'2026-10-02 22:00:00',300,190),
	 (3006,105,202,'2026-10-07 13:00:00',200,160),
	 (3007,105,202,'2026-10-03 10:00:00',250,160),
	 (3008,108,201,'2026-10-10 13:00:00',150,180),
	 (3009,105,203,'2026-10-08 13:00:00',200,200),
	 (3010,103,205,'2026-10-07 22:00:00',350,190);

INSERT INTO public.orders (order_id,customer_id,show_id,booking_date,ticket_quantity,status,order_amount) VALUES
	 (5001,1486,3035,'2026-10-10 13:00:00',1,'Confirmed',350),
	 (5002,1206,3322,'2026-10-04 05:00:00',5,'Confirmed',750),
	 (5003,1080,3143,'2026-10-01 10:00:00',1,'Confirmed',250),
	 (5004,1358,3201,'2026-10-06 12:00:00',5,'Confirmed',1750),
	 (5005,1342,3223,'2026-10-08 06:00:00',1,'Confirmed',200),
	 (5006,1255,3062,'2026-10-09 20:00:00',1,'Confirmed',250),
	 (5007,1454,3086,'2026-09-29 05:00:00',3,'Confirmed',450),
	 (5008,1234,3140,'2026-10-08 03:00:00',5,'Confirmed',1000),
	 (5009,1346,3189,'2026-10-09 04:00:00',2,'Confirmed',500),
	 (5010,1024,3380,'2026-10-10 10:00:00',5,'Confirmed',1250);


INSERT INTO public.payments (payment_id,order_id,payment_method,payment_amount,payment_status) VALUES
	 ('P5001',5001,'Debit Card',350,'Paid'),
	 ('P5002',5002,'Credit Card',750,'Paid'),
	 ('P5003',5003,'Debit Card',250,'Paid'),
	 ('P5004',5004,'UPI',1750,'Paid'),
	 ('P5005',5005,'Credit Card',200,'Paid'),
	 ('P5006',5006,'Debit Card',250,'Paid'),
	 ('P5007',5007,'Wallet',450,'Paid'),
	 ('P5008',5008,'Credit Card',1000,'Paid'),
	 ('P5009',5009,'Credit Card',500,'Paid'),
	 ('P5010',5010,'UPI',1250,'Paid');


INSERT INTO public.tickets (ticket_id,order_id,seat_category,ticket_price) VALUES
	 ('T5001-1',5001,'Premium',350),
	 ('T5002-1',5002,'Regular',150),
	 ('T5002-2',5002,'Recliner',150),
	 ('T5002-3',5002,'Recliner',150),
	 ('T5002-4',5002,'Recliner',150),
	 ('T5002-5',5002,'Recliner',150),
	 ('T5003-1',5003,'Recliner',250),
	 ('T5004-1',5004,'Premium',350),
	 ('T5004-2',5004,'Recliner',350),
	 ('T5004-3',5004,'Regular',350);



/* ---------------------------------------------------------------------
 3  VERIFICACIÓN RÁPIDA DE LA CARGA
 */ 
select 'cinema' as tabla, count (*) as total_registros from cinemas
union all select 'customer' as tabla, count (*) as total_registros from customers
union all select 'movie' as tabla, count (*) as total_registros from movies
union all select 'order' as tabla, count (*) as total_registros from orders
union all select 'payment' as tabla, count (*) as total_registros from payments 
union all select 'show' as tabla, count (*) as total_registros from shows 
union all select 'ticket' as tabla, count (*) as total_registros from tickets
;
