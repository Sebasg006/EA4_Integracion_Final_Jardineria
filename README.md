# Proyecto integrador Bases de Datos II - Jardineria

Repositorio con todas las actividades del curso Bases de Datos II de la Institucion Universitaria Digital de Antioquia, el proyecto toma la base de datos Jardineria, la pasa a una base de datos Staging y despues a un data mart de ventas con modelo estrella, y al final se revisa la calidad de los datos en cada paso.

- Estudiante: Sebastian Giraldo Anaya
- Grupo: 9
- Docente: Carolina Marquez Narvaez
- Curso: PREICA2602B020061
- Motor: MySQL 8.0 (MySQL Workbench)

## Estructura de carpetas

```
EA4_Integracion_Final_Jardineria/
├── README.md
├── EA1_Modelo_Estrella/
│   ├── informe/        Informe de la EA1 (PDF)
│   └── diagramas/      Imagen del modelo estrella
├── EA2_Staging/
│   ├── scripts/        01 creacion de Jardineria, 02 analisis del origen, 03 Staging
│   │   └── original/   Script original de la tarea (SQL Server)
│   ├── backups/        BK de jardineria y de staging_jardineria
│   ├── capturas/       Capturas de la ejecucion en MySQL Workbench
│   └── informe/        Informe de la EA2 (PDF)
├── EA3_ETL_DataMart/
│   ├── scripts/        04 creacion y carga del data mart, 05 consultas de negocio
│   ├── backups/        BK de datamart_jardineria
│   └── informe/        Informe de la EA3 (PDF)
└── pruebas_calidad/
    ├── 01_Pruebas_Calidad_Origen.sql
    ├── 02_Pruebas_Calidad_Staging.sql
    ├── 03_Pruebas_Calidad_DataMart.sql
    └── resultados/     Resultado de cada prueba en CSV
```

## Actividades

**EA1 Modelo estrella:** diseno del data mart de ventas con la tabla de hechos hechos_ventas y las dimensiones tiempo, producto, cliente, empleado y estado del pedido, el grano es una linea de detalle_pedido.

**EA2 Staging:** se analizan los datos de Jardineria y se pasan a la base staging_jardineria, en el camino se quitan los pedidos y lineas sin cliente o sin pedido, se arreglan las tildes danadas y los espacios de mas con la funcion fn_limpiar_texto y se traducen los paises que estaban en ingles.

**EA3 ETL y data mart:** el script 04 crea la base datamart_jardineria con el modelo estrella y la carga desde staging, en la transformacion se unifica el cliente repetido (Lasas S.A. con id 5 y 11), se calcula la llave de tiempo AAAAMMDD, el semestre y el dia de la semana, se calcula el margen de cada producto y el total de cada venta, y se marca si el estado del pedido cuenta como venta. El script 05 tiene las consultas para el producto mas vendido, la categoria con mas productos, el anio con mas ventas y otras consultas por pais, empleado y estado. El informe del proceso ETL esta en la carpeta informe.

**Pruebas de calidad:** hay un script de pruebas para cada base de datos (origen, staging y data mart), cada prueba dice que revisa, cuantos registros tienen el problema, si el resultado es OK, ADVERTENCIA o FALLA y que se hizo para corregirlo. Las pruebas revisan completitud, unicidad, integridad referencial, validez, consistencia, formato, cobertura y conciliacion de totales entre las bases.

## Orden para ejecutar

1. `EA2_Staging/scripts/01_CreacionJardineria_MySQL.sql`
2. `EA2_Staging/scripts/02_Analisis_Origen_Jardineria.sql`
3. `EA2_Staging/scripts/03_Staging_Jardineria.sql`
4. `EA3_ETL_DataMart/scripts/04_DataMart_Jardineria.sql`
5. `EA3_ETL_DataMart/scripts/05_Consultas_Negocio.sql`
6. `pruebas_calidad/01_Pruebas_Calidad_Origen.sql`
7. `pruebas_calidad/02_Pruebas_Calidad_Staging.sql`
8. `pruebas_calidad/03_Pruebas_Calidad_DataMart.sql`

Tambien se pueden restaurar los BK de las carpetas backups con Data Import de MySQL Workbench.

## Resultados principales

- Origen: 33 pruebas, 16 OK, 10 advertencias y 7 fallas (tildes danadas, espacios de mas, paises en ingles, cliente repetido y pedidos o lineas sin relacion)
- Staging: 22 pruebas, 20 OK y 2 advertencias, las fallas del origen ya no aparecen
- Data mart: 25 pruebas, 24 OK y 1 advertencia (productos que nunca se vendieron)
- Ventas en el data mart: 285 lineas, 8037 unidades y 206523 de total vendido, iguales en staging y en el data mart
- Producto mas vendido: Thymus Vulgaris con 961 unidades
- Categoria con mas productos: Ornamentales con 154
- Anio con mas ventas: 2008 con 112030 (94131 sin contar los pedidos rechazados)
