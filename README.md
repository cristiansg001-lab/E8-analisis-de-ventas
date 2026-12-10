# Analisis de ventas

Equipo E8 · Análisis de Datos Intermedio · Estud-IA (Capa 2)

## Brief v1

| Campo | Respuesta |
|---|---|
| Usuario y decisión | Un analista del equipo del proyecto usará el resultado para informar a los responsables comerciales de las loterías qué loterías tuvieron mayores ventas en el periodo estudiado.
| Pregunta | ¿Qué lotería tradicional registró el mayor valor de ventas acumulado en Colombia entre 2021 y 2025?
| Fuente con API |https://www.datos.gov.co/resource/2zg4-ahca.json?
| Qué representa una fila |Las ventas de una lotería en un mes y año determinados.
| Campo que la identifica |La combinación de `Loteria` + año + mes identifica cada registro.
| Cada cuánto se actualiza |Trimestral
| Dato a confirmar |Verificar que `Ventas` sea un valor numérico o convertirlo a número, y que la combinación `Loteria` + año + mes no tenga registros repetidos.
| Tres indicadores | 1. Valor acumulado de ventas por lotería entre 2021 y 2025. 2. Variación porcentual anual de las ventas por lotería. 3. Participación porcentual de cada lotería en el total de ventas del periodo.
| Terminó bien si… | La extracción termina sin error, trae registros de 2021 a 2025 y de más de una lotería, incluye los campos requeridos y permite calcular el total de ventas por lotería sin duplicar registros.
| No vamos a construir |Una predicción de ventas ni una recomendación basada en datos que no estén incluidos en la fuente.

## Contrato de datos

- Una fila es:
- La identifica:
- Si llega una fila repetida:
- Si falta un campo:

## Bitácora de decisiones

| Fecha | Decisión | Por qué |
|---|---|---|
| 2026-12-03 | Homologar seis pares de denominaciones de loterías | Se identificaron cambios de nombre en la fuente, principalmente desde octubre de 2024. Se agruparon las denominaciones anteriores y posteriores para mantener la continuidad del indicador entre 2021 y 2025. Se conservan los nombres originales en staging y se deja documentada esta decisión metodológica. |

| | | |

## Reglas del repositorio

- Es público: nada de datos personales, contraseñas, tokens ni llaves.
- Las credenciales van en un archivo `.env`, que Git ignora (ver `.gitignore`). `.env.example` muestra qué variables hacen falta, sin valores.
- Cada commit explica en su mensaje qué se decidió y por qué.

## Carga y staging

### Carga a BigQuery

| | |
|---|---|
| Bruto cargado | `data/raw/2zg4-ahca_2026-11-24_072949.json` |
| Tabla en BigQuery | `bruto.ventas_loterias` (todas las columnas como texto) |
| Traídas según `conteos.csv` | 3.173 |
| `COUNT(*)` en BigQuery | 3.173 |

### Staging: de dónde viene cada columna

Archivo: `sql/stg_ventas_loterias.sql` (vista `staging.stg_ventas_loterias`).

| Columna en el staging | Viene de (bruto) | Regla |
|---|---|---|
| id_fila | socrata_id | Identificador de la fila |
| socrata_creado | socrata_creado | Sin transformación |
| socrata_actualizado | socrata_actualizado | Sin transformación |
| socrata_version | socrata_version | Sin transformación |
| a_o | a_o | Sin transformación |
| mes | mes | Sin transformación |
| loteria | loteria | T2: TRIM y conversión a mayúsculas |
| ventas | ventas | T1: eliminar $, comas y espacios; convertir a NUMERIC. Vacíos y "-" quedan como NULL |
| archivo_origen | archivo_origen | Sin transformación |

### Conteo antes y después (`sql/controles_stg.sql`)

| Control | Bruto | Staging | ¿Es lo esperado? |
|---|---:|---:|---|
| Filas | 3.173 | 3.173 | Sí: staging conserva todas las filas |
| Ventas no convertidas | — | 119 | Sí: corresponden a valores vacíos o "-" |
| Loterías distintas | 34 | 25 | Sí: T2 normaliza variaciones de escritura |

## Mi consulta en 3 respuestas (S4)

Consulta: `sql/stg_ventas_loterias.sql`

**1. ¿Por qué el número de filas es igual en bruto y staging?**

Porque las transformaciones que hicimos no eliminaron filas. Convertimos los valores de ventas de texto a números y normalizamos los nombres de las loterías, conservando el total de registros.

**2. ¿Por qué usamos SAFE_CAST y qué pasó con las conversiones fallidas?**

