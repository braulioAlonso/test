SET SERVEROUTPUT ON SIZE 9999
SET TIME ON
SET TIMING ON
SET LINES 2000
SPOOL &filename

declare
	KSCONTTITPORCON integer;
	
BEGIN

DBMS_OUTPUT.PUT_LINE (' ========== INICIO ELIMINACION ========== ');

	FOR vregacuerdos IN (
						SELECT * FROM IESS_OWNER.KSCONTCONVENIOS  
						 WHERE RUCEMP IN 	('1708595093001') AND CODSUC IN ('0002') AND CODESTCON='A' AND codtipcon='00000017'
	) LOOP
	
        dbms_output.put_line('CODIGO APP: ' || vregacuerdos.CODCON);
		dbms_output.put_line('TIPO APP: ' || vregacuerdos.CODTIPCON);
        
        DELETE FROM IESS_OWNER.KSCONTTITPORCON 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
        
		dbms_output.put_line(' ' || '- KSCONTTITPORCON: ' || SQL%ROWCOUNT);

        DELETE FROM IESS_OWNER.KSCONTGLOPORCON 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- KSCONTGLOPORCON: ' || SQL%ROWCOUNT);
        
        DELETE FROM IESS_OWNER.KSCONTCONDET  
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- KSCONTCONDET: ' || SQL%ROWCOUNT);
        
        DELETE FROM MORA_OWNER.MOR_DOCXCONVENIOS_T 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- MOR_DOCXCONVENIOS_T: ' || SQL%ROWCOUNT);
        
        DELETE FROM MORA_OWNER.MOR_LIQUIXCUOTA_T 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- MOR_LIQUIXCUOTA_T: ' || SQL%ROWCOUNT);
        
        DELETE FROM MORA_OWNER.MOR_LIQUIDACIONESDET_T 
        WHERE ID_LIQ IN (
                            SELECT ID_LIQ FROM MORA_OWNER.MOR_LIQUIDACIONES_T 
                            WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON);
							
		dbms_output.put_line(' ' || '- MOR_LIQUIDACIONESDET_T: ' || SQL%ROWCOUNT);
                            
        DELETE FROM MORA_OWNER.MOR_LIQUIDACIONES_T 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- MOR_LIQUIDACIONES_T: ' || SQL%ROWCOUNT);
        
        DELETE FROM IESS_OWNER.KSCONTCONVENIOS 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- KSCONTCONVENIOS: ' || SQL%ROWCOUNT);
        
        DELETE FROM IESS_OWNER.KSCONTCONESTHIS 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- KSCONTCONESTHIS: ' || SQL%ROWCOUNT);
        
        DELETE FROM IESS_OWNER.KSCONTCUOCONESTHIS 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- KSCONTCUOCONESTHIS: ' || SQL%ROWCOUNT);
        
        DELETE FROM IESS_OWNER.KSCONTCONCUO 
        WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON;
		
		dbms_output.put_line(' ' || '- KSCONTCONCUO: ' || SQL%ROWCOUNT);
	
	END LOOP;
	
    DBMS_OUTPUT.PUT_LINE (' ========== FIN PROCESO ========== ');	
	COMMIT;
	
EXCEPTION WHEN others THEN
	DBMS_OUTPUT.PUT_LINE ( ' MENSAJE GENERAL....'||SUBSTR(SQLERRM, 1, 250) );
	ROLLBACK;	
END;
/



