
-- Indicador 1: Ventas acumuladas por lotería entre 2021 y 2025.
-- Una fila = Un registro individual publicado por Coljuegos.
-- Llave: id_fila.
-- H1: Se conserva un registro por id_fila, que es único.
-- Homologación: se unifican seis pares de denominaciones.
-- Advertencia: la homologación es una decisión metodológica documentada.
-- Se conserva loteria_original para mantener la trazabilidad.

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
    loteria AS loteria_original,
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
  loteria_homologada AS loteria,
  COUNT(*) AS filas_que_entran,
  ROUND(SUM(ventas)) AS ventas_acumuladas
FROM loterias_homologadas
WHERE SAFE_CAST(a_o AS INT64) BETWEEN 2021 AND 2025
  AND ventas IS NOT NULL
GROUP BY loteria_homologada
ORDER BY ventas_acumuladas DESC;
