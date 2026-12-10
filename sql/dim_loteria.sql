-- Dimensión de loterías S7.
-- Una fila representa una lotería homologada.
-- Clave única: loteria_homologada.
-- Atributo: cantidad de nombres originales agrupados.
-- Regla: utilizar la homologación definida en S6.

CREATE OR REPLACE TABLE
  `estudia-datos-515713.mart.dim_loteria` AS

SELECT
  loteria_homologada,
  COUNT(DISTINCT loteria_original) AS cantidad_nombres_originales
FROM
  `estudia-datos-515713.mart.fct_ventas_loterias`
WHERE
  loteria_homologada IS NOT NULL
GROUP BY
  loteria_homologada;