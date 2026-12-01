/* adaptaicon del ex2 2026-1 al caso de Gym Tolal del ciclo 2026-2 */


ALTER TABLE gt_membresias
    ADD (
        fecha_modificacion TIMESTAMP,
        usuario_modificacion VARCHAR2(50)
        );

-- Question 1

-- Exercise 1.a
CREATE OR REPLACE TRIGGER tr_membresia_audit
    BEFORE UPDATE
    ON gt_membresias
    FOR EACH ROW
BEGIN
    :NEW.fecha_modificacion := SYSTIMESTAMP;
    :NEW.usuario_modificacion := USER;
END tr_membresia_audit;
/
-- Exercise 1.b

CREATE OR REPLACE TRIGGER tr_validate_membresia
    BEFORE INSERT
    ON gt_membresias
    FOR EACH ROW
DECLARE
    v_hay_traslape NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_hay_traslape
    FROM gt_membresias
    WHERE estado <> 'F'
      AND TRUNC(:NEW.fecha_inicio) <= TRUNC(fecha_fin)
      AND TRUNC(:NEW.fecha_fin) >= TRUNC(fecha_fin);
    IF v_hay_traslape > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'El socio ya cuenta con una membresia activo para las fechas seleccionadas.');
    END IF;
END tr_validate_membresia;
/
-- Exercise 1.c
SELECT *
FROM gt_congelamientos;
/
CREATE OR REPLACE TRIGGER tr_validate_congelamiento
    BEFORE INSERT
    ON gt_congelamientos
    FOR EACh ROW
DECLARE
    v_dias_congelados gt_congelamientos.dias%TYPE;
BEGIN
    SELECT dias_congelados
    INTO v_dias_congelados
    FROM gt_membresias
    WHERE membresia_id = :NEW.membresia_id;

    IF v_dias_congelados + :NEW.dias THEN
        RAISE_APPLICATION_ERROR(-20002,
                                'El congelamiento supera el límite máximo de 15 días permitido para la membresía.'
        );
    end if;
END tr_validate_congelamiento;
/
-- Question 2

-- Exercise 2.a

CREATE OR REPLACE FUNCTION fn_inversion_sede_por_socio(
    p_socio_id IN gt_socios.socio_id%type,
    p_nombre_sede IN gt_sedes.nombre%TYPE
) RETURN NUMBER
    IS
    v_monto_total NUMBER := 0;
BEGIN
    SELECT NVL(SUM(pm.precio), 0)
    INTO v_monto_total
    FROM gt_planes_membresia pm
             JOIN gt_membresias m ON pm.plan_id = m.plan_id
             JOIN gt_sedes s ON m.sede_id = s.sede_id
    WHERE m.socio_id = p_socio_id
      AND UPPER(TRIM(s.nombre)) = UPPER(TRIM(p_nombre_sede))
      AND (m.motivo_fin IS NULL
        OR m.motivo_fin <> 'C');

    RETURN v_monto_total;

END fn_inversion_sede_por_socio;
/
select *
from gt_membresias;
/
-- Exercise 2.b

CREATE OR REPLACE PROCEDURE pr_reporte_sedes(
    p_aforo_minimo IN NUMBER
)
    IS
    --     v_nombre_sede gt_sedes.nombre%TYPE;
--     v_id_sede     gt_sedes.sede_id%TYPE;
    CURSOR c_clases (cp_id_sede gt_sedes.sede_id%TYPE ) IS
        SELECT fecha_clase,
               hora_inicio,
               cupo_maximo
        FROM gt_clases
        WHERE sede_id = cp_id_sede
          AND estado = 'P';
    CURSOR c_sedes IS
        SELECT sede_id,
               nombre,
               aforo_maximo
        FROM gt_sedes
        WHERE estado = 'A'
        ORDER BY sede_id ASC;
    v_hay_clases BOOLEAN;
BEGIN
    dbms_output.put_line('------------------------REPORTE------------------------');
    FOR i_sede IN c_sedes
        LOOP

            dbms_output.put_line('Sede: ' || i_sede.nombre);
            IF i_sede.AFORO_MAXIMO > p_aforo_minimo THEN
                v_hay_clases := false;
                FOR i_clase IN c_clases(i_sede.sede_id)
                    LOOP
                        v_hay_clases := true;
                        dbms_output.put_line
                        (
                                'Fecha clase ' || TO_CHAR(i_clase.fecha_clase, 'YY/MM/DD') ||
                                ' Hora inicio ' || TO_CHAR(i_clase.hora_inicio, 'HH24:MI') ||
                                ' Cupo maximo ' || i_clase.cupo_maximo
                        );
                    END LOOP;
                IF NOT v_hay_clases THEN
                    dbms_output.put_line('( sin clases registradas )');
                END IF;
            END IF;
        END LOOP;
END pr_reporte_sedes;
/
SELECT *
FROM gt_clases;
/
SELECT *
FROM gt_sedes;
/
CALL pr_reporte_sedes(130);