# Pruebas de calidad de datos

En esta carpeta estan las pruebas que se hicieron para revisar la calidad de los datos en las tres bases del proyecto: jardineria (origen), staging_jardineria y datamart_jardineria.

Cada script guarda las pruebas en una tabla temporal y al final muestra una fila por prueba con estas columnas:

- id_prueba: P para origen, S para staging y D para data mart
- dimension: que tipo de calidad se revisa
- prueba: que se revisa
- tabla: donde se revisa
- registros: cuantos registros tienen el problema
- resultado: OK si no hay problemas, FALLA si es un problema que dana el analisis y ADVERTENCIA si es algo que se debe saber pero no dana el analisis
- accion: que se hizo para corregirlo

Despues muestra un resumen con cuantas pruebas quedaron en OK, ADVERTENCIA y FALLA.

## Dimensiones de calidad que se revisan

- Completitud: que los campos obligatorios no esten vacios
- Unicidad: que no haya registros repetidos
- Integridad referencial: que cada llave apunte a un registro que existe
- Validez: que las cantidades, precios, estados y fechas tengan valores que tengan sentido
- Consistencia: que los datos no se contradigan, por ejemplo fechas de entrega antes del pedido o totales que no son cantidad por precio
- Formato: tildes danadas, espacios de mas y paises en otro idioma
- Cobertura: productos o categorias que no tienen ventas
- Conciliacion: que el numero de registros, las unidades y el total vendido sean iguales entre el origen valido, staging y el data mart

## Resultados

- Origen (jardineria): 33 pruebas, 16 OK, 10 advertencias y 7 fallas
- Staging: 22 pruebas, 20 OK, 2 advertencias y 0 fallas
- Data mart: 25 pruebas, 24 OK, 1 advertencia y 0 fallas

Las 7 fallas del origen se corrigieron asi:

- Pedidos con cliente que no existe (5) y lineas de esos pedidos o de pedidos que no existen (33): se excluyen al cargar staging
- Tildes danadas (43 registros), nombres con espacios de mas (54) y paises en ingles (34): se corrigen en staging con fn_limpiar_texto y un CASE
- Cliente repetido (Lasas S.A. con id 5 y 11): se unifica en el data mart con la tabla mapa_cliente

El detalle de cada prueba esta en la carpeta resultados.
