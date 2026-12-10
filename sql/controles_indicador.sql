-- Controles del indicador 1
-- Verificamos filas, llaves, registros conservados y filas del indicador.

WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY id_fila
      ORDER BY id_fila
    ) AS n_copia
  FROM `estudia-datos-515713.staging.stg_ventas_loterias`
),

loterias_homologadas AS (
  SELECT
    *,
    CASE
      WHEN loteria IN (
        'LOTERÍA DEL VALLE',
        'LOTERÍA DE LA BENEFICENCIA DEL VALLE'
      ) THEN 'LOTERÍA DEL VALLE'

      WHEN loteria IN (
        'LOTERÍA SANTANDER',
        'LOTERÍA DE SANTANDER'
      ) THEN 'LOTERÍA DE SANTANDER'

      WHEN loteria IN (
        'LOTERÍA DE LA CRUZ ROJA',
        'LOTERÍA NACIONAL DE LA CRUZ ROJA COLOMBIANA'
      ) THEN 'LOTERÍA NACIONAL DE LA CRUZ ROJA COLOMBIANA'

      WHEN loteria IN (
        'LOTERÍA DE CUNDINAMARCA',
        'EMPRESA COMERCIAL DE LOTERÍA DE CUNDINAMARCA'
      ) THEN 'LOTERÍA DE CUNDINAMARCA'

      WHEN loteria IN (
        'LOTERÍA DE MANIZALES',
        'EMPRESA MUNICIPAL PARA LA SALUD DE MANIZALES -EMSA -K10'
      ) THEN 'LOTERÍA DE MANIZALES'

      WHEN loteria IN (
        'SORTEO EXTRA DE COLOMBIA',
        'SORTEO EXTRAORDINARIO DE COLOMBIA'
      ) THEN 'SORTEO EXTRAORDINARIO DE COLOMBIA'

      ELSE loteria
    END AS loteria_homologada
  FROM una_por_llave
  WHERE n_copia = 1
)

SELECT
  '01 filas en el staging' AS control,
  COUNT(*) AS valor
FROM una_por_llave

UNION ALL

SELECT
  '02 llaves distintas',
  COUNT(DISTINCT id_fila)
FROM una_por_llave

UNION ALL

SELECT
  '03 filas con n_copia = 1',
  COUNTIF(n_copia = 1)
FROM una_por_llave

UNION ALL

SELECT
  '04 filas que entran al indicador',
  COUNTIF(
    SAFE_CAST(a_o AS INT64) BETWEEN 2021 AND 2025
    AND ventas IS NOT NULL
  )
FROM loterias_homologadas

ORDER BY control;