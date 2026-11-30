
-- CASO 2

-- Limpiar la tabla resumen para evitar duplicados

DELETE FROM resumen_compra_avance_puntos;

INSERT INTO resumen_compra_avance_puntos (
    run_cliente,
    nombre_cliente,
    monto_compras_avances,
    categorizacion_cliente,
    puntos
)

SELECT
    TO_CHAR(c.numrun, 'FM00G000G000',
        'NLS_NUMERIC_CHARACTERS='',.''')
        || '-' || LOWER(c.dvrun) AS run_cliente,

    INITCAP(TRIM(
        TRIM(c.pnombre) || ' ' ||
        NVL2(TRIM(c.snombre), TRIM(c.snombre) || ' ', '') ||
        TRIM(c.appaterno) || ' ' ||
        NVL(TRIM(c.apmaterno), '')
    )) AS nombre_cliente,

    TO_CHAR(
        ROUND(NVL(SUM(tr.monto_total_transaccion), 0)),
        'FM$999G999G999G990',
        'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS monto_compras_avances,

    CASE
        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
            <= 99999 THEN 'SIN CATEGORIA'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
            <= 1000000 THEN 'BRONCE'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
            <= 4000000 THEN 'PLATA'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
            <= 8000000 THEN 'SILVER'

        WHEN NVL(SUM(tr.monto_total_transaccion), 0)
            <= 15000000 THEN 'GOLD'

        ELSE 'PLATINUM'

    END AS categorizacion_cliente,

    0 AS puntos

FROM cliente c

JOIN tarjeta_cliente t
    ON c.numrun = t.numrun

LEFT JOIN transaccion_tarjeta_cliente tr
    ON t.nro_tarjeta = tr.nro_tarjeta

    AND tr.fecha_transaccion >=
        ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

    AND tr.fecha_transaccion <
        TRUNC(SYSDATE, 'YYYY')

WHERE c.fecha_inscripcion >=
    ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -120)

    AND c.fecha_inscripcion <
        TRUNC(SYSDATE, 'YYYY')

GROUP BY
    c.numrun,
    c.dvrun,
    c.pnombre,
    c.snombre,
    c.appaterno,
    c.apmaterno;

COMMIT;

SELECT
    run_cliente,
    nombre_cliente,
    monto_compras_avances,
    categorizacion_cliente,
    puntos
FROM resumen_compra_avance_puntos
ORDER BY nombre_cliente ASC;

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT run_cliente) AS clientes_unicos
FROM resumen_compra_avance_puntos;
