/* those exercises were generate by Gemini to practice */

-- Exercise 1
select *
from gt_clases;
/
select *
from gt_reservas;
/
CREATE OR REPLACE FUNCTION fn_calcular_reputacion_socio(
    p_socio_id IN NUMBER
) RETURN VARCHAR2
    IS
    v_total_clases           NUMBER(3) := 0;
    v_inasistencias          NUMBER(3) := 0;
    v_estado_socio           gt_socios.estado%TYPE;
    v_porcentaje_asistencias NUMBER(4, 2);
    v_max_faltas_mes         NUMBER(2);
    CURSOR c_reservas (cp_socio_id NUMBER)
        IS
        SELECT r.clase_id,
               r.asistio
        FROM GT_RESERVAS r
                 JOIN gt_clases c
                      ON r.clase_id = c.clase_id
        WHERE r.socio_id = cp_socio_id
          AND c.estado = 'R'
          AND r.estado <> 'C';

BEGIN

    BEGIN
        SELECT estado
        INTO v_estado_socio
        FROM gt_socios
        WHERE socio_id = p_socio_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'El socio indicado no existe');
    END;

    IF v_estado_socio = 'I' THEN
        RETURN 'INACTIVO';
    END IF;

    FOR reserva IN c_reservas(p_socio_id)
        LOOP
            IF reserva.asistio = 'N' THEN
                v_inasistencias := v_inasistencias + 1;
            END IF;
            v_total_clases := v_total_clases + 1;
        END LOOP;
    IF v_total_clases = 0 THEN
        RETURN 'SIN HISTORIAL';
    END IF;
    v_porcentaje_asistencias := (v_inasistencias / v_total_clases) * 100;
-- este query es para saber el maximo numero de inasistencias que hubo en un determinado mes
    SELECT NVL(MAX(COUNT(*)), 0)
    INTO v_max_faltas_mes
    FROM gt_reservas r
             JOIN gt_clases c
                  ON r.clase_id = c.clase_id
    WHERE r.socio_id = p_socio_id
      AND c.estado = 'R'
      AND r.estado <> 'C'
      AND r.asistio = 'N'
    GROUP BY TRUNC(c.fecha_clase, 'MM');

    IF v_max_faltas_mes >= 3 THEN
        RETURN 'SANCIONADO';
    END IF;

    IF v_porcentaje_asistencias <= 20 THEN
        RETURN 'EXCELENTE';
    ELSIF v_porcentaje_asistencias <= 50 THEN
        RETURN 'REGULAR';
    ELSE
        RETURN 'OBSERVADO';
    END IF;
END fn_calcular_reputacion_socio;
/

-- Exercise 2
/
select *
from gt_clases;
/
select *
from gt_reservas;
/
CREATE OR REPLACE PROCEDURE pr_procesar_cierre_clase(
    p_clase_id IN gt_clases.clase_id%TYPE,
    p_fecha_corte IN DATE
)
    IS
    CURSOR c_reservas(cp_clase_id NUMBER) IS
        SELECT reserva_id,
               socio_id,
               fecha_reserva,
               asistio,
               estado
        FROM gt_reservas
        WHERE clase_id = cp_clase_id
          AND estado <> 'C'
            FOR UPDATE;
    v_estado_clase gt_clases.estado%TYPE;
    v_membresia_ok NUMBER;
    e_sin_membresia EXCEPTION;
BEGIN
    BEGIN
        SELECT estado
        INTO v_estado_clase
        FROM gt_clases
        WHERE clase_id = p_clase_id
            FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20010, 'no existe esa clase');
    END;

    IF v_estado_clase <> 'P' THEN
        RAISE_APPLICATION_ERROR(-20011, 'La clase no esta programada');
    END IF;

    FOR r IN c_reservas(p_clase_id)
        LOOP
            SAVEPOINT sp_socio_reserva;
            BEGIN
                IF r.estado = 'L' THEN
                    UPDATE gt_reservas
                    SET estado = 'C'
                    WHERE reserva_id = r.reserva_id;
                ELSIF r.estado = 'R' THEN
                    SELECT COUNT(*)
                    INTO v_membresia_ok
                    FROM gt_membresias
                    WHERE socio_id = r.socio_id
                      AND estado = 'V'
                      AND TRUNC(p_fecha_corte) BETWEEN TRUNC(fecha_inicio) AND TRUNC(fecha_fin);

                    IF v_membresia_ok = 0 THEN
                        RAISE e_sin_membresia;
                    END IF;

                    IF r.asistio IS NULL THEN
                        UPDATE gt_reservas
                        SET asistio = 'N'
                        WHERE reserva_id = r.reserva_id;
                    END IF;
                END IF;
            EXCEPTION
                WHEN e_sin_membresia THEN
                    ROLLBACK TO sp_socio_reserva;
                    dbms_output.put_line
                    (
                            'Alerta: Reserva ' || r.reserva_id ||
                            ' del socio ' || r.socio_id || ' sin membresia '
                    );
            END;
        END LOOP;

    UPDATE gt_clases
    SET estado = 'C'
    WHERE clase_id = p_clase_id;

    -- COMMIT;
END pr_procesar_cierre_clase;
/
select *
from gt_reservas;
/
select *
from gt_membresias;
/
-- Exercise 3
-- CREATE OR REPLACE TRIGGER tr_algo
--     BEFORE INSERT | AFTER
--     ON




