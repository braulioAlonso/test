
--Autor: BLLUMIQUINGA
--Descripcion: Eliminar APP17
--Unidad Negocio: Calidad
--Fecha: 29/05/2024		


SET HEAD OFF
COL fn NEW_VALUE filename

SELECT 'TEST_01_DDL_' || TO_CHAR (SYSDATE, 'yyyymmdd') || '.lst' AS fn
  FROM DUAL;

SPOOL &filename
SHOW USER
SET TIMING ON


PROMPT =================================================================================================
PROMPT Eliminar APP
PROMPT =================================================================================================
  
@@ELIMINAR_APP.sql


SET TIMING OFF
SPOOL OFF