-- Indicador 1 S7: Ventas acumuladas por lotería entre 2021 y 2025.
-- Fuente: tabla de hechos y dimensión de loterías.
-- JOIN: loteria_homologada.
-- Se conservan los filtros y cálculos definidos en S6.

SELECT
  d.loteria_homologada AS loteria,
  d.cantidad_nombres_originales,
  COUNT(*) AS filas_que_entran,
  ROUND(SUM(f.ventas)) AS ventas_acumuladas
FROM
  `estudia-datos-515713.mart.fct_ventas_loterias` AS f
INNER JOIN
  `estudia-datos-515713.mart.dim_loteria` AS d
ON
  f.loteria_homologada = d.loteria_homologada
WHERE
  SAFE_CAST(f.a_o AS INT64) BETWEEN 2021 AND 2025
  AND f.ventas IS NOT NULL
GROUP BY
  d.loteria_homologada,
  d.cantidad_nombres_originales
ORDER BY
  ventas_acumuladas DESC;
