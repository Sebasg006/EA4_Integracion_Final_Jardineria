# Proyecto integrador Bases de Datos II - Jardineria

Repositorio con todas las actividades del curso Bases de Datos II de la Institucion Universitaria Digital de Antioquia, el proyecto toma la base de datos Jardineria, la pasa a una base de datos Staging y despues a un data mart de ventas con modelo estrella, y al final se revisa la calidad de los datos en cada paso.

- Estudiante: Sebastian Giraldo Anaya
- Docente: Carolina Marquez Narvaez
- Curso: PREICA2602B020061
- Motor: MySQL 8.0 (MySQL Workbench)

## Actividades

**EA1 Modelo estrella:** diseno del data mart de ventas con la tabla de hechos hechos_ventas y las dimensiones tiempo, producto, cliente, empleado y estado del pedido, el grano es una linea de detalle_pedido.

**EA2 Staging:** se analizan los datos de Jardineria y se pasan a la base staging_jardineria, en el camino se quitan los pedidos y lineas sin cliente o sin pedido, se arreglan las tildes danadas y los espacios de mas con la funcion fn_limpiar_texto y se traducen los paises que estaban en ingles.

**EA3 ETL y data mart:** el script 04 crea la base datamart_jardineria con el modelo estrella y la carga desde staging, en la transformacion se unifica el cliente repetido (Lasas S.A. con id 5 y 11), se calcula la llave de tiempo AAAAMMDD, el semestre y el dia de la semana, se calcula el margen de cada producto y el total de cada venta, y se marca si el estado del pedido cuenta como venta. El script 05 tiene las consultas para el producto mas vendido, la categoria con mas productos, el anio con mas ventas y otras consultas por pais, empleado y estado. El informe del proceso ETL esta en la carpeta informe.

**Pruebas de calidad:** hay un script de pruebas para cada base de datos (origen, staging y data mart), cada prueba dice que revisa, cuantos registros tienen el problema, si el resultado es OK, ADVERTENCIA o FALLA y que se hizo para corregirlo. Las pruebas revisan completitud, unicidad, integridad referencial, validez, consistencia, formato, cobertura y conciliacion de totales entre las bases.

## Orden para ejecutar

Primero se ejecuta el script 01_CreacionJardineria_MySQL.sql, despues 02_Analisis_Origen_Jardineria.sql y 03_Staging_Jardineria.sql que estan en la carpeta EA2_Staging/scripts, luego 04_DataMart_Jardineria.sql y 05_Consultas_Negocio.sql que estan en la carpeta EA3_ETL_DataMart/scripts, y al final las pruebas de la carpeta pruebas_calidad en orden, 01_Pruebas_Calidad_Origen.sql, 02_Pruebas_Calidad_Staging.sql y 03_Pruebas_Calidad_DataMart.sql.
