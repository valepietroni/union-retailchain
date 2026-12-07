# RetailChain — UNION y UNION ALL

**Autora:** Valentina Pietroni  
**Motor:** SQL Server, mediante SQL Server Management Studio (SSMS)  
**Repositorio requerido:** `union-retailchain` (público)

## Objetivo y archivos

Consolidar el inventario de las sucursales Norte y Sur para obtener un catálogo sin filas duplicadas y una auditoría que conserve todos los registros de stock.

- `schema.sql`: crea la base `RetailChain_DB`, las dos tablas y los 14 registros de prueba.
- `soluciones.sql`: catálogo con UNION, auditoría con UNION ALL, resumen de stock y comparación de conteos.
- `README.md`: instrucciones e interpretación de los resultados.

## Cómo ejecutar

1. Conectarse a SQL Server desde SSMS.
2. Abrir y ejecutar completo `schema.sql`. Se necesita permiso para crear la base si todavía no existe. Si se repite, elimina y reconstruye únicamente las dos tablas de inventario de esta práctica dentro de `RetailChain_DB`.
3. Abrir y ejecutar completo `soluciones.sql`. Este archivo solo consulta datos.

La base de esta práctica es independiente de `Ventas_Tech_DB` y `MiniStore_DB`.

## Validación realizada

El 6 de diciembre de 2026 se ejecutaron `schema.sql` y `soluciones.sql` en SQL Server Express sin errores. Se confirmaron 7 registros por sucursal, 11 filas en el catálogo, 14 en la auditoría, 200 unidades totales y los conteos comparativos 11/14. Estos resultados corresponden a los datos de prueba suministrados.

## 1. ¿Cuántas filas devuelve cada consulta y por qué?

Cada sucursal tiene 7 registros. La consulta 1 devuelve **11 filas** con UNION y la consulta 2 devuelve **14 filas** con UNION ALL.

El catálogo selecciona `id_producto`, `nombre_producto` y `categoria`. Esas tres columnas coinciden para los siguientes productos en ambas sucursales, por lo que UNION conserva una sola fila de cada uno:

| ID | Producto | Categoría |
|---:|---|---|
| 103 | Monitor 4K 27" | Computación |
| 104 | Teclado Mecánico | Accesorios |
| 106 | SSD Externo 1TB | Almacenamiento |

Por eso, el catálogo contiene **14 − 3 = 11 filas**. Las webcams con IDs **107 y 111** no se fusionan: tienen el mismo nombre, pero IDs distintos. No se supone que el nombre sea una clave única.

La auditoría usa UNION ALL, incluye `stock` y agrega `sucursal` para identificar la procedencia. Conserva los **14 registros**. Su resumen devuelve **200 unidades**, repartidas en 100 de Norte y 100 de Sur. Contar registros con COUNT(*) no es lo mismo que sumar unidades con SUM(stock).

La consulta 3 compara UNION y UNION ALL usando **exactamente las mismas tres columnas del catálogo**. Devuelve los valores 11 y 14, respectivamente.

**El duplicado se define por todas las columnas seleccionadas.** Si el catálogo incluyera stock, UNION no eliminaría ninguno de los productos compartidos: el monitor tiene 5 unidades en Norte y 3 en Sur; el teclado, 20 y 18; el SSD, 10 y 7. Las filas ya no serían idénticas y ambos operadores devolverían 14 filas. Agregar la sucursal también impediría que esas filas coincidieran. UNION no suma los stocks ni elimina duplicados únicamente por ID.

### Resultados esperados al ejecutar soluciones.sql

| Resultado | Filas del resultado | Contenido esperado |
|---|---:|---|
| Catálogo UNION | 11 | IDs 101 a 111 |
| Auditoría UNION ALL | 14 | Los 7 registros de cada sucursal |
| Resumen de auditoría | 1 | registros_de_stock = 14; unidades_totales = 200 |
| Conteo UNION | 1 | filas_union = 11 |
| Conteo UNION ALL | 1 | filas_union_all = 14 |

## 2. ¿Por qué UNION ALL suele ser más eficiente?

UNION ALL combina los resultados sin eliminar duplicados. UNION debe comprobar además qué filas completas se repiten, normalmente mediante una ordenación o una operación hash, según el plan de ejecución. Ese trabajo adicional puede consumir más CPU y memoria, y llegar a usar espacio temporal.

Por eso UNION ALL suele requerir menos recursos cuando no hace falta deduplicar. El rendimiento concreto depende del volumen, los índices y el plan elegido; un ORDER BY final también puede añadir trabajo en cualquiera de las dos consultas.

## 3. ¿En qué otros casos de negocio usaría cada operador?

**UNION:**

- Unificar listas de contactos para una campaña de correo, seleccionando el mismo email normalizado y evitando enviar dos veces a la misma dirección.
- Crear una lista de pacientes atendidos por dos clínicas que compartan un identificador único, seleccionando ese identificador para contar a cada persona una sola vez.

**UNION ALL:**

- Consolidar movimientos bancarios de varios meses. Dos operaciones con el mismo importe y fecha pueden ser distintas y deben conservarse, junto con su identificador y procedencia.
- Reunir registros de acceso de varios servidores. Las repeticiones pueden representar eventos reales; eliminarlas reduciría incorrectamente el volumen de actividad.

En cada caso hay que definir qué identifica un registro y comprobar la calidad de los datos. UNION elimina coincidencias exactas de las columnas seleccionadas, no resuelve por sí solo diferencias de nombres, emails o identificadores.

## 4. ¿Qué pasa si las columnas no coinciden en número o tipo?

Ambos SELECT deben tener **la misma cantidad de columnas**, en posiciones que representen los mismos datos, y con tipos compatibles. Los nombres de las columnas pueden ser diferentes: la combinación se hace por posición y los encabezados del resultado se toman del primer SELECT.

- Si un SELECT devuelve tres columnas y el otro cuatro, SQL Server devuelve un error indicando que las consultas combinadas con UNION deben tener igual número de expresiones en sus listas de selección.
- Si los tipos no admiten una conversión compatible, SQL Server puede devolver un error de incompatibilidad de tipos o de conversión. Por ejemplo, al combinar una columna INT con el texto 'Laptop', puede intentar convertir ese texto a INT y fallar.
- Si los tipos son compatibles, SQL Server puede convertirlos implícitamente; por ejemplo, INT y DECIMAL. No toda diferencia de tipos genera un error.

Cuando corresponde, CAST permite convertir explícitamente las columnas a un tipo común. No debe utilizarse para ocultar que las columnas representan conceptos diferentes. También se debe respetar el orden: combinar ID con precio puede ser técnicamente posible y, aun así, producir un resultado incorrecto para el negocio.

En las consultas de esta entrega, ambas partes tienen columnas compatibles y el ORDER BY está al final de la operación completa.
