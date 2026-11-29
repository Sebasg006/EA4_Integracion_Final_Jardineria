USE staging_jardineria;

DROP TEMPORARY TABLE IF EXISTS resultado_pruebas;
CREATE TEMPORARY TABLE resultado_pruebas (
  id_prueba   VARCHAR(5)   NOT NULL,
  dimension   VARCHAR(25)  NOT NULL,
  prueba      VARCHAR(120) NOT NULL,
  tabla       VARCHAR(40)  NOT NULL,
  registros   INT          NOT NULL,
  critica     TINYINT(1)   NOT NULL,
  accion      VARCHAR(160) NOT NULL
);

INSERT INTO resultado_pruebas VALUES
('S01', 'Completitud', 'Campos obligatorios vacios en stg_producto', 'stg_producto',
  (SELECT COUNT(*) FROM stg_producto WHERE TRIM(nombre_producto) = '' OR TRIM(categoria) = '' OR precio_venta IS NULL), 1,
  'Ninguna'),
('S02', 'Completitud', 'Campos obligatorios vacios en stg_cliente', 'stg_cliente',
  (SELECT COUNT(*) FROM stg_cliente WHERE TRIM(nombre_cliente) = '' OR TRIM(ciudad) = '' OR pais IS NULL OR id_empleado_rep_ventas IS NULL), 1,
  'Ninguna'),
('S03', 'Completitud', 'Campos obligatorios vacios en stg_pedido', 'stg_pedido',
  (SELECT COUNT(*) FROM stg_pedido WHERE fecha_pedido IS NULL OR TRIM(estado) = ''), 1,
  'Ninguna'),
('S04', 'Unicidad', 'Clientes repetidos con el mismo nombre, contacto y ciudad', 'stg_cliente',
  (SELECT COALESCE(SUM(veces - 1), 0) FROM (SELECT COUNT(*) AS veces FROM stg_cliente GROUP BY nombre_cliente, nombre_contacto, ciudad HAVING COUNT(*) > 1) x), 0,
  'Se unifica en el data mart (cliente 11 pasa a ser el 5)'),
('S05', 'Unicidad', 'Lineas repetidas del mismo pedido y producto', 'stg_detalle_pedido',
  (SELECT COUNT(*) - COUNT(DISTINCT id_pedido, id_producto) FROM stg_detalle_pedido), 1,
  'Ninguna, es la llave primaria'),
('S06', 'Integridad', 'Pedidos con cliente que no esta en staging', 'stg_pedido',
  (SELECT COUNT(*) FROM stg_pedido p LEFT JOIN stg_cliente c ON c.id_cliente = p.id_cliente WHERE c.id_cliente IS NULL), 1,
  'Ninguna, se corrigio al cargar staging'),
('S07', 'Integridad', 'Lineas con pedido que no esta en staging', 'stg_detalle_pedido',
  (SELECT COUNT(*) FROM stg_detalle_pedido d LEFT JOIN stg_pedido p ON p.id_pedido = d.id_pedido WHERE p.id_pedido IS NULL), 1,
  'Ninguna, se corrigio al cargar staging'),
('S08', 'Integridad', 'Lineas con producto que no esta en staging', 'stg_detalle_pedido',
  (SELECT COUNT(*) FROM stg_detalle_pedido d LEFT JOIN stg_producto p ON p.id_producto = d.id_producto WHERE p.id_producto IS NULL), 1,
  'Ninguna'),
('S09', 'Integridad', 'Clientes con representante que no esta en staging', 'stg_cliente',
  (SELECT COUNT(*) FROM stg_cliente c LEFT JOIN stg_empleado e ON e.id_empleado = c.id_empleado_rep_ventas WHERE e.id_empleado IS NULL), 1,
  'Ninguna'),
('S10', 'Integridad', 'Fechas de pedido que no estan en stg_tiempo', 'stg_pedido',
  (SELECT COUNT(*) FROM stg_pedido p LEFT JOIN stg_tiempo t ON t.fecha = p.fecha_pedido WHERE t.fecha IS NULL), 1,
  'Ninguna'),
('S11', 'Validez', 'Lineas con cantidad o precio menor o igual a cero', 'stg_detalle_pedido',
  (SELECT COUNT(*) FROM stg_detalle_pedido WHERE cantidad <= 0 OR precio_unidad <= 0), 1,
  'Ninguna'),
('S12', 'Validez', 'Pedidos con un estado que no es valido', 'stg_pedido',
  (SELECT COUNT(*) FROM stg_pedido WHERE estado NOT IN ('Entregado', 'Pendiente', 'Rechazado')), 1,
  'Ninguna'),
('S13', 'Consistencia', 'Lineas donde el total no es cantidad por precio', 'stg_detalle_pedido',
  (SELECT COUNT(*) FROM stg_detalle_pedido WHERE total_linea <> cantidad * precio_unidad), 1,
  'Ninguna'),
