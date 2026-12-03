/* FULL TRIGGEEEEERS */

CREATE OR REPLACE TRIGGER tr_membresias_bi
    BEFORE INSERT ON gt_membresias
    FOR EACH ROW
DECLARE
   v_estado_plan gt_planes_membresia.estado%TYPE;
   v_dias_vigencia gt_planes_membresia.dias_vigencia%TYPE;
BEGIN
    SELECT 
        estado,
        dias_vigencia
    INTO 
        v_estado_plan,
        v_dias_vigencia
    FROM gt_planes_membresia
    WHERE plan_id = :NEW.plan_id;
    
    IF v_estado_plan = 'I' THEN
        RAISE_APPLICATION_ERROR(-20001,'el pla seleccionado esta inactivo');
    END IF;
    
    
    :NEW.fecha_fin := :NEW.fecha_inicio + v_dias_vigencia;    
    :NEW.estado := 'V';
    :NEW.dias_congelados := 0;
    
END tr_membresias_bi;
/
select * from gt_membresias;
/
select * from gt_planes_membresia;
/
select * from gt_sedes;
/
select * from gt_clases;
/
-- 2 
CREATE OR REPLACE TRIGGER tr_clases_biu
    BEFORE INSERT OR UPDATE ON gt_clases
    FOR EACH ROW
DECLARE
    v_estado_sede gt_sedes.estado%TYPE;
    v_hr_ini gt_sedes.hora_apertura%TYPE;
    v_hr_fin gt_sedes.hora_cierre%TYPE;
BEGIN 
    IF TO_CHAR(:NEW.hora_inicio, 'HH24:MI' ) >= TO_CHAR(:NEW.hora_fin, 'HH24:MI') THEN
        RAISE_APPLICATION_ERROR(-20001,'no es hora valida');
    END IF;
    
    SELECT 
        estado,
        hora_apertura,
        hora_cierre
    INTO 
        v_estado_sede,
        v_hr_ini,
        v_hr_fin
    FROM gt_sedes
    WHERE sede_id = :NEW.sede_id;
    
    IF v_estado_sede != 'A' THEN
        RAISE_APPLICATION_ERROR(-20002, 'sede inactiva');
    END IF;
    
    
    IF TO_CHAR(:NEW.hora_inicio, 'HH24:MI')< TO_CHAR(v_hr_ini, 'HH24:MI') 
        OR TO_CHAR(:NEW.hora_fin, 'HH24:MI' )> TO_CHAR(v_hr_fin, 'HH24:MI') THEN
        RAISE_APPLICATION_ERROR(-20003, 'Esta fuera del horario de atencion');
    END IF;    
    
END tr_clases_biu;
/
-- level 2

select * from gt_membresias;
/
CREATE OR REPLACE TRIGGER tr_congelamientos
    BEFORE INSERT ON gt_congelamientos
    FOR EACH ROW
DECLARE
    v_fecha_ini VARCHAR2(5) := TO_CHAR(:NEW.fecha_inicio, 'YYYY/MM/DD');
    v_fecha_fin VARCHAR2(5) := TO_CHAR(:NEW.fecha_fin, 'YYYY/MM/DD');
    v_dias_congelados gt_membresias.dias_congelados%TYPE;
BEGIN
    IF v_fecha_ini > v_fecha_fin THEN
        RAISE_APPLICATION_ERROR(-20001,'fecha mal ingresada');
    END IF;
    
    :new.dias := TRUNC(:NEW.fecha_fin) - TRUNC(:NEW.fecha_inicio);
    
    
    SELECT dias_congelados 
    into v_dias_congelados 
    from gt_membresias 
    where membresia_id = :new.membresia_id;
    
    IF (v_dias_congelados + :new.dias) > 15 THEN
        raise_application_error(-20002,'limite de dias excedido');
    END IF ;
    
    
END tr_congelamientos;
/
CREATE OR REPLACE TRIGGER tr_set_congelamientos
AFTER INSERT ON gt_congelamientos
FOR EACH ROW
BEGIN
    UPDATE GT_MEMBRESIAS
    SET DIAS_CONGELADOS = DIAS_CONGELADOS + :NEW.DIAS,
        FECHA_FIN       = FECHA_FIN + :NEW.DIAS,
        ESTADO          = 'G'
    WHERE MEMBRESIA_ID = :NEW.MEMBRESIA_ID;
END tr_set_congelamientos;
/


-- 1. Eliminar Triggers
DROP TRIGGER TR_CLASES_BIU;
DROP TRIGGER TR_CONGELAMIENTOS;
DROP TRIGGER TR_MEMBRESIAS_BI;
DROP TRIGGER TR_SET_CONGELAMIENTOS;

-- 2. Eliminar Tablas (con CASCADE CONSTRAINTS)
DROP TABLE GT_CLASES CASCADE CONSTRAINTS;
DROP TABLE GT_CONGELAMIENTOS CASCADE CONSTRAINTS;
DROP TABLE GT_DETALLES_RUTINA CASCADE CONSTRAINTS;
DROP TABLE GT_EJERCICIOS CASCADE CONSTRAINTS;
DROP TABLE GT_EVALUACIONES_FISICAS CASCADE CONSTRAINTS;
DROP TABLE GT_MEMBRESIAS CASCADE CONSTRAINTS;
DROP TABLE GT_PERSONAL CASCADE CONSTRAINTS;
DROP TABLE GT_PERSONAL_ROLES CASCADE CONSTRAINTS;
DROP TABLE GT_PLANES_MEMBRESIA CASCADE CONSTRAINTS;
DROP TABLE GT_RESERVAS CASCADE CONSTRAINTS;
DROP TABLE GT_ROLES CASCADE CONSTRAINTS;
DROP TABLE GT_RUTINAS CASCADE CONSTRAINTS;
DROP TABLE GT_SEDES CASCADE CONSTRAINTS;
DROP TABLE GT_SOCIOS CASCADE CONSTRAINTS;
DROP TABLE GT_TIPOS_CLASE CASCADE CONSTRAINTS;

COMMIT;

