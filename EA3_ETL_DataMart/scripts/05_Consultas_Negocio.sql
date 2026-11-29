USE datamart_jardineria;


SELECT p.codigo_producto, p.nombre_producto, SUM(h.cantidad) AS unidades_vendidas
FROM hechos_ventas h
JOIN dim_producto p ON p.id_producto = h.id_producto
GROUP BY p.codigo_producto, p.nombre_producto
ORDER BY unidades_vendidas DESC
LIMIT 10;


SELECT categoria, COUNT(*) AS productos
FROM dim_producto
GROUP BY categoria
ORDER BY productos DESC;


SELECT t.anio, SUM(h.total_venta) AS total_vendido, COUNT(DISTINCT h.id_pedido_origen) AS pedidos, SUM(h.cantidad) AS unidades
FROM hechos_ventas h
JOIN dim_tiempo t ON t.id_tiempo = h.id_tiempo
GROUP BY t.anio
ORDER BY total_vendido DESC;


SELECT t.anio, SUM(h.total_venta) AS total_vendido_sin_rechazados
FROM hechos_ventas h
JOIN dim_tiempo t ON t.id_tiempo = h.id_tiempo
JOIN dim_estado_pedido e ON e.id_estado = h.id_estado
WHERE e.es_venta_efectiva = 1
GROUP BY t.anio
ORDER BY total_vendido_sin_rechazados DESC;


SELECT p.categoria, SUM(h.cantidad) AS unidades, SUM(h.total_venta) AS total_vendido
FROM hechos_ventas h
JOIN dim_producto p ON p.id_producto = h.id_producto
GROUP BY p.categoria
ORDER BY total_vendido DESC;


SELECT c.pais, COUNT(DISTINCT c.id_cliente) AS clientes, SUM(h.total_venta) AS total_vendido
FROM hechos_ventas h
JOIN dim_cliente c ON c.id_cliente = h.id_cliente
GROUP BY c.pais
ORDER BY total_vendido DESC;


SELECT e.nombre_completo, e.ciudad_oficina, SUM(h.total_venta) AS total_vendido
FROM hechos_ventas h
JOIN dim_empleado e ON e.id_empleado = h.id_empleado
GROUP BY e.nombre_completo, e.ciudad_oficina
ORDER BY total_vendido DESC;


SELECT es.estado, COUNT(DISTINCT h.id_pedido_origen) AS pedidos, SUM(h.total_venta) AS total
FROM hechos_ventas h
JOIN dim_estado_pedido es ON es.id_estado = h.id_estado
GROUP BY es.estado;
