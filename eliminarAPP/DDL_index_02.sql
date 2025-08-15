
--Autor: BLLUMIQUINGA
--Descripcion: Eliminar APP17
--Unidad Negocio: Calidad
--Fecha: 29/05/2024		


SET HEAD OFF
COL fn NEW_VALUE filename

SELECT 'REVERSA_APP' || TO_CHAR (SYSDATE, 'yyyymmdd') || '.lst' AS fn
  FROM DUAL;

SPOOL &filename

ALTER TABLE IESS_OWNER.KSRECTPLANILLAS DISABLE ALL TRIGGERS;

SHOW USER
SET TIMING ON


PROMPT =================================================================================================
PROMPT REVERSAR APP
PROMPT =================================================================================================
  
--@@REVERSAR_APP625_DATE.sql
--@@REVERSAR_APP625_SYSDATE.sql

ALTER TABLE IESS_OWNER.KSRECTPLANILLAS ENABLE ALL TRIGGERS;

SET TIMING OFF
SPOOL OFF