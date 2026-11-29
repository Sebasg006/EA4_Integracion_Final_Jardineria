
DROP DATABASE IF EXISTS staging_jardineria;
CREATE DATABASE staging_jardineria CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE staging_jardineria;


DELIMITER //
CREATE FUNCTION fn_limpiar_texto(texto VARCHAR(255))
RETURNS VARCHAR(255)
DETERMINISTIC NO SQL
BEGIN
  IF texto IS NULL THEN RETURN NULL; END IF;
  SET texto = REPLACE(texto, 'Ãƒâ€œ', 'Ó');
  SET texto = REPLACE(texto, 'ÃƒÂ§', 'ç');
  SET texto = REPLACE(texto, 'ÃƒÂ¨', 'è');
  SET texto = REPLACE(texto, 'Ã‚Âª', 'ª');
  SET texto = REPLACE(texto, 'Ã±', 'ñ');
  SET texto = REPLACE(texto, 'Ã³', 'ó');
  SET texto = REPLACE(texto, 'Ã¡', 'á');
  SET texto = REPLACE(texto, 'Ã©', 'é');
  SET texto = REPLACE(texto, 'Ãº', 'ú');
  SET texto = REPLACE(texto, 'Âº', 'º');
  SET texto = REPLACE(texto, 'Ãrbol', 'Árbol');
  SET texto = REPLACE(texto, 'Ã', 'í');
  WHILE INSTR(texto, '  ') > 0 DO
    SET texto = REPLACE(texto, '  ', ' ');
  END WHILE;
  RETURN TRIM(texto);
END //
DELIMITER ;


CREATE TABLE stg_producto (
  id_producto       VARCHAR(15)   NOT NULL,
  nombre_producto   VARCHAR(70)   NOT NULL,
  categoria         VARCHAR(50)   NOT NULL,
  proveedor         VARCHAR(50),
  cantidad_en_stock SMALLINT      NOT NULL,
  precio_venta      DECIMAL(15,2) NOT NULL,
  precio_proveedor  DECIMAL(15,2),
  fecha_carga       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_producto)
);

CREATE TABLE stg_cliente (
  id_cliente             INT           NOT NULL,
  nombre_cliente         VARCHAR(50)   NOT NULL,
  nombre_contacto        VARCHAR(61),
  ciudad                 VARCHAR(50)   NOT NULL,
  region                 VARCHAR(50),
  pais                   VARCHAR(50),
  limite_credito         DECIMAL(15,2),
  id_empleado_rep_ventas INT,
  fecha_carga            DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_cliente)
);

CREATE TABLE stg_empleado (
  id_empleado     INT          NOT NULL,
  nombre_completo VARCHAR(152) NOT NULL,
  puesto          VARCHAR(50),
  id_jefe         INT,
  codigo_oficina  VARCHAR(10)  NOT NULL,
  ciudad_oficina  VARCHAR(30)  NOT NULL,
  pais_oficina    VARCHAR(50)  NOT NULL,
  fecha_carga     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_empleado)
);

CREATE TABLE stg_pedido (
  id_pedido      INT         NOT NULL,
  fecha_pedido   DATE        NOT NULL,
  fecha_esperada DATE        NOT NULL,
  fecha_entrega  DATE,
  estado         VARCHAR(15) NOT NULL,
  id_cliente     INT         NOT NULL,
  fecha_carga    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_pedido)
);

CREATE TABLE stg_detalle_pedido (
  id_pedido     INT           NOT NULL,
  id_producto   VARCHAR(15)   NOT NULL,
  numero_linea  SMALLINT      NOT NULL,
  cantidad      INT           NOT NULL,
  precio_unidad DECIMAL(15,2) NOT NULL,
  total_linea   DECIMAL(15,2) NOT NULL,
  fecha_carga   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_pedido, id_producto)
);

CREATE TABLE stg_tiempo (
  fecha       DATE        NOT NULL,
  anio        SMALLINT    NOT NULL,
  trimestre   TINYINT     NOT NULL,
  mes         TINYINT     NOT NULL,
  nombre_mes  VARCHAR(15) NOT NULL,
  dia         TINYINT     NOT NULL,
  fecha_carga DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (fecha)
);



INSERT INTO stg_producto (id_producto, nombre_producto, categoria, proveedor,
                          cantidad_en_stock, precio_venta, precio_proveedor)
SELECT p.ID_producto,
       fn_limpiar_texto(p.nombre),
       fn_limpiar_texto(c.Desc_Categoria),
       fn_limpiar_texto(p.proveedor),
       p.cantidad_en_stock, p.precio_venta, p.precio_proveedor
FROM jardineria.producto p
JOIN jardineria.Categoria_producto c ON c.Id_Categoria = p.Categoria;


INSERT INTO stg_cliente (id_cliente, nombre_cliente, nombre_contacto, ciudad, region,
                         pais, limite_credito, id_empleado_rep_ventas)
SELECT c.ID_cliente,
       fn_limpiar_texto(c.nombre_cliente),
       fn_limpiar_texto(CONCAT_WS(' ', c.nombre_contacto, c.apellido_contacto)),
       fn_limpiar_texto(c.ciudad),
       fn_limpiar_texto(c.region),
       CASE c.pais WHEN 'Spain' THEN 'España'
                   WHEN 'USA' THEN 'EEUU'
                   WHEN 'France' THEN 'Francia'
                   WHEN 'United Kingdom' THEN 'Inglaterra'
                   ELSE fn_limpiar_texto(c.pais) END,
       c.limite_credito, c.ID_empleado_rep_ventas
FROM jardineria.cliente c;


