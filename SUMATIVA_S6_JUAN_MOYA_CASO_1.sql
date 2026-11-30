-- ACTIVIDAD SUMATIVA SEMANA 6
-- CASO 1: REPORTERIA DE CLIENTES

SELECT
    INITCAP(TRIM(c.pnombre) || ' ' ||
            TRIM(c.appaterno) ||
            NVL2(c.apmaterno, ' ' || TRIM(c.apmaterno), ''))
            AS "Nombre Cliente",

    TO_CHAR(c.numrun, 'FM999G999G999',
        'NLS_NUMERIC_CHARACTERS='',.''')
        || '-' || UPPER(c.dvrun) AS "RUT Cliente",

    UPPER(TO_CHAR(c.fecha_inscripcion, 'MON-YYYY',
        'NLS_DATE_LANGUAGE=SPANISH')) AS "Fecha Inscripción",

    CASE
        WHEN c.cod_region IN (1, 2, 3, 4, 15)
            THEN 'Zona Norte'
        WHEN c.cod_region IN (5, 6, 7, 8, 13, 16)
            THEN 'Zona Centro'
        WHEN c.cod_region IN (9, 10, 11, 12, 14)
            THEN 'Zona Sur'
        ELSE 'Sin Clasificar'
    END AS "Zona cliente",

    tc.nombre_tipo_cliente AS "Tipo cliente",

    COUNT(tr.nro_transaccion) AS "Transacciones",

    t.nro_tarjeta AS "Número tarjeta",

    TO_CHAR(t.cupo_compra, 'FM$999G999G999G990',
        'NLS_NUMERIC_CHARACTERS='',.''') AS "Cupo compra",

    TO_CHAR(t.cupo_disp_compra, 'FM$999G999G999G990',
        'NLS_NUMERIC_CHARACTERS='',.''') AS "Cupo disponible",

    NVL(ROUND(t.cupo_disp_compra /
        NULLIF(t.cupo_compra, 0) * 100), 0)
        AS "Disponibilidad %"

FROM cliente c

JOIN tipo_cliente tc
    ON c.cod_tipo_cliente = tc.cod_tipo_cliente

JOIN tarjeta_cliente t
    ON c.numrun = t.numrun

JOIN transaccion_tarjeta_cliente tr
    ON t.nro_tarjeta = tr.nro_tarjeta

WHERE tr.fecha_transaccion >=
        ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)

    AND tr.fecha_transaccion <
        TRUNC(SYSDATE, 'YYYY')

    AND t.nro_tarjeta IN (

        SELECT nro_tarjeta
        FROM transaccion_tarjeta_cliente
        WHERE fecha_transaccion >=
            ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
          AND fecha_transaccion <
            TRUNC(SYSDATE, 'YYYY')
        GROUP BY nro_tarjeta
        HAVING COUNT(*) >= &min_transacciones

        INTERSECT

        SELECT tr2.nro_tarjeta
        FROM transaccion_tarjeta_cliente tr2
        JOIN tipo_transaccion_tarjeta tt
            ON tr2.cod_tptran_tarjeta =
               tt.cod_tptran_tarjeta
        WHERE tr2.fecha_transaccion >=
            ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
          AND tr2.fecha_transaccion <
            TRUNC(SYSDATE, 'YYYY')
          AND tt.cod_tptran_tarjeta IN (102, 103)
    )

GROUP BY
    c.numrun,
    c.dvrun,
    c.pnombre,
    c.appaterno,
    c.apmaterno,
    c.fecha_inscripcion,
    c.cod_region,
    tc.nombre_tipo_cliente,
    t.nro_tarjeta,
    t.cupo_compra,
    t.cupo_disp_compra

ORDER BY
    "Transacciones" DESC,
    "Zona cliente" ASC,
    "Nombre Cliente" ASC;
