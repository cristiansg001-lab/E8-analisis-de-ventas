SELECT
  loteria_homologada,
  SUM(ventas) AS ventas_acumuladas,
  COUNT(*) AS cantidad_registros
FROM
  `estudia-datos-515713.mart.fct_ventas_loterias`
WHERE
  a_o BETWEEN "2021" AND "2025"
  AND ventas IS NOT NULL
GROUP BY
  loteria_homologada
ORDER BY
  ventas_acumuladas DESC;
