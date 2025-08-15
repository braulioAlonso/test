SET SERVEROUTPUT ON SIZE 9999
SET TIME ON
SET TIMING ON
SET LINES 2000
SPOOL &filename

DECLARE
	KSCONTTITPORCON integer;
	CONTADOR integer;
	CONTADOR2 integer;
	cuentaT integer;
	v_nuevoestadotitcre iess_owner.ksconttitulos.codesttit%TYPE := 'A'; 
	v_observacion iess_owner.kscontconesthis.obstra%TYPE := 'Anulado test';
	vscodfun VARCHAR2(10) := '0000070400'; 
	aocrespro CHAR(1);
	v_menerr VARCHAR2(4000) := '';
	aocmenerr VARCHAR2(2000);
	veObservacion   	VARCHAR2 (100);
	veCedFuncionario 	VARCHAR2 (10);
	vncontador			number;


BEGIN

	veObservacion 		:= 'Anulacion test';
	veCedFuncionario	:= '0000070000';
	vncontador			:= 0;

DBMS_OUTPUT.PUT_LINE (' ========== INICIO REVERSA COMPROBANTES ========== ');

FOR compag IN (
	
	SELECT *
	FROM IESS_OWNER.KSRECTCOMPAG
		WHERE RUCEMP = '0913978581001'
		AND FECGENCOMPAG = TRUNC(SYSDATE)
		AND CODESTCOMPAG = 'CAN'
		AND CODTIPCOMPAG NOT IN ('INICON','CUOCON','ABOTIT')

) LOOP

	BEGIN 
	
	SAVEPOINT PROCEDIMIENTOS;
	
    IESS_OWNER.ksreckcompagesthis.actreghisestcompag (compag.codtipcompag,'CAN','GEN',compag.codcompag,SYSDATE,veObservacion,veCedFuncionario,aocrespro,aocmenerr);
                      
     IF aocrespro = '1' THEN

         IESS_OWNER.ksreckcompagesthis.actreghisestcompag (compag.codtipcompag,'GEN','ANU',compag.codcompag,SYSDATE,veObservacion,veCedFuncionario,aocrespro,aocmenerr);

         IF aocrespro = '1' THEN
		 	DBMS_OUTPUT.put_line ('--> Comprobante anulado: ' || compag.codcompag || ' --> ' || compag.codtipcompag);
           
			UPDATE iess_owner.ksrectcompag
				SET FECGENCOMPAG = trunc(sysdate - 10),
					FECTERCOMPAG = trunc(sysdate - 10),
					FECPAGBAN    = NULL
				where rucemp = compag.rucemp
				and FECGENCOMPAG = TRUNC(SYSDATE);
             
			COMMIT;
           	vncontador := vncontador + 1;
         ELSE
            DBMS_OUTPUT.put_line ('=====>>>> INGRESO ROLLBACK 2');
            DBMS_OUTPUT.put_line (' CODIGO ERROR: ' || ' : ' || aocrespro);
            DBMS_OUTPUT.put_line (' MENSAJE ERROR: ' || ' : ' || aocmenerr);
            ROLLBACK TO SAVEPOINT PROCEDIMIENTOS;
         END IF;

      ELSE
         DBMS_OUTPUT.put_line ('=====>>>> INGRESO ROLLBACK 1');
         DBMS_OUTPUT.put_line (' CODIGO ERROR: ' || ' : ' || aocrespro);
         DBMS_OUTPUT.put_line (' MENSAJE ERROR: ' || ' : ' || aocmenerr);
         ROLLBACK TO SAVEPOINT PROCEDIMIENTOS;

      END IF;  
	  
	  	EXCEPTION
			WHEN OTHERS THEN	
			ROLLBACK TO SAVEPOINT PROCEDIMIENTOS;
			dbms_output.put_line(substr(SQLERRM, 4, 2000));
	END;
END LOOP;

DBMS_OUTPUT.put_line ('Se anulan ' || vncontador || ' comprobantes');
DBMS_OUTPUT.PUT_LINE (' ========== FIN REVERSA COMPROBANTES ========== ');