('S14', 'Consistencia', 'Fechas de stg_tiempo donde el anio, mes o dia no coinciden', 'stg_tiempo',
  (SELECT COUNT(*) FROM stg_tiempo WHERE anio <> YEAR(fecha) OR mes <> MONTH(fecha) OR dia <> DAY(fecha) OR trimestre <> QUARTER(fecha)), 1,
  'Ninguna'),
('S15', 'Consistencia', 'Pedidos con fecha esperada antes de la fecha del pedido', 'stg_pedido',
  (SELECT COUNT(*) FROM stg_pedido WHERE fecha_esperada < fecha_pedido), 0,
  'Se documenta, no se usa en el data mart'),
('S16', 'Formato', 'Textos con tildes danadas', 'varias',
  (SELECT (SELECT COUNT(*) FROM stg_producto WHERE CONCAT_WS(' ', nombre_producto, categoria, proveedor) LIKE '%Ã%' COLLATE utf8mb4_bin)
        + (SELECT COUNT(*) FROM stg_cliente WHERE CONCAT_WS(' ', nombre_cliente, nombre_contacto, ciudad, region, pais) LIKE '%Ã%' COLLATE utf8mb4_bin)
        + (SELECT COUNT(*) FROM stg_empleado WHERE CONCAT_WS(' ', nombre_completo, ciudad_oficina, pais_oficina) LIKE '%Ã%' COLLATE utf8mb4_bin)), 1,
  'Ninguna, se corrigio con fn_limpiar_texto'),
('S17', 'Formato', 'Textos con espacios de mas', 'varias',
  (SELECT (SELECT COUNT(*) FROM stg_producto WHERE nombre_producto <> TRIM(nombre_producto) OR nombre_producto LIKE '%  %')
        + (SELECT COUNT(*) FROM stg_cliente WHERE nombre_cliente <> TRIM(nombre_cliente) OR nombre_cliente LIKE '%  %')), 1,
  'Ninguna, se corrigio con fn_limpiar_texto'),
('S18', 'Formato', 'Paises de clientes escritos en ingles', 'stg_cliente',
  (SELECT COUNT(*) FROM stg_cliente WHERE pais IN ('Spain', 'USA', 'France', 'United Kingdom')), 1,
  'Ninguna, se tradujeron al cargar staging'),
('S19', 'Conciliacion', 'Diferencia de productos entre origen y staging', 'stg_producto',
  (SELECT ABS((SELECT COUNT(*) FROM jardineria.producto) - (SELECT COUNT(*) FROM stg_producto))), 1,
  'Ninguna'),
('S20', 'Conciliacion', 'Diferencia de lineas validas entre origen y staging', 'stg_detalle_pedido',
  (SELECT ABS((SELECT COUNT(*) FROM jardineria.detalle_pedido d JOIN jardineria.pedido p ON p.ID_pedido = d.ID_pedido JOIN jardineria.cliente c ON c.ID_cliente = p.ID_cliente)
            - (SELECT COUNT(*) FROM stg_detalle_pedido))), 1,
  'Ninguna'),
('S21', 'Conciliacion', 'Diferencia de unidades vendidas entre origen valido y staging', 'stg_detalle_pedido',
  (SELECT ABS((SELECT SUM(d.cantidad) FROM jardineria.detalle_pedido d JOIN jardineria.pedido p ON p.ID_pedido = d.ID_pedido JOIN jardineria.cliente c ON c.ID_cliente = p.ID_cliente)
            - (SELECT SUM(cantidad) FROM stg_detalle_pedido))), 1,
  'Ninguna'),
('S22', 'Conciliacion', 'Diferencia del total vendido entre origen valido y staging', 'stg_detalle_pedido',
  (SELECT ABS((SELECT SUM(d.cantidad * d.precio_unidad) FROM jardineria.detalle_pedido d JOIN jardineria.pedido p ON p.ID_pedido = d.ID_pedido JOIN jardineria.cliente c ON c.ID_cliente = p.ID_cliente)
            - (SELECT SUM(total_linea) FROM stg_detalle_pedido))), 1,
  'Ninguna');

SELECT id_prueba, dimension, prueba, tabla, registros,
       CASE WHEN registros = 0 THEN 'OK' WHEN critica = 1 THEN 'FALLA' ELSE 'ADVERTENCIA' END AS resultado,
       accion
FROM resultado_pruebas
ORDER BY id_prueba;

SELECT CASE WHEN registros = 0 THEN 'OK' WHEN critica = 1 THEN 'FALLA' ELSE 'ADVERTENCIA' END AS resultado,
       COUNT(*) AS pruebas
FROM resultado_pruebas
GROUP BY 1
ORDER BY 1;
