DROP DATABASE IF EXISTS datamart_jardineria;
CREATE DATABASE datamart_jardineria CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE datamart_jardineria;


CREATE TABLE dim_tiempo (
  id_tiempo   INT         NOT NULL,
  fecha       DATE        NOT NULL,
  anio        SMALLINT    NOT NULL,
  semestre    TINYINT     NOT NULL,
  trimestre   TINYINT     NOT NULL,
  mes         TINYINT     NOT NULL,
  nombre_mes  VARCHAR(15) NOT NULL,
  dia         TINYINT     NOT NULL,
  dia_semana  TINYINT     NOT NULL,
  nombre_dia  VARCHAR(15) NOT NULL,
  PRIMARY KEY (id_tiempo),
  UNIQUE KEY uq_fecha (fecha)
);

CREATE TABLE dim_producto (
  id_producto      INT           NOT NULL AUTO_INCREMENT,
  codigo_producto  VARCHAR(15)   NOT NULL,
  nombre_producto  VARCHAR(70)   NOT NULL,
  categoria        VARCHAR(50)   NOT NULL,
  proveedor        VARCHAR(50),
  precio_venta     DECIMAL(15,2) NOT NULL,
  precio_proveedor DECIMAL(15,2),
  margen_unitario  DECIMAL(15,2),
  PRIMARY KEY (id_producto),
  UNIQUE KEY uq_codigo_producto (codigo_producto)
);

CREATE TABLE dim_cliente (
  id_cliente        INT           NOT NULL AUTO_INCREMENT,
  id_cliente_origen INT           NOT NULL,
  nombre_cliente    VARCHAR(50)   NOT NULL,
  nombre_contacto   VARCHAR(61),
  ciudad            VARCHAR(50)   NOT NULL,
  region            VARCHAR(50),
  pais              VARCHAR(50)   NOT NULL,
  limite_credito    DECIMAL(15,2),
  PRIMARY KEY (id_cliente),
  UNIQUE KEY uq_cliente_origen (id_cliente_origen)
);

CREATE TABLE dim_empleado (
  id_empleado        INT          NOT NULL AUTO_INCREMENT,
  id_empleado_origen INT          NOT NULL,
  nombre_completo    VARCHAR(152) NOT NULL,
  puesto             VARCHAR(50),
  oficina            VARCHAR(10)  NOT NULL,
  ciudad_oficina     VARCHAR(30)  NOT NULL,
  pais_oficina       VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id_empleado),
  UNIQUE KEY uq_empleado_origen (id_empleado_origen)
);

CREATE TABLE dim_estado_pedido (
  id_estado         TINYINT     NOT NULL AUTO_INCREMENT,
  estado            VARCHAR(15) NOT NULL,
  es_venta_efectiva TINYINT(1)  NOT NULL,
  PRIMARY KEY (id_estado),
  UNIQUE KEY uq_estado (estado)
);

CREATE TABLE hechos_ventas (
  id_hecho_venta   BIGINT        NOT NULL AUTO_INCREMENT,
  id_tiempo        INT           NOT NULL,
  id_producto      INT           NOT NULL,
  id_cliente       INT           NOT NULL,
  id_empleado      INT           NOT NULL,
  id_estado        TINYINT       NOT NULL,
  id_pedido_origen INT           NOT NULL,
  numero_linea     SMALLINT      NOT NULL,
  cantidad         INT           NOT NULL,
  precio_unitario  DECIMAL(15,2) NOT NULL,
  total_venta      DECIMAL(17,2) NOT NULL,
  PRIMARY KEY (id_hecho_venta),
  UNIQUE KEY uq_linea_pedido (id_pedido_origen, id_producto),
  FOREIGN KEY (id_tiempo)   REFERENCES dim_tiempo (id_tiempo),
  FOREIGN KEY (id_producto) REFERENCES dim_producto (id_producto),
  FOREIGN KEY (id_cliente)  REFERENCES dim_cliente (id_cliente),
  FOREIGN KEY (id_empleado) REFERENCES dim_empleado (id_empleado),
  FOREIGN KEY (id_estado)   REFERENCES dim_estado_pedido (id_estado)
);


CREATE TABLE mapa_cliente (
  id_cliente_staging INT NOT NULL,
  id_cliente_unico   INT NOT NULL,
  PRIMARY KEY (id_cliente_staging)
);

INSERT INTO mapa_cliente (id_cliente_staging, id_cliente_unico)
SELECT c.id_cliente,
       (SELECT MIN(c2.id_cliente) FROM staging_jardineria.stg_cliente c2
        WHERE c2.nombre_cliente = c.nombre_cliente
          AND c2.ciudad = c.ciudad
          AND COALESCE(c2.nombre_contacto, '') = COALESCE(c.nombre_contacto, ''))
FROM staging_jardineria.stg_cliente c;