Usamos SAFE_CAST para convertir las ventas a números sin que la consulta falle cuando encuentra un valor que no puede convertir. Los valores vacíos o con guion quedaron como NULL; fueron 119.

**3. ¿Qué pasaría si quitáramos la regla T2?**

Si quitáramos la regla T2, tendríamos la misma lotería registrada en diferentes categorías debido a variaciones en su escritura, por ejemplo, con mayúsculas o espacios. Esto podría dividir la información y afectar los análisis, como las sumas y los promedios de ventas.

## Mis controles (S7)

| Control | Esperado | De dónde sale | Salió | Estado |
|---|---:|---|---:|---|
| Completitud: ventas nulas | 119 | En bruto existen 119 valores '-' | 119 | OK |
| Unicidad: id_fila repetidos | 0 | Una fila por id_fila en la tabla de hechos S6 | 0 | OK |
| Consistencia: filas bruto menos staging | 0 | Staging conserva las 3.173 filas de bruto | 0 | OK |
| Oportunidad: meses desde el último periodo | ≤ 3 | Fuente con frecuencia trimestral | 6 | REVISAR |

**Prueba de funcionamiento:** cambié temporalmente la llave `id_fila` por la columna `a_o` en el control de unicidad. El resultado fue de 3.158 registros repetidos y el estado cambió a `REVISAR`. Después restauré `id_fila` y el control volvió a `OK`.

**Hallazgo:** la información llega hasta junio de 2026. Al 3 de diciembre de 2026 han transcurrido seis meses desde ese periodo, por lo que el control de oportunidad indica `REVISAR`.

## Mi indicador (S6)

**Pregunta:** ¿Qué lotería tradicional registró el mayor valor de ventas acumulado en Colombia entre 2021 y 2025?

**Indicador:** Suma de las ventas registradas por lotería, agrupadas por su nombre homologado, para el periodo 2021–2025.

**Granularidad:** Una fila del staging representa un registro individual publicado por Coljuegos.

**Llave:** `id_fila`.

**H1:** Se conserva un registro por cada `id_fila`, ya que los 3.173 identificadores son únicos y no presentan valores nulos.

**Homologación de nombres:** Se unificaron seis pares de denominaciones anteriores y posteriores para mantener la continuidad de los registros. Se conservaron los nombres originales en staging.

**Advertencia metodológica:** La homologación es una decisión metodológica basada en los cambios observados en los nombres reportados por la fuente, principalmente desde octubre de 2024. Los resultados deben interpretarse teniendo en cuenta este criterio.

### Controles

| Control | Esperado | Resultado | ¿Cuadra? |
|---|---:|---:|---|
| Filas en staging | 3.173 | 3.173 | Sí |
| Llaves distintas | 3.173 | 3.173 | Sí |
| Filas con n_copia = 1 | 3.173 | 3.173 | Sí |
| Filas que entran al indicador | 1.380 | 1.380 | Sí |

### Resultado

| Posición | Lotería | Ventas acumuladas |
|---:|---|---:|
| 1 | Lotería de Medellín | $787.822.569.000 |
| 2 | Lotería de Boyacá | $699.079.520.000 |
| 3 | Lotería de Bogotá | $435.736.897.000 |
| 4 | Lotería Nacional de la Cruz Roja Colombiana | $342.529.889.500 |
| 5 | Lotería del Valle | $328.781.356.000 |

**Conclusión preliminar:** La Lotería de Medellín registró el mayor valor acumulado de ventas entre 2021 y 2025, con $787.822.569.000.

## Parte 2. Tabla de hechos

**Tabla creada:** `mart.fct_ventas_loterias`

**Granularidad:** un registro por cada `id_fila` de la tabla staging.

**Llave:** `id_fila`.

**Regla H1:** conservar un registro por cada `id_fila`, utilizando `ROW_NUMBER()` para identificar los registros de cada llave.

La tabla de hechos conserva el nombre original de la lotería (`loteria_original`) y agrega el nombre homologado (`loteria_homologada`), aplicando las seis equivalencias documentadas en la Parte 1.

### Validación del indicador

Se ejecutó nuevamente el indicador utilizando la tabla de hechos, con el periodo 2021–2025 y excluyendo los registros sin valor de ventas.

**Resultado:** los valores obtenidos desde la tabla de hechos coincidieron con los resultados de la consulta original `sql/indicador_1.sql` para las 15 loterías.

La Lotería de Medellín mantiene el mayor valor de ventas acumulado, con **$787.822.569.000**.

## Modelo (S7)

### Dimensión de loterías

Se creó la tabla `mart.dim_loteria`.