INSERT INTO stg_empleado (id_empleado, nombre_completo, puesto, id_jefe,
                          codigo_oficina, ciudad_oficina, pais_oficina)
SELECT e.ID_empleado,
       fn_limpiar_texto(CONCAT_WS(' ', e.nombre, e.apellido1, NULLIF(e.apellido2, ''))),
       e.puesto, e.ID_jefe,
       o.Descripcion, fn_limpiar_texto(o.ciudad), fn_limpiar_texto(o.pais)
FROM jardineria.empleado e
JOIN jardineria.oficina o ON o.ID_oficina = e.ID_oficina;

INSERT INTO stg_pedido (id_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, id_cliente)
SELECT p.ID_pedido, p.fecha_pedido, p.fecha_esperada, p.fecha_entrega, p.estado, p.ID_cliente
FROM jardineria.pedido p
JOIN jardineria.cliente c ON c.ID_cliente = p.ID_cliente;


INSERT INTO stg_detalle_pedido (id_pedido, id_producto, numero_linea, cantidad, precio_unidad, total_linea)
SELECT d.ID_pedido, d.ID_producto, d.numero_linea, d.cantidad, d.precio_unidad,
       d.cantidad * d.precio_unidad
FROM jardineria.detalle_pedido d
JOIN stg_pedido p ON p.id_pedido = d.ID_pedido
JOIN jardineria.producto pr ON pr.ID_producto = d.ID_producto;


INSERT INTO stg_tiempo (fecha, anio, trimestre, mes, nombre_mes, dia)
SELECT DISTINCT fecha_pedido, YEAR(fecha_pedido), QUARTER(fecha_pedido), MONTH(fecha_pedido),
       ELT(MONTH(fecha_pedido), 'Enero','Febrero','Marzo','Abril','Mayo','Junio',
           'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
       DAY(fecha_pedido)
FROM stg_pedido;



SELECT 'producto' AS tabla,
       (SELECT COUNT(*) FROM jardineria.producto) AS origen,
       (SELECT COUNT(*) FROM stg_producto) AS staging
UNION ALL SELECT 'cliente', (SELECT COUNT(*) FROM jardineria.cliente), (SELECT COUNT(*) FROM stg_cliente)
UNION ALL SELECT 'empleado', (SELECT COUNT(*) FROM jardineria.empleado), (SELECT COUNT(*) FROM stg_empleado)
UNION ALL SELECT 'pedido', (SELECT COUNT(*) FROM jardineria.pedido), (SELECT COUNT(*) FROM stg_pedido)
UNION ALL SELECT 'detalle_pedido', (SELECT COUNT(*) FROM jardineria.detalle_pedido), (SELECT COUNT(*) FROM stg_detalle_pedido)
UNION ALL SELECT 'tiempo (fechas distintas)', (SELECT COUNT(DISTINCT fecha_pedido) FROM jardineria.pedido), (SELECT COUNT(*) FROM stg_tiempo);


SELECT 'pedidos con cliente inexistente' AS descripcion, COUNT(*) AS registros
FROM jardineria.pedido p WHERE p.ID_cliente NOT IN (SELECT ID_cliente FROM jardineria.cliente)
UNION ALL
SELECT 'lineas de detalle con pedido inexistente o de cliente inexistente', COUNT(*)
FROM jardineria.detalle_pedido d WHERE d.ID_pedido NOT IN (SELECT id_pedido FROM stg_pedido);


SELECT 'origen' AS base, SUM(d.cantidad) AS unidades, SUM(d.cantidad * d.precio_unidad) AS total_vendido
FROM jardineria.detalle_pedido d
JOIN jardineria.pedido p ON p.ID_pedido = d.ID_pedido
JOIN jardineria.cliente c ON c.ID_cliente = p.ID_cliente
UNION ALL
SELECT 'staging', SUM(cantidad), SUM(total_linea) FROM stg_detalle_pedido;


SELECT 'stg_producto' AS tabla, COUNT(*) AS con_error FROM stg_producto WHERE nombre_producto LIKE '%Ã%' COLLATE utf8mb4_bin OR categoria LIKE '%Ã%' COLLATE utf8mb4_bin
UNION ALL SELECT 'stg_cliente', COUNT(*) FROM stg_cliente WHERE nombre_cliente LIKE '%Ã%' COLLATE utf8mb4_bin OR nombre_contacto LIKE '%Ã%' COLLATE utf8mb4_bin OR region LIKE '%Ã%' COLLATE utf8mb4_bin
UNION ALL SELECT 'stg_empleado', COUNT(*) FROM stg_empleado WHERE nombre_completo LIKE '%Ã%' COLLATE utf8mb4_bin OR pais_oficina LIKE '%Ã%' COLLATE utf8mb4_bin;


SELECT COUNT(*) AS lineas_sin_relacion
FROM stg_detalle_pedido d
LEFT JOIN stg_pedido p   ON p.id_pedido = d.id_pedido
LEFT JOIN stg_producto pr ON pr.id_producto = d.id_producto
LEFT JOIN stg_tiempo t   ON t.fecha = p.fecha_pedido
WHERE p.id_pedido IS NULL OR pr.id_producto IS NULL OR t.fecha IS NULL;


SELECT * FROM stg_producto WHERE id_producto IN ('22225','30310','OR-152','FR-54');
SELECT * FROM stg_cliente WHERE id_cliente IN (10, 25, 26, 31);
SELECT * FROM stg_empleado WHERE id_empleado IN (1, 2, 4, 12);
SELECT * FROM stg_tiempo ORDER BY fecha LIMIT 10;