DBMS_OUTPUT.PUT_LINE (' ========== INICIO REVERSA ACUERDOS PP ========== ');

FOR vregacuerdos IN (
	SELECT * FROM IESS_OWNER.KSCONTCONVENIOS  
	WHERE RUCEMP IN 	('0913978581001') AND CODSUC IN ('0001') AND CODESTCON='TT' AND codtipcon='00000011'
) LOOP

	BEGIN
	SAVEPOINT PROCEDIMIENTO;
		
	DBMS_OUTPUT.PUT_LINE('CODIGO APP: ' || vregacuerdos.CODCON);
	DBMS_OUTPUT.PUT_LINE('TIPO APP: ' || vregacuerdos.CODTIPCON);
			
	UPDATE IESS_OWNER.KSCONTCONVENIOS SET CODESTCON = 'TP' WHERE CODTIPCON = vregacuerdos.CODTIPCON AND CODCON = vregacuerdos.CODCON;
	DBMS_OUTPUT.PUT_LINE('Actualizacion estado APP: ' || SQL%ROWCOUNT);
		
	delete from IESS_OWNER.KSCONTCONESTHIS where CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON and CODESTCON='TT';
	DBMS_OUTPUT.PUT_LINE('Eliminar HISTORICO APP: ' || SQL%ROWCOUNT);
		
	update IESS_OWNER.KSCONTCONESTHIS set fecfin=null, obstra=null where CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON and CODESTCON='TP';
	DBMS_OUTPUT.PUT_LINE('Actualizar historico APP: ' || SQL%ROWCOUNT);
	
	update iess_owner.kscontconcuo set CODESTCUOCON='G' where CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON and CODESTCUOCON='I';
	DBMS_OUTPUT.PUT_LINE('Actualizar cuotas incumplidas a G: ' || SQL%ROWCOUNT);

	DELETE FROM iess_owner.KSCONTCUOCONESTHIS
		WHERE     CODTIPCON = vregacuerdos.CODTIPCON
				AND CODCON = vregacuerdos.CODCON
				AND CODESTCUOCON IN ('I','V')
				AND TRUNC(FECINI) = TRUNC(SYSDATE);
	DBMS_OUTPUT.PUT_LINE('Eliminar historico de cuotas: ' || SQL%ROWCOUNT);
			
	UPDATE IESS_OWNER.KSCONTCUOCONESTHIS SET FECFIN=NULL, OBSTRA=NULL 
		WHERE CODTIPCON=vregacuerdos.CODTIPCON 
		AND CODCON=vregacuerdos.CODCON 
		AND CODESTCUOCON IN ('G') AND TRUNC(FECFIN) = TRUNC(SYSDATE);
	DBMS_OUTPUT.PUT_LINE('Actualizar historico cuotas: ' || SQL%ROWCOUNT);
		
	update IESS_OWNER.ksconttitulos set CODESTTIT='TO' 
		where codtit in 
			(select codtit from IESS_OWNER.ksconttitporcon 
				where CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON);
	DBMS_OUTPUT.PUT_LINE('Actualizar estado titulos a TO: ' || SQL%ROWCOUNT);		
		
	DELETE FROM IESS_OWNER.KSCONTTITESTHIS
		WHERE CODTIT IN 
			(SELECT CODTIT FROM IESS_OWNER.KSCONTTITPORCON  
				WHERE CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON)
				AND CODESTTIT NOT IN ('TO');
	DBMS_OUTPUT.PUT_LINE('Eliminar estados titulos: ' || SQL%ROWCOUNT);
		
	update IESS_OWNER.ksconttitesthis set fecfin=null,obstra=null 
		where codtit in 
			(select codtit from IESS_OWNER.ksconttitporcon 
				where CODTIPCON=vregacuerdos.CODTIPCON AND CODCON=vregacuerdos.CODCON);
	DBMS_OUTPUT.PUT_LINE('Actualizar historico titulos: ' || SQL%ROWCOUNT);

	SELECT COUNT(*) into cuentaT
  		FROM IESS_OWNER.kscontglosas
 	WHERE     codglo IN
    	          (SELECT codglo
        	         FROM IESS_OWNER.ksconttitulos
            	    WHERE codtit IN
                         	(SELECT codtit
                            	FROM IESS_OWNER.ksconttitporcon
                           	WHERE     CODTIPCON = vregacuerdos.CODTIPCON
                                 AND codcon = vregacuerdos.CODCON))
       AND CODESTGLO IN ('CT')
       AND feccanglo IS NOT NULL;

	if cuentaT>=1 then
	  
	  for vregtituloGlosa in ( SELECT *
  									FROM IESS_OWNER.kscontglosas
 								WHERE     codglo IN
    	         							 (SELECT codglo
        	         								FROM IESS_OWNER.ksconttitulos
            	    							WHERE codtit IN
                         							(SELECT codtit
                            							FROM IESS_OWNER.ksconttitporcon
                           								WHERE CODTIPCON = vregacuerdos.CODTIPCON
                                 						AND CODCON = vregacuerdos.CODCON))
       							AND CODESTGLO IN ('CT')
       							AND feccanglo IS NOT NULL
		) loop
			BEGIN

			SAVEPOINT SP_GLOSATIT;

			IF vregtituloGlosa.CODTIPGLO='RESPAT' THEN

				UPDATE MORA_OWNER.MOR_ACUERDORESPPATRONAL_TBL SET CODESTACU='TGL'
				WHERE codglo = vregtituloGlosa.codglo
				and CODTIPGLO = 'RESPAT';
			
				DELETE FROM MORA_OWNER.MOR_ACUERDORESPPATRONALHIS_TBL 
					WHERE NUMACU IN 
						(SELECT NUMACU FROM MORA_OWNER.MOR_ACUERDORESPPATRONAL_TBL 
							WHERE CODGLO = vregtituloGlosa.codglo
							AND CODTIPGLO='RESPAT')
					AND CODESTACU in ('CAG','CAT'); 
				
				UPDATE MORA_OWNER.MOR_ACUERDORESPPATRONALHIS_TBL SET FECFIN = NULL,OBSTRA=NULL
					WHERE     NUMACU IN (SELECT NUMACU
											FROM MORA_OWNER.MOR_ACUERDORESPPATRONAL_TBL
												WHERE CODGLO = vregtituloGlosa.codglo)
					AND CODESTACU = 'TGL' AND TRUNC(FECFIN) = TRUNC(SYSDATE);
				
				COMMIT;

			END IF;

			UPDATE IESS_OWNER.KSCONTGLOSAS SET CODESTGLO='T', FECCANGLO=null
				where codglo = vregtituloGlosa.codglo;
			DBMS_OUTPUT.PUT_LINE('Actualizar estado glosa del titulo: ' || SQL%ROWCOUNT);

			DELETE FROM IESS_OWNER.KSCONTGLOESTHIS 
				WHERE CODGLO = vregtituloGlosa.codglo
				AND CODESTGLO IN ('CT') AND TRUNC(FECINI) = TRUNC(SYSDATE);
			DBMS_OUTPUT.PUT_LINE('Eliminar historico glosas del titulo: ' || SQL%ROWCOUNT);
			
			UPDATE IESS_OWNER.KSCONTGLOESTHIS SET  FECFIN=NULL, OBSTRA=NULL
				WHERE CODGLO = vregtituloGlosa.codglo
				AND CODESTGLO='T' AND TRUNC(FECFIN) = TRUNC(SYSDATE);
			DBMS_OUTPUT.PUT_LINE('Actualizacion historico de glosas del titulo: ' || SQL%ROWCOUNT);

			COMMIT;

			EXCEPTION
				WHEN OTHERS THEN
				ROLLBACK TO SAVEPOINT SP_GLOSATIT;
				DBMS_OUTPUT.PUT_LINE(SUBSTR(SQLERRM, 4, 2000));
			END;

	  	END LOOP;
	  
	END IF;

	SELECT COUNT (*) INTO CONTADOR
	FROM IESS_OWNER.kscontglosas
		WHERE     codglo IN
				(SELECT codglo
					FROM IESS_OWNER.KSCONTGLOPORCON
					WHERE     CODTIPCON = vregacuerdos.CODTIPCON
						AND CODCON = vregacuerdos.CODCON)
		AND CODESTGLO = 'T';
		
	IF CONTADOR >=1 THEN 

		FOR vregtitulo IN (
			select * from iess_owner.ksconttitulos 
				where rucemp=vregacuerdos.RUCEMP 
				and trunc(FECEMITIT) = trunc(sysdate) and CODESTTIT='G'
			) LOOP

				BEGIN
				
				SAVEPOINT SP_GLOSA;
				
				iess_owner.KSCONKTITESTHIS.ACTREGHISESTTIT(vregtitulo.codtit, vregtitulo.CODESTTIT, v_nuevoestadotitcre, NULL, v_observacion, vscodfun, aocrespro, aocmenerr);
					
				IF aocrespro = '0' THEN
					aocmenerr := 'Error de Titulo ' || vregtitulo.codtit || ' a estado anterior: ' || aocmenerr;
					dbms_output.put_line('Titulo a ' || v_nuevoestadotitcre || ': ' || vregtitulo.codtit || aocmenerr);

				ELSE
					dbms_output.put_line('Titulo a ' || v_nuevoestadotitcre || ': ' || vregtitulo.codtit || '--' || aocrespro || '--' || aocmenerr);

				END IF;
					
					COMMIT;
					
				EXCEPTION
					WHEN OTHERS THEN
					ROLLBACK TO SAVEPOINT SP_GLOSA;
					DBMS_OUTPUT.PUT_LINE(SUBSTR(SQLERRM, 4, 2000));
					
				END;
			END LOOP;
	END IF;

	SELECT COUNT (*) INTO CONTADOR2
		FROM IESS_OWNER.kscontglosas
		WHERE     codglo IN
				(SELECT codglo
					FROM IESS_OWNER.KSCONTGLOPORCON
					WHERE     CODTIPCON = vregacuerdos.CODTIPCON
						AND CODCON = vregacuerdos.CODCON)
		AND CODESTGLO = 'C'
		AND CODTIPGLO = 'RESPAT';
		
	IF CONTADOR2>=1 THEN
	
		FOR vregglosas IN (
			SELECT * FROM MORA_OWNER.MOR_ACUERDORESPPATRONAL_TBL 
				WHERE codglo IN 
					(SELECT CODGLO FROM IESS_OWNER.kscontglosas 
						WHERE codglo IN
							(SELECT codglo FROM IESS_OWNER.KSCONTGLOPORCON
								WHERE CODTIPCON=vregacuerdos.CODTIPCON
								AND CODCON=vregacuerdos.CODCON))
				AND CODTIPGLO='RESPAT' and CODESTACU IN ('CAG')
		) LOOP
			BEGIN
			
			SAVEPOINT SP_GLOSARP;
			
			UPDATE MORA_OWNER.MOR_ACUERDORESPPATRONAL_TBL SET CODESTACU='TGL'
				WHERE codglo = vregglosas.codglo
				and CODTIPGLO = vregglosas.CODTIPGLO;
			
			DELETE FROM MORA_OWNER.MOR_ACUERDORESPPATRONALHIS_TBL 
				WHERE NUMACU IN 
					(SELECT NUMACU FROM MORA_OWNER.MOR_ACUERDORESPPATRONAL_TBL 
						WHERE CODGLO = vregglosas.codglo
						AND CODTIPGLO='RESPAT')
				AND CODESTACU='CAG'; 
			
			UPDATE MORA_OWNER.MOR_ACUERDORESPPATRONALHIS_TBL SET FECFIN = NULL,OBSTRA=NULL
				WHERE     NUMACU IN (SELECT NUMACU
										FROM MORA_OWNER.MOR_ACUERDORESPPATRONAL_TBL
											WHERE CODGLO = vregglosas.codglo)
				AND CODESTACU = 'TGL' AND TRUNC(FECFIN) = TRUNC(SYSDATE);

			COMMIT;

			EXCEPTION
				WHEN OTHERS THEN
				ROLLBACK TO SAVEPOINT SP_GLOSARP;	
				DBMS_OUTPUT.PUT_LINE(SUBSTR(SQLERRM, 4, 2000));
						
			END;
		END LOOP;
	END IF;

	UPDATE IESS_OWNER.KSCONTGLOSAS SET CODESTGLO='TC'
		where codglo in 
			(select codglo from IESS_OWNER.KSCONTGLOPORCON  
				where CODTIPCON=vregacuerdos.CODTIPCON 
				AND CODCON=vregacuerdos.CODCON);
	DBMS_OUTPUT.PUT_LINE('Actualizar estado glosa: ' || SQL%ROWCOUNT);

	DELETE FROM IESS_OWNER.KSCONTGLOESTHIS 
		WHERE CODGLO IN 
			(SELECT CODGLO FROM IESS_OWNER.KSCONTGLOPORCON 
				where CODTIPCON=vregacuerdos.CODTIPCON 
				AND CODCON=vregacuerdos.CODCON)
		AND CODESTGLO IN ('RE','C','T') AND TRUNC(FECINI) = TRUNC(SYSDATE);
	DBMS_OUTPUT.PUT_LINE('Eliminar historico glosas: ' || SQL%ROWCOUNT);
			
	UPDATE IESS_OWNER.KSCONTGLOESTHIS SET  FECFIN=NULL, OBSTRA=NULL
		WHERE CODGLO IN 
			(SELECT CODGLO FROM IESS_OWNER.KSCONTGLOPORCON 
				where CODTIPCON=vregacuerdos.CODTIPCON 
				AND CODCON=vregacuerdos.CODCON)
		AND CODESTGLO='TC' AND TRUNC(FECFIN) = TRUNC(SYSDATE);
	DBMS_OUTPUT.PUT_LINE('Actualizacion historico de glosas: ' || SQL%ROWCOUNT);

	UPDATE  IESS_OWNER.KSRECTPLANILLAS SET CODCOMPAG=NULL, CODTIPCOMPAG=NULL, FECCANPLA=NULL, ESTTIPPLA='TGL'
		WHERE (RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA) IN 
			(SELECT RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA FROM IESS_OWNER.KSCONTtitDET 
				WHERE codtit IN (
					SELECT codtit FROM IESS_OWNER.KSCONTtitulos 
						WHERE codtit IN 
							(SELECT codtit FROM IESS_OWNER.KSCONTTITPORCON
								WHERE CODTIPCON = vregacuerdos.CODTIPCON
								AND CODCON = vregacuerdos.CODCON)));
	DBMS_OUTPUT.PUT_LINE('Actualizacion estado planillas titulos: ' || SQL%ROWCOUNT);

	DELETE FROM IESS_OWNER.KSRECTPLAREGHIS  
		WHERE     (RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA) IN
					(SELECT RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA
						FROM IESS_OWNER.KSCONTTITDET
						WHERE CODTIT IN
								(SELECT CODTIT
									FROM IESS_OWNER.KSCONTTITULOS
									WHERE CODTIT IN
											(SELECT CODTIT
												FROM IESS_OWNER.KSCONTTITPORCON
											WHERE     CODTIPCON = vregacuerdos.CODTIPCON
													AND CODCON = vregacuerdos.CODCON)))
		AND ESTTIPPLA IN ('MOR', 'ECP','CAT')
		AND TRUNC (FECINI) = TRUNC(SYSDATE);  
	DBMS_OUTPUT.PUT_LINE('Eliminar historico estados planillas de titulos: ' || SQL%ROWCOUNT);

	UPDATE IESS_OWNER.KSRECTPLAREGHIS
		SET FECFIN = NULL
	WHERE     (RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA) IN
				(SELECT RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA
					FROM IESS_OWNER.KSCONTTITDET
					WHERE CODTIT IN
							(SELECT CODTIT
								FROM IESS_OWNER.KSCONTTITULOS
							WHERE CODTIT IN
										(SELECT CODTIT
										FROM IESS_OWNER.KSCONTtitPORCON
										WHERE CODTIPCON = vregacuerdos.CODTIPCON
													AND CODCON = vregacuerdos.CODCON)))
	AND ESTTIPPLA = 'TGL' AND TRUNC (FECFIN) = TRUNC(SYSDATE);	
	DBMS_OUTPUT.PUT_LINE('Actualizar historico estados planillas de titulos: ' || SQL%ROWCOUNT);

	UPDATE  IESS_OWNER.KSRECTPLANILLAS SET  CODCOMPAG=NULL, CODTIPCOMPAG=NULL, FECCANPLA=NULL,ESTTIPPLA='TGL'
		WHERE (RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA) IN 
			(SELECT RUCEMP,CODSUC,CODTIPPLA,TIPPER,ANIPER,MESPER,SECPLA FROM IESS_OWNER.KSCONTGLODET 
				WHERE CODGLO IN (
					SELECT CODGLO FROM IESS_OWNER.KSCONTGLOSAS 
						WHERE CODGLO IN 
							(SELECT CODGLO FROM IESS_OWNER.KSCONTGLOPORCON  
								WHERE CODTIPCON=vregacuerdos.CODTIPCON 
								AND CODCON=vregacuerdos.CODCON)));
	DBMS_OUTPUT.PUT_LINE('Actualizacion estado planillas glosas: ' || SQL%ROWCOUNT);

	DELETE FROM IESS_OWNER.KSRECTPLAREGHIS
		WHERE     (rucemp,codsuc,codtippla,tipper,aniper,mesper,secpla) IN
					(SELECT rucemp,codsuc,codtippla,tipper,aniper,mesper,secpla
						FROM iess_owner.kscontglodet
						WHERE codglo IN
								(SELECT codglo
									FROM IESS_OWNER.kscontglosas
									WHERE codglo IN
											(SELECT codglo
												FROM IESS_OWNER.KSCONTGLOPORCON
											WHERE     CODTIPCON = vregacuerdos.CODTIPCON
													AND CODCON = vregacuerdos.CODCON)))
			AND ESTTIPPLA IN ('MOR', 'ECP','CAN')
			AND TRUNC (FECINI) = TRUNC(SYSDATE);   
	DBMS_OUTPUT.PUT_LINE('Eliminar historico estados planillas de glosas: ' || SQL%ROWCOUNT);

	UPDATE IESS_OWNER.KSRECTPLAREGHIS SET FECFIN = NULL
	WHERE     (rucemp,codsuc,codtippla,tipper,aniper,mesper,secpla) IN
				(SELECT rucemp,codsuc,codtippla,tipper,aniper,mesper,secpla
					FROM iess_owner.kscontglodet
					WHERE codglo IN
							(SELECT codglo
								FROM IESS_OWNER.kscontglosas
							WHERE codglo IN
										(SELECT codglo
										FROM IESS_OWNER.KSCONTGLOPORCON
										WHERE CODTIPCON = vregacuerdos.CODTIPCON
													AND CODCON = vregacuerdos.CODCON)))
	AND ESTTIPPLA = 'TGL' AND TRUNC (FECFIN) = TRUNC(SYSDATE);	
	DBMS_OUTPUT.PUT_LINE('Actualizar historico estados planillas de glosas: ' || SQL%ROWCOUNT);

	DELETE FROM IESS_OWNER.KSRECTCARSUC
      WHERE     rucemp = vregacuerdos.RUCEMP
            AND codsuc = vregacuerdos.CODSUC
            AND FECTRACAR = TRUNC(SYSDATE);
	DBMS_OUTPUT.PUT_LINE('Eliminar notas de credito: ' || SQL%ROWCOUNT);

	EXCEPTION
		WHEN OTHERS THEN	
		ROLLBACK TO SAVEPOINT PROCEDIMIENTO;
		dbms_output.put_line(substr(SQLERRM, 4, 2000));
						
	END;
END LOOP;

    DBMS_OUTPUT.PUT_LINE (' ========== FIN REVERSA ACUERDOS APP========== ');	
	COMMIT;
END;
/



