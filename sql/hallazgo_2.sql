SELECT
  a_o,
  SUM(IF(loteria_homologada = "LOTERÍA DE MEDELLÍN", ventas, 0)) AS ventas_medellin,
  SUM(IF(loteria_homologada = "LOTERÍA DE BOYACÁ", ventas, 0)) AS ventas_boyaca,
  SUM(IF(loteria_homologada = "LOTERÍA DE MEDELLÍN", ventas, 0))
    - SUM(IF(loteria_homologada = "LOTERÍA DE BOYACÁ", ventas, 0)) AS diferencia,
  ROUND(
    SAFE_DIVIDE(
      SUM(IF(loteria_homologada = "LOTERÍA DE MEDELLÍN", ventas, 0))
        - SUM(IF(loteria_homologada = "LOTERÍA DE BOYACÁ", ventas, 0)),
      SUM(IF(loteria_homologada = "LOTERÍA DE BOYACÁ", ventas, 0))
    ) * 100, 2
  ) AS ventaja_porcentual
FROM
  `estudia-datos-515713.mart.fct_ventas_loterias`
WHERE
  a_o BETWEEN "2021" AND "2025"
  AND loteria_homologada IN ("LOTERÍA DE MEDELLÍN", "LOTERÍA DE BOYACÁ")
  AND ventas IS NOT NULL
GROUP BY
  a_o
ORDER BY
  a_o;
