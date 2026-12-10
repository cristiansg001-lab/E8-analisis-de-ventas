
-- Hecho: ventas de loterías.
-- Granularidad: una fila representa un registro individual publicado por Coljuegos.
-- Llave: id_fila.
-- H1: se conserva un registro por id_fila, que es único.
-- Se mantiene la homologación aplicada en el indicador.

CREATE OR REPLACE TABLE `estudia-datos-515713.mart.fct_ventas_loterias` AS

WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY id_fila
      ORDER BY id_fila
    ) AS n_copia,
    COUNT(*) OVER (
      PARTITION BY id_fila
    ) AS filas_llave
  FROM `estudia-datos-515713.staging.stg_ventas_loterias`
),

loterias_homologadas AS (
  SELECT
    id_fila,
    a_o,
    mes,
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
    END AS loteria_homologada,
    ventas,
    archivo_origen,
    filas_llave,
    id_fila AS llave
  FROM una_por_llave
  WHERE n_copia = 1
)

SELECT *
FROM loterias_homologadas;