- **Una fila representa:** una lotería homologada.
- **Clave única:** `loteria_homologada`.
- **Atributo:** `cantidad_nombres_originales`, que indica cuántos nombres originales fueron agrupados bajo una misma lotería.
- **Regla:** se utiliza la homologación definida en S6 mediante las equivalencias de nombres identificadas en la fuente.

La dimensión contiene 19 filas y 19 claves únicas. Se identificaron 6 loterías con dos nombres originales agrupados.

### Controles del JOIN

| Control | Valor obtenido | Valor esperado | ¿Es lo esperado? |
|---|---:|---:|---|
| Filas en el hecho | 3.173 | 3.173 | Sí |
| Claves duplicadas en dimensión | 0 | 0 | Sí |
| Filas del hecho sin dimensión | 0 | 0 | Sí |
| Filas después del JOIN | 3.173 | 3.173 | Sí |
| Ventas antes del JOIN | 19.591.117.810.500 | 19.591.117.810.500 | Sí |
| Ventas después del JOIN | 19.591.117.810.500 | 19.591.117.810.500 | Sí |

### Indicador desde el mart

Se actualizó `sql/indicador_1_mart.sql` para calcular las ventas acumuladas entre 2021 y 2025 utilizando el hecho y la dimensión mediante un JOIN por `loteria_homologada`.

El indicador incluye el atributo `cantidad_nombres_originales`.

**El indicador desde el mart = el de la S6: Sí.**

Los 15 grupos conservan los mismos valores de ventas y cantidades de registros obtenidos en S6. La Lotería de Medellín continúa ocupando el primer lugar con ventas acumuladas de $787.822.569.000.

El JOIN no genera duplicación de filas ni altera los valores de ventas.


## Mi conclusión (S8)

**Población y periodo:**

Registros de ventas de las loterías tradicionales reportados por Coljuegos en Colombia. Se analiza el periodo comprendido entre enero de 2021 y diciembre de 2025. Los cinco años cuentan con 12 meses registrados cada uno.

**Unidad:** pesos colombianos corrientes (COP), sin ajuste por inflación.

**Hallazgo 1 (`sql/hallazgo_1.sql`):**

Entre 2021 y 2025, la Lotería de Medellín registró el mayor valor acumulado de ventas, con $787.822.569.000, frente a $699.079.520.000 de la Lotería de Boyacá. La diferencia fue de $88.743.049.000, equivalente a una ventaja del 12,69 % respecto a Boyacá.

**Hallazgo 2 (`sql/hallazgo_2.sql`):**

La Lotería de Medellín superó a la Lotería de Boyacá en ventas durante cada uno de los cinco años analizados. Su ventaja porcentual fue de 32,42 % en 2021, 16,31 % en 2022, 3,73 % en 2023, 10,98 % en 2024 y 8,19 % en 2025.

**¿Cuánto confiar?**

El indicador es un valor monetario acumulado calculado a partir de los registros publicados por Coljuegos. No es una estimación obtenida de una muestra aleatoria; por eso no aplicamos una prueba estadística de azar. La confianza depende de la calidad, cobertura y consistencia de los registros disponibles.

Se verificó que los cinco años tuvieran 12 meses registrados, que las 3.173 llaves técnicas fueran únicas y que el JOIN entre la tabla de hechos y la dimensión no duplicara filas ni modificara las ventas.

Sin embargo, se identificó una particularidad en julio de 2025: aparecen 496 registros para las 15 loterías, mientras que los demás meses de ese año tienen 15 registros cada uno. Los registros tienen identificadores únicos y valores de ventas distintos en casi todos los casos. Se conservaron porque no hay evidencia suficiente para considerarlos duplicados, pero es necesario investigar su significado.

**Lo que no dice:**

Los datos no permiten explicar por qué Medellín registró mayores ventas, determinar las causas de las diferencias entre loterías ni afirmar que el liderazgo se mantendrá en el futuro. Tampoco permiten comparar el crecimiento real del poder de venta sin ajustar los valores por inflación. La particularidad de julio de 2025 debe revisarse antes de tomar decisiones basadas exclusivamente en el acumulado.

**Recomendación:**

Para el analista del equipo del proyecto, se recomienda presentar a los responsables comerciales el liderazgo de la Lotería de Medellín y la comparación con Boyacá, porque Medellín obtuvo el mayor acumulado y mantuvo el primer lugar durante los cinco años. Antes de tomar decisiones comerciales, se debe verificar con Coljuegos la estructura de los registros de julio de 2025 y considerar el efecto de la inflación en las comparaciones monetarias.