INSERT INTO dim_tiempo (id_tiempo, fecha, anio, semestre, trimestre, mes, nombre_mes, dia, dia_semana, nombre_dia)
SELECT CAST(DATE_FORMAT(t.fecha, '%Y%m%d') AS UNSIGNED),
       t.fecha, t.anio,
       CASE WHEN t.mes <= 6 THEN 1 ELSE 2 END,
       t.trimestre, t.mes, t.nombre_mes, t.dia,
       WEEKDAY(t.fecha) + 1,
       ELT(WEEKDAY(t.fecha) + 1, 'Lunes','Martes','Miercoles','Jueves','Viernes','Sabado','Domingo')
FROM staging_jardineria.stg_tiempo t;

INSERT INTO dim_producto (codigo_producto, nombre_producto, categoria, proveedor,
                          precio_venta, precio_proveedor, margen_unitario)
SELECT p.id_producto, p.nombre_producto, p.categoria, NULLIF(TRIM(p.proveedor), ''),
       p.precio_venta, p.precio_proveedor,
       p.precio_venta - p.precio_proveedor
FROM staging_jardineria.stg_producto p;

INSERT INTO dim_cliente (id_cliente_origen, nombre_cliente, nombre_contacto, ciudad, region, pais, limite_credito)
SELECT c.id_cliente, c.nombre_cliente, c.nombre_contacto, c.ciudad,
       NULLIF(TRIM(c.region), ''), COALESCE(NULLIF(TRIM(c.pais), ''), 'Sin pais'), c.limite_credito
FROM staging_jardineria.stg_cliente c
JOIN mapa_cliente m ON m.id_cliente_staging = c.id_cliente
WHERE m.id_cliente_unico = c.id_cliente;

INSERT INTO dim_empleado (id_empleado_origen, nombre_completo, puesto, oficina, ciudad_oficina, pais_oficina)
SELECT e.id_empleado, e.nombre_completo, e.puesto, e.codigo_oficina, e.ciudad_oficina, e.pais_oficina
FROM staging_jardineria.stg_empleado e;

INSERT INTO dim_estado_pedido (estado, es_venta_efectiva)
SELECT DISTINCT CONCAT(UPPER(LEFT(TRIM(estado), 1)), LOWER(SUBSTRING(TRIM(estado), 2))),
       CASE WHEN TRIM(estado) = 'Rechazado' THEN 0 ELSE 1 END
FROM staging_jardineria.stg_pedido;

INSERT INTO hechos_ventas (id_tiempo, id_producto, id_cliente, id_empleado, id_estado,
                           id_pedido_origen, numero_linea, cantidad, precio_unitario, total_venta)
SELECT t.id_tiempo, dp.id_producto, dc.id_cliente, de.id_empleado, es.id_estado,
       d.id_pedido, d.numero_linea, d.cantidad, d.precio_unidad,
       d.cantidad * d.precio_unidad
FROM staging_jardineria.stg_detalle_pedido d
JOIN staging_jardineria.stg_pedido p  ON p.id_pedido = d.id_pedido
JOIN staging_jardineria.stg_cliente c ON c.id_cliente = p.id_cliente
JOIN mapa_cliente m                   ON m.id_cliente_staging = c.id_cliente
JOIN dim_cliente dc                   ON dc.id_cliente_origen = m.id_cliente_unico
JOIN dim_empleado de                  ON de.id_empleado_origen = c.id_empleado_rep_ventas
JOIN dim_tiempo t                     ON t.fecha = p.fecha_pedido
JOIN dim_producto dp                  ON dp.codigo_producto = d.id_producto
JOIN dim_estado_pedido es             ON es.estado = TRIM(p.estado)
WHERE d.cantidad > 0 AND d.precio_unidad > 0;


SELECT 'dim_tiempo' AS tabla, (SELECT COUNT(*) FROM staging_jardineria.stg_tiempo) AS staging, (SELECT COUNT(*) FROM dim_tiempo) AS datamart
UNION ALL SELECT 'dim_producto', (SELECT COUNT(*) FROM staging_jardineria.stg_producto), (SELECT COUNT(*) FROM dim_producto)
UNION ALL SELECT 'dim_cliente', (SELECT COUNT(*) FROM staging_jardineria.stg_cliente), (SELECT COUNT(*) FROM dim_cliente)
UNION ALL SELECT 'dim_empleado', (SELECT COUNT(*) FROM staging_jardineria.stg_empleado), (SELECT COUNT(*) FROM dim_empleado)
UNION ALL SELECT 'dim_estado_pedido', (SELECT COUNT(DISTINCT estado) FROM staging_jardineria.stg_pedido), (SELECT COUNT(*) FROM dim_estado_pedido)
UNION ALL SELECT 'hechos_ventas', (SELECT COUNT(*) FROM staging_jardineria.stg_detalle_pedido), (SELECT COUNT(*) FROM hechos_ventas);

SELECT 'staging' AS base, SUM(cantidad) AS unidades, SUM(total_linea) AS total_vendido FROM staging_jardineria.stg_detalle_pedido
UNION ALL SELECT 'datamart', SUM(cantidad), SUM(total_venta) FROM hechos_ventas;

SELECT m.id_cliente_staging, m.id_cliente_unico, c.nombre_cliente
FROM mapa_cliente m JOIN staging_jardineria.stg_cliente c ON c.id_cliente = m.id_cliente_staging
WHERE m.id_cliente_staging <> m.id_cliente_unico;
