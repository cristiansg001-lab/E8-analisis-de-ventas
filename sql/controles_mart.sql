-- Controles de calidad del modelo dimensional S7
-- Objetivo: verificar que el JOIN entre el hecho y la dimensión
-- no altere la cantidad de filas ni el valor total de ventas.

WITH hecho AS (
  SELECT
    COUNT(*) AS filas_hecho,
    SUM(ventas) AS suma_ventas
  FROM
    `estudia-datos-515713.mart.fct_ventas_loterias`
),

dimension AS (
  SELECT
    COUNT(*) AS filas_dimension,
    COUNT(*) - COUNT(DISTINCT loteria_homologada) AS claves_duplicadas
  FROM
    `estudia-datos-515713.mart.dim_loteria`
),

unido AS (
  SELECT
    f.id_fila,
    f.ventas,
    d.loteria_homologada AS clave_dimension
  FROM
    `estudia-datos-515713.mart.fct_ventas_loterias` AS f
  LEFT JOIN
    `estudia-datos-515713.mart.dim_loteria` AS d
  ON
    f.loteria_homologada = d.loteria_homologada
),

resultados AS (
  SELECT
    '01. Filas en el hecho' AS control,
    CAST(filas_hecho AS NUMERIC) AS valor_obtenido,
    CAST(3173 AS NUMERIC) AS valor_esperado
  FROM hecho

  UNION ALL

  SELECT
    '02. Claves duplicadas en dimensión',
    CAST(claves_duplicadas AS NUMERIC),
    CAST(0 AS NUMERIC)
  FROM dimension

  UNION ALL

  SELECT
    '03. Filas del hecho sin dimensión',
    CAST(COUNTIF(clave_dimension IS NULL) AS NUMERIC),
    CAST(0 AS NUMERIC)
  FROM unido

  UNION ALL

  SELECT
    '04. Filas después del JOIN',
    CAST(COUNT(*) AS NUMERIC),
    CAST(3173 AS NUMERIC)
  FROM unido

  UNION ALL

  SELECT
    '05. Ventas antes del JOIN',
    suma_ventas,
    suma_ventas
  FROM hecho

  UNION ALL

  SELECT
    '06. Ventas después del JOIN',
    SUM(ventas),
    (SELECT suma_ventas FROM hecho)
  FROM unido
)

SELECT
  control,
  valor_obtenido,
  valor_esperado,
  IF(valor_obtenido = valor_esperado, 'OK', 'REVISAR') AS estado
FROM resultados
ORDER BY control;