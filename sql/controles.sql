-- Controles de calidad S7
-- Proyecto: Ventas del Juego de Lotería Tradicional

WITH c AS (

  -- 1. Completitud: ventas nulas.
  -- Se esperan 119 porque en bruto existen 119 valores '-'.
  SELECT
    '1 Completitud: ventas nulas' AS control,
    COUNTIF(ventas IS NULL) AS valor,
    119 AS esperado
  FROM `estudia-datos-515713.mart.fct_ventas_loterias`

  UNION ALL

  -- 2. Unicidad: IDs repetidos en la tabla de hechos.
  SELECT
    '2 Unicidad: id_fila repetidos',
   COUNT(*) - COUNT(DISTINCT id_fila),
    0
  FROM `estudia-datos-515713.mart.fct_ventas_loterias`

  UNION ALL

  -- 3. Consistencia: bruto y staging deben conservar las mismas filas.
  SELECT
    '3 Consistencia: filas bruto menos staging',
    (SELECT COUNT(*) FROM `estudia-datos-515713.bruto.ventas_loterias`)
    -
    (SELECT COUNT(*) FROM `estudia-datos-515713.staging.stg_ventas_loterias`),
    0

  UNION ALL

  -- 4. Oportunidad: meses desde el último periodo disponible.
  -- La fuente se actualiza trimestralmente.
    SELECT
    '4 Oportunidad: meses desde el ultimo periodo',
    DATE_DIFF(
      CURRENT_DATE('America/Bogota'),
      MAX(DATE(SAFE_CAST(a_o AS INT64), SAFE_CAST(mes AS INT64), 1)),
      MONTH
    ),
    3
  FROM `estudia-datos-515713.staging.stg_ventas_loterias`
)
SELECT
  control,
  valor,
  esperado,
  IF(valor <= esperado, 'OK', 'REVISAR') AS estado
FROM c
ORDER BY control;