-- caso 3

UPDATE resumen_compra_avance_puntos r

SET puntos = NVL((

    SELECT ROUND(
        SUM(tr.monto_total_transaccion) / 10000 * 250
    )

    FROM cliente c

    JOIN tarjeta_cliente t
        ON c.numrun = t.numrun

    JOIN transaccion_tarjeta_cliente tr
        ON t.nro_tarjeta = tr.nro_tarjeta

    WHERE r.run_cliente =
        TO_CHAR(c.numrun, 'FM00G000G000',
            'NLS_NUMERIC_CHARACTERS='',.''')
            || '-' || LOWER(c.dvrun)

        AND tr.fecha_transaccion >=
            ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

        AND tr.fecha_transaccion <
            TRUNC(SYSDATE, 'YYYY')

    GROUP BY c.numrun

), 0)

WHERE r.categorizacion_cliente <> 'SIN CATEGORIA'

    AND EXISTS (

        SELECT 1

        FROM cliente c

        JOIN tarjeta_cliente t
            ON c.numrun = t.numrun

        WHERE r.run_cliente =
            TO_CHAR(c.numrun, 'FM00G000G000',
                'NLS_NUMERIC_CHARACTERS='',.''')
                || '-' || LOWER(c.dvrun)

            AND t.cupo_compra >= 1000000
    );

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
    COUNT(*) AS total_clientes,
    COUNT(CASE WHEN puntos > 0 THEN 1 END)
        AS clientes_con_puntos,
    COUNT(CASE WHEN puntos = 0 THEN 1 END)
        AS clientes_sin_puntos
FROM resumen_compra_avance_puntos;