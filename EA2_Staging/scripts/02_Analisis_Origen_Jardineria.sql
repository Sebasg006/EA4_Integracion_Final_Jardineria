USE jardineria;


SELECT 'oficina' AS tabla, COUNT(*) AS registros FROM oficina
UNION ALL SELECT 'empleado', COUNT(*) FROM empleado
UNION ALL SELECT 'Categoria_producto', COUNT(*) FROM Categoria_producto
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL SELECT 'pedido', COUNT(*) FROM pedido
UNION ALL SELECT 'producto', COUNT(*) FROM producto
UNION ALL SELECT 'detalle_pedido', COUNT(*) FROM detalle_pedido
UNION ALL SELECT 'pago', COUNT(*) FROM pago;


SELECT p.ID_pedido, p.ID_cliente
FROM pedido p LEFT JOIN cliente c ON c.ID_cliente = p.ID_cliente
WHERE c.ID_cliente IS NULL;


SELECT d.ID_pedido, COUNT(*) AS lineas
FROM detalle_pedido d LEFT JOIN pedido p ON p.ID_pedido = d.ID_pedido
WHERE p.ID_pedido IS NULL
GROUP BY d.ID_pedido;


SELECT pa.* FROM pago pa LEFT JOIN cliente c ON c.ID_cliente = pa.ID_cliente
WHERE c.ID_cliente IS NULL;


SELECT nombre_cliente, telefono, COUNT(*) AS veces, GROUP_CONCAT(ID_cliente) AS ids
FROM cliente GROUP BY nombre_cliente, telefono HAVING COUNT(*) > 1;


SELECT ID_cliente, fecha_pedido, estado, COUNT(*) AS veces, GROUP_CONCAT(ID_pedido) AS ids
FROM pedido GROUP BY ID_cliente, fecha_pedido, fecha_esperada, estado HAVING COUNT(*) > 1;

SELECT ID_pedido, fecha_pedido, fecha_esperada FROM pedido WHERE fecha_esperada < fecha_pedido;

SELECT ID_pedido, estado, fecha_entrega FROM pedido WHERE estado = 'Entregado' AND fecha_entrega IS NULL;

SELECT ID_pedido, estado, fecha_entrega FROM pedido WHERE estado <> 'Entregado' AND fecha_entrega IS NOT NULL;


SELECT 'oficina.pais' AS campo, COUNT(*) AS registros FROM oficina WHERE pais LIKE '%Ã%' COLLATE utf8mb4_bin
UNION ALL SELECT 'empleado.apellido1', COUNT(*) FROM empleado WHERE apellido1 LIKE '%Ã%' COLLATE utf8mb4_bin
UNION ALL SELECT 'cliente.nombre_cliente', COUNT(*) FROM cliente WHERE nombre_cliente LIKE '%Ã%' COLLATE utf8mb4_bin
UNION ALL SELECT 'producto.nombre', COUNT(*) FROM producto WHERE nombre LIKE '%Ã%' COLLATE utf8mb4_bin
UNION ALL SELECT 'Categoria_producto.Desc_Categoria', COUNT(*) FROM Categoria_producto WHERE Desc_Categoria LIKE '%Ã%' COLLATE utf8mb4_bin;


SELECT ID_producto, CONCAT('[', nombre, ']') AS nombre FROM producto WHERE nombre <> TRIM(nombre);


SELECT 'oficina' AS tabla, pais, COUNT(*) AS registros FROM oficina GROUP BY pais
UNION ALL SELECT 'cliente', pais, COUNT(*) FROM cliente GROUP BY pais;


SELECT 'Categoria_producto.descripcion_html' AS columna, SUM(descripcion_html IS NULL) AS nulos, COUNT(*) AS total FROM Categoria_producto
UNION ALL SELECT 'Categoria_producto.imagen', SUM(imagen IS NULL), COUNT(*) FROM Categoria_producto
UNION ALL SELECT 'cliente.linea_direccion2', SUM(linea_direccion2 IS NULL OR linea_direccion2 = ''), COUNT(*) FROM cliente
UNION ALL SELECT 'producto.dimensiones (vacias)', SUM(dimensiones = ''), COUNT(*) FROM producto
UNION ALL SELECT 'producto.descripcion (vacias)', SUM(descripcion = ''), COUNT(*) FROM producto
UNION ALL SELECT 'empleado.apellido2 (vacios)', SUM(apellido2 = ''), COUNT(*) FROM empleado;


SELECT COUNT(*) AS productos_sin_ventas FROM producto pr
WHERE NOT EXISTS (SELECT 1 FROM detalle_pedido d WHERE d.ID_producto = pr.ID_producto);
SELECT c.Desc_Categoria, COUNT(pr.ID_producto) AS productos
FROM Categoria_producto c LEFT JOIN producto pr ON pr.Categoria = c.Id_Categoria
GROUP BY c.Desc_Categoria;


SELECT COUNT(*) AS pagos, COUNT(DISTINCT ID_cliente) AS clientes_con_pago FROM pago;


SELECT estado, COUNT(*) AS pedidos FROM pedido GROUP BY estado;
