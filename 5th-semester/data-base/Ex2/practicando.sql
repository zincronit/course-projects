/*
   en este archivo se ve implementaciones de triggers simples
   mas que nada para apender
*/

select *
from gt_socios;
/
CREATE OR REPLACE TRIGGER tr_socios_normalizar
    BEFORE INSERT OR UPDATE OF correo, estado
    ON gt_socios
    FOR EACH ROW
BEGIN
    :NEW.correo := LOWER(TRIM(:NEW.correo));

    IF INSERTING AND :NEW.estado IS NULL THEN
        :NEW.estado := 'A';
    END IF;
END tr_socios_normalizar;
/
-- probando el trigger simple que acabo de crear
insert into gt_socios(socio_id, tipo_documento, nro_documento, nombres, ape_paterno, fecha_nacimiento, correo, estado)
values (99,
        'D',
        '99999999',
        'Samin',
        'Acevedo',
        to_date('2007-01-22', 'YYYY-MM-DD'),
        '   SAMIN@PUCP.EDU.PE',
        null);
select socio_id,
       correo,
       estado
from gt_socios
where socio_id = 99;
rollback;
/
-- pregunta 2
select *
from gt_congelamientos;
/
select *
from gt_membresias;
/
CREATE OR REPLACE TRIGGER tr_validar_congelamiento
    BEFORE INSERT
    ON gt_congelamientos
    FOR EACH ROW
DECLARE
    v_dias_actuales gt_membresias.dias_congelados%type;
    v_estado        gt_membresias.estado%type;
BEGIN
    SELECT dias_congelados,
           estado
    INTO
        v_dias_actuales,
        v_estado
    FROM gt_membresias
    WHERE membresia_id = :NEW.membresia_id;

    IF v_estado != 'V' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Solo se pueden congelar membresias en estado Vigente (V).');
    ELSIF (v_dias_actuales + :NEW.dias) > 15 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Se excede el limite maximo de 15 dias de congelamiento');
    END IF;
END tr_validar_congelamiento;
/
-- hacemos un select para ver como estan las filas antes de modificarlas
SELECT MEMBRESIA_ID, SOCIO_ID, DIAS_CONGELADOS, ESTADO, FECHA_FIN
FROM GT_MEMBRESIAS
WHERE MEMBRESIA_ID IN (3, 8);
/
-- casos de prueba para probar el trigger
INSERT INTO GT_CONGELAMIENTOS (CONGELAMIENTO_ID, MEMBRESIA_ID, FECHA_INICIO, FECHA_FIN, DIAS)
VALUES (5,
        8,
        TO_DATE('2026-09-01', 'YYYY-MM-DD'),
        TO_DATE('2026-09-03', 'YYYY-MM-DD'),
        2);
/
INSERT INTO GT_CONGELAMIENTOS (CONGELAMIENTO_ID, MEMBRESIA_ID, FECHA_INICIO, FECHA_FIN, DIAS)
VALUES (5,
        3,
        TO_DATE('2026-09-01', 'YYYY-MM-DD'),
        TO_DATE('2026-09-13', 'YYYY-MM-DD'),
        12);
/
INSERT INTO GT_CONGELAMIENTOS (CONGELAMIENTO_ID, MEMBRESIA_ID, FECHA_INICIO, FECHA_FIN, DIAS)
VALUES (5,
        3,
        TO_DATE('2026-09-01', 'YYYY-MM-DD'),
        TO_DATE('2026-09-11', 'YYYY-MM-DD'),
        10);
/
SELECT MEMBRESIA_ID, DIAS_CONGELADOS, ESTADO, FECHA_FIN
FROM GT_MEMBRESIAS
WHERE MEMBRESIA_ID = 3;
/
SELECT *
FROM gt_congelamientos;
/
ROLLBACK;
/
-- pregunta 3
CREATE OR REPLACE TRIGGER tr_aplicar_congelamiento
    AFTER INSERT
    ON gt_congelamientos
    FOR EACH ROW
BEGIN
    UPDATE gt_membresias
    SET dias_congelados = dias_congelados + :NEW.dias,
        fecha_fin       = fecha_fin + :NEW.dias,
        estado          = 'G'
    WHERE membresia_id = :NEW.membresia_id;
END tr_aplicar_congelamiento;
/
-- pregunta 4
-- CREATE OR REPLACE tr_seguridad_horario_clases
CREATE OR REPLACE TRIGGER tr_seguridad_horario_clases
    BEFORE INSERT OR UPDATE OR DELETE
    ON GT_CLASES
DECLARE
    v_dia  VARCHAR2(5);
    v_hora NUMBER(2);
BEGIN
    v_dia := TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
    v_hora := TO_NUMBER(TO_CHAR(SYSDATE, 'HH24'));

    IF v_dia = 'SUN' OR v_hora < 8 OR v_hora >= 20 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Operacion no permitida fuera de horario administrativo');
    END IF;
END tr_seguridad_horario_clases;
/
