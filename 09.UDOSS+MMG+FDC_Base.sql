WITH
PARAMETRI AS
(
	SELECT
		UPPER(p_ats) p_ats,
		UPPER(p_asst) p_asst,
		p_anno,
		UPPER(p_periodo) p_periodo,
		UPPER(p_vac) p_vac,
		DECODE
		( 
			p_periodo, 
			'Q1', TO_DATE( '01/01/' || p_anno, 'DD/MM/YYYY'), 
			'Q2', TO_DATE( '01/04/' || p_anno, 'DD/MM/YYYY'), 
			'Q3', TO_DATE( '01/07/' || p_anno, 'DD/MM/YYYY'), 
			'Q4', TO_DATE( '01/10/' || p_anno, 'DD/MM/YYYY'),
			--
			'Q1-2', TO_DATE( '01/01/' || p_anno, 'DD/MM/YYYY'), 
			'Q1-3', TO_DATE( '01/01/' || p_anno, 'DD/MM/YYYY'), 
			'Q1-4', TO_DATE( '01/01/' || p_anno, 'DD/MM/YYYY'), 
			--
			'Q2-3', TO_DATE( '01/04/' || p_anno, 'DD/MM/YYYY'), 
			'Q2-4', TO_DATE( '01/04/' || p_anno, 'DD/MM/YYYY'),
			--							
			'Q3-4', TO_DATE( '01/07/' || p_anno, 'DD/MM/YYYY'), 
			--
			'M01', TO_DATE( '01/01/' || p_anno, 'DD/MM/YYYY'), 
			'M02', TO_DATE( '01/02/' || p_anno, 'DD/MM/YYYY'), 
			'M03', TO_DATE( '01/03/' || p_anno, 'DD/MM/YYYY'), 
			'M04', TO_DATE( '01/04/' || p_anno, 'DD/MM/YYYY'), 
			'M05', TO_DATE( '01/05/' || p_anno, 'DD/MM/YYYY'), 
			'M06', TO_DATE( '01/06/' || p_anno, 'DD/MM/YYYY'), 
			'M07', TO_DATE( '01/07/' || p_anno, 'DD/MM/YYYY'), 
			'M08', TO_DATE( '01/08/' || p_anno, 'DD/MM/YYYY'), 
			'M09', TO_DATE( '01/09/' || p_anno, 'DD/MM/YYYY'), 
			'M10', TO_DATE( '01/10/' || p_anno, 'DD/MM/YYYY'), 
			'M11', TO_DATE( '01/11/' || p_anno, 'DD/MM/YYYY'), 
			'M12', TO_DATE( '01/12/' || p_anno, 'DD/MM/YYYY'), 
			--
			NULL 
		) p_periodo_inizio, 
		DECODE
		( 
			p_periodo, 
			'Q1', TO_DATE( '31/03/' || p_anno, 'DD/MM/YYYY'), 
			'Q2', TO_DATE( '30/06/' || p_anno, 'DD/MM/YYYY'), 
			'Q3', TO_DATE( '30/09/' || p_anno, 'DD/MM/YYYY'), 
			'Q4', TO_DATE( '31/12/' || p_anno, 'DD/MM/YYYY'), 
			--
			'Q1-2', TO_DATE( '30/06/' || p_anno, 'DD/MM/YYYY'), 
			'Q1-3', TO_DATE( '30/09/' || p_anno, 'DD/MM/YYYY'), 
			'Q1-4', TO_DATE( '31/12/' || p_anno, 'DD/MM/YYYY'), 
			--
			'Q2-3', TO_DATE( '30/09/' || p_anno, 'DD/MM/YYYY'), 
			'Q2-4', TO_DATE( '31/12/' || p_anno, 'DD/MM/YYYY'),
			--							
			'Q3-4', TO_DATE( '31/12/' || p_anno, 'DD/MM/YYYY'), 
			--		
			'M01', TO_DATE( '31/01/' || p_anno, 'DD/MM/YYYY'), 
			'M02', TO_DATE( '01/03/' || p_anno, 'DD/MM/YYYY')-1, -- 1°marzo-1 per bisestili
			'M03', TO_DATE( '31/03/' || p_anno, 'DD/MM/YYYY'), 
			'M04', TO_DATE( '30/04/' || p_anno, 'DD/MM/YYYY'), 
			'M05', TO_DATE( '31/05/' || p_anno, 'DD/MM/YYYY'), 
			'M06', TO_DATE( '30/06/' || p_anno, 'DD/MM/YYYY'), 
			'M07', TO_DATE( '31/07/' || p_anno, 'DD/MM/YYYY'), 
			'M08', TO_DATE( '31/08/' || p_anno, 'DD/MM/YYYY'), 
			'M09', TO_DATE( '30/09/' || p_anno, 'DD/MM/YYYY'), 
			'M10', TO_DATE( '31/10/' || p_anno, 'DD/MM/YYYY'), 
			'M11', TO_DATE( '30/11/' || p_anno, 'DD/MM/YYYY'), 
			'M12', TO_DATE( '31/12/' || p_anno, 'DD/MM/YYYY'), 
			--
			NULL 
		) p_periodo_fine
	FROM
	(
		SELECT
			'&1' p_ats, 
			'&2' p_asst, 
			'&3' p_anno,
			'&4' p_periodo,
			DECODE('&5', 'FLU', '3', 'C19', '2', 'ALT', 'ALT', 'FLU+C19', 'FLU+C19','ALL') p_vac, 
			'&6' p_freq
		FROM DUAL
	)
)
, 				
NOMI_COMM AS
(
   SELECT
        nce.NOME_COMMERCIALE_PK NC_PK,
        COALESCE(ncb.DN_DESCRIZIONE, nce.DN_DESCRIZIONE) AS NC_DES, 
        COALESCE(nce.NR_DOSI_PER_FIALA,ncb.NR_DOSI_PER_FIALA, 1) NC_DOSIFIALA,
        COALESCE(nce.FL_COVID,ncb.FL_COVID, '0') FL_COVID,
        ncav.DN_DESCRIZIONE_BREVE_ASSOCIAZIONE_VACCINALE DES_ASS_VAC, 
        asvc.DN_AV_DESCRIZIONE_BREVE DES_BREVE, 
        vax.DN_DESCRIZIONE_BREVE MACROASSOCIAZIONE
--        , nce.FL_OBSOLETO 
--        , ncb.FL_OBSOLETO
    FROM 
		PARAMETRI, 
        ARVAX_APPROVVIGIONAMENTO.NOME_COMMERCIALE nce
        LEFT JOIN ARVAX_APPROVVIGIONAMENTO.NOME_COMMERCIALE ncb ON ( nce.ID_NOME_COMMERCIALE_BREVE = ncb.NOME_COMMERCIALE_PK  )
        LEFT JOIN ARVAX_APPROVVIGIONAMENTO.ASS_NOME_COMMERCIALE_ASSOCIAZIONE_VACCINALE ncav ON ( ncav.ID_NOME_COMMERCIALE = nce.NOME_COMMERCIALE_PK and ncav.FL_OBSOLETO = '0' )
        LEFT JOIN ARVAX_PROGRAMMAZIONE.ASSOCIAZIONE_VACCINALE asvc ON asvc.CD_AV_CODICE = ncav.CD_CODICE_ASSOCIAZIONE_VACCINALE
        LEFT JOIN ARVAX_PROGRAMMAZIONE.ASS_VACCINO_ASSOCIAZIONE_VACCINALE avav ON avav.ID_ASSOCIAZIONE_VACCINALE = asvc.ASSOCIAZIONE_VACCINALE_PK
        LEFT JOIN ARVAX_PROGRAMMAZIONE.VACCINO vax ON vax.VACCINO_PK = avav.ID_VACCINO
    WHERE 1=1 
    AND NVL(nce.FL_OBSOLETO, '0' ) = '0' 
    AND NVL(ncb.FL_OBSOLETO, '0' ) = '0'
    --AND vax.VACCINO_PK IN ('2', '3')
	AND 
	( 
		( PARAMETRI.p_vac = 'ALL' ) 
		OR 
		( PARAMETRI.p_vac = 'ALT' AND vax.VACCINO_PK NOT IN ('2', '3') ) 
		OR 
		( PARAMETRI.p_vac = 'FLU+C19' AND vax.VACCINO_PK IN ('2', '3') ) 
		OR 
		( PARAMETRI.p_vac = '3' AND vax.VACCINO_PK = '3' ) 
		OR 
		( PARAMETRI.p_vac = '2' AND vax.VACCINO_PK = '2' ) 
	)
)
,
CENVAC AS
(
	SELECT 
		centro.CENTRO_VACCINALE_PK ID_CENTRO
		, ats.CD_ATS_CODICE COD_ATS
		, ats.DN_DESCRIZIONE as ATS
		, asst.CD_CODICE COD_ASST
		, asst.DN_DESCRIZIONE as ASST
		, tipo_centro.DN_SIGLA AS TIPO_CV
		, centro.CD_CODICE AS CODICE_CENTRO
		, centro.DN_NOME AS CENTRO
	FROM 
		PARAMETRI, 
		ARVAX_PROGRAMMAZIONE.CENTRO_VACCINALE centro 
		INNER JOIN ARVAX_PROGRAMMAZIONE.TIPO_CENTRO_VACCINALE tipo_centro ON tipo_centro.TIPO_CENTRO_VACCINALE_PK = centro.ID_TIPO_CENTRO_VACCINALE 
		INNER JOIN ARVAX_PROGRAMMAZIONE.ATS ats ON ats.ATS_PK = centro.ID_ATS
		LEFT JOIN ARVAX_PROGRAMMAZIONE.ASST asst ON ( asst.ASST_PK = centro.ID_ASST and asst.ID_ATS = ats.ATS_PK ) 
	WHERE 1=1 
--	AND tipo_centro.DN_SIGLA IN ('FDC')	
--	AND tipo_centro.DN_SIGLA IN ('MMG','PLS')	
	AND tipo_centro.DN_SIGLA IN ('UDOSS','CVPA', 'CVPR')	
	AND ( ( PARAMETRI.p_ats = 'ALL' AND ats.CD_ATS_CODICE IN ('321','322','323','324','325','326','327','328')) OR ( PARAMETRI.p_ats <> 'ALL' AND '030' || ats.CD_ATS_CODICE = PARAMETRI.p_ats ) )
	AND ( ( PARAMETRI.p_asst = 'ALL' ) OR ( PARAMETRI.p_asst <> 'ALL' AND asst.cd_codice = PARAMETRI.p_asst ) )
	--AND centro.CENTRO_VACCINALE_PK = '22199'
)
,
TRASFERIMENTI AS
(
    SELECT
        ID_CENTRO
        , COD_ATS
        , ATS
        , COD_ASST
        , ASST
        , TIPO_CV
        , CODICE_CENTRO
        , CENTRO
        , MACROASSOCIAZIONE
        , AIC
        , NC_DES 
        , sum(decode( TIPO_TRSF, 'WAIT', QUANTITA, 0 )) dosi_wait
        , sum(decode( TIPO_TRSF, 'IN', QUANTITA, 0 )) dosi_in
        , sum(decode( TIPO_TRSF, 'OUT', QUANTITA, 0 )) dosi_out
        , sum(decode( TIPO_TRSF, 'GIAC', QUANTITA, 0 )) dosi_giac

--        NC_PK, 
--        TIPO_TRSF, 
--        TIPO_MOVIMENTO, 
--        DATA_MOVIMENTO, 
--        QUANTITA, 
--        PK_LOTTO, 
--        ID_LOTTO, 
--        COD_LOTTO, 
--        DESC_LOTTO, 
--        , id_stato_congelamento
--        , nr_quantita
--        , NC_DOSIFIALA
--        , ID_TIPO_MOVIMENTO
--        , ID_TRASFERIMENTO
--        , ID_STATO_TRASFERIMENTO
    FROM
    (
        -- in 
        select distinct
            'IN' TIPO_TRSF
--            CENVAC.COD_ATS ATS, 
--            CENVAC.COD_ASST ASST, 
--            CENVAC.ID_CENTRO ID_CV, 
            , CENVAC.ID_CENTRO
            , CENVAC.COD_ATS
            , CENVAC.ATS
            , CENVAC.COD_ASST
            , CENVAC.ASST
            , CENVAC.TIPO_CV
            , CENVAC.CODICE_CENTRO
            , CENVAC.CENTRO
            ,
            tmov.DN_NOME TIPO_MOVIMENTO, 
            TRUNC(mov.TM_MOVIMENTO) DATA_MOVIMENTO, 
            NOMI_COMM.NC_PK, 
            NOMI_COMM.NC_DES, 
            CASE NVL( ltin.id_stato_congelamento, 'DILUITO' )
                WHEN 'CONGELATO' then mov.nr_quantita * NOMI_COMM.NC_DOSIFIALA
                WHEN 'DISPONIBILE' then mov.nr_quantita * NOMI_COMM.NC_DOSIFIALA
                ELSE mov.nr_quantita
            END QUANTITA, 
            
            ltin.LOTTO_PK PK_LOTTO, 
            mov.ID_LOTTO_INGRESSO ID_LOTTO, 
            ltin.CD_CODICE COD_LOTTO, 
            ncin.DN_DESCRIZIONE DESC_LOTTO, 
            ncin.CD_AIC AIC, 
            NOMI_COMM.MACROASSOCIAZIONE
            
            , ltin.id_stato_congelamento
            , mov.nr_quantita
            , NOMI_COMM.NC_DOSIFIALA
            , mov.ID_TIPO_MOVIMENTO
            , mov.ID_TRASFERIMENTO
            , trsf.ID_STATO_TRASFERIMENTO
            
        from 
			PARAMETRI, 
            ARVAX_APPROVVIGIONAMENTO.movimento mov
            INNER JOIN CENVAC ON CENVAC.ID_CENTRO = mov.ID_CV_DESTINAZIONE
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.tipo_movimento tmov ON tmov.TIPO_MOVIMENTO_PK = mov.ID_TIPO_MOVIMENTO
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.LOTTO ltin ON ltin.LOTTO_PK = mov.ID_LOTTO_INGRESSO
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.NOME_COMMERCIALE ncin ON ncin.NOME_COMMERCIALE_PK = ltin.ID_NOME_COMMERCIALE
            LEFT JOIN ARVAX_APPROVVIGIONAMENTO.TRASFERIMENTO trsf ON trsf.TRASFERIMENTO_PK = mov.ID_TRASFERIMENTO
            INNER JOIN NOMI_COMM ON NOMI_COMM.NC_PK = ncin.NOME_COMMERCIALE_PK
        where 1 = 1 
        and trunc(mov.TM_MOVIMENTO ) >= p_periodo_inizio
        and 
        (
            (
                UPPER(mov.ID_TIPO_MOVIMENTO) in ( 'CARICO' /*, 'TRASFERIMENTO' */ )
                and mov.ID_TRASFERIMENTO IS NOT NULL
                AND UPPER(trsf.ID_STATO_TRASFERIMENTO) = 'COMPLETED'
            )            
            OR 
            (
                UPPER(mov.ID_TIPO_MOVIMENTO) in ( 'CARICO') 
                and mov.ID_TRASFERIMENTO IS NULL
                and mov.ID_CV_ORIGINE = mov.ID_CV_DESTINAZIONE
            )
        ) 
        
        UNION --wait

        select distinct
            'WAIT' TIPO_TRSF 
--            CENVAC.COD_ATS ATS, 
--            CENVAC.COD_ASST ASST, 
--            CENVAC.ID_CENTRO ID_CV, 
            , CENVAC.ID_CENTRO
            , CENVAC.COD_ATS
            , CENVAC.ATS
            , CENVAC.COD_ASST
            , CENVAC.ASST
            , CENVAC.TIPO_CV
            , CENVAC.CODICE_CENTRO
            , CENVAC.CENTRO
            ,
            tmov.DN_NOME TIPO_MOVIMENTO, 
            TRUNC(mov.TM_MOVIMENTO) DATA_MOVIMENTO, 
            NOMI_COMM.NC_PK, 
            NOMI_COMM.NC_DES, 
            CASE NVL( ltin.id_stato_congelamento, 'DILUITO' )
                WHEN 'CONGELATO' then mov.nr_quantita * NOMI_COMM.NC_DOSIFIALA
                WHEN 'DISPONIBILE' then mov.nr_quantita * NOMI_COMM.NC_DOSIFIALA
                ELSE mov.nr_quantita
            END QUANTITA,  
                      
            ltin.LOTTO_PK PK_LOTTO, 
            mov.ID_LOTTO_INGRESSO ID_LOTTO, 
            ltin.CD_CODICE COD_LOTTO, 
            ncin.DN_DESCRIZIONE DESC_LOTTO, 
            ncin.CD_AIC AIC, 
            NOMI_COMM.MACROASSOCIAZIONE
            
            , ltin.id_stato_congelamento
            , mov.nr_quantita
            , NOMI_COMM.NC_DOSIFIALA
            , mov.ID_TIPO_MOVIMENTO
            , mov.ID_TRASFERIMENTO
            , trsf.ID_STATO_TRASFERIMENTO
            
        from 
			PARAMETRI, 
            ARVAX_APPROVVIGIONAMENTO.movimento mov
            INNER JOIN CENVAC ON CENVAC.ID_CENTRO = mov.ID_CV_DESTINAZIONE
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.tipo_movimento tmov ON tmov.TIPO_MOVIMENTO_PK = mov.ID_TIPO_MOVIMENTO
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.LOTTO ltin ON ltin.LOTTO_PK = mov.ID_LOTTO_INGRESSO
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.NOME_COMMERCIALE ncin ON ncin.NOME_COMMERCIALE_PK = ltin.ID_NOME_COMMERCIALE
            LEFT JOIN ARVAX_APPROVVIGIONAMENTO.TRASFERIMENTO trsf ON trsf.TRASFERIMENTO_PK = mov.ID_TRASFERIMENTO
            INNER JOIN NOMI_COMM ON NOMI_COMM.NC_PK = ncin.NOME_COMMERCIALE_PK
        where 1 = 1 
        and trunc(mov.TM_MOVIMENTO ) >= p_periodo_inizio
        and UPPER(mov.ID_TIPO_MOVIMENTO) = 'TRASFERIMENTO'
        AND UPPER(trsf.ID_STATO_TRASFERIMENTO) IN ('SENT', 'DRAFT' )
        
        UNION --out
        
        select distinct
            'OUT' TIPO_TRSF 
--            CENVAC.COD_ATS ATS, 
--            CENVAC.COD_ASST ASST, 
--            CENVAC.ID_CENTRO ID_CV, 
            , CENVAC.ID_CENTRO
            , CENVAC.COD_ATS
            , CENVAC.ATS
            , CENVAC.COD_ASST
            , CENVAC.ASST
            , CENVAC.TIPO_CV
            , CENVAC.CODICE_CENTRO
            , CENVAC.CENTRO
            ,
            tmov.DN_NOME TIPO_MOVIMENTO, 
            TRUNC(mov.TM_MOVIMENTO) DATA_MOVIMENTO, 
            NOMI_COMM.NC_PK, 
            NOMI_COMM.NC_DES, 
            CASE NVL( ltout.id_stato_congelamento, 'DILUITO' )
                WHEN 'CONGELATO' then mov.nr_quantita * NOMI_COMM.NC_DOSIFIALA
                WHEN 'DISPONIBILE' then mov.nr_quantita * NOMI_COMM.NC_DOSIFIALA
                ELSE mov.nr_quantita
            END QUANTITA, 
            
            ltout.LOTTO_PK PK_LOTTO, 
            mov.ID_LOTTO_USCITA ID_LOTTO, 
            ltout.CD_CODICE COD_LOTTO, 
            ncout.DN_DESCRIZIONE DESC_LOTTO, 
            ncout.CD_AIC AIC, 
            NOMI_COMM.MACROASSOCIAZIONE
            
            , ltout.id_stato_congelamento
            , mov.nr_quantita
            , NOMI_COMM.NC_DOSIFIALA
            , mov.ID_TIPO_MOVIMENTO
            , mov.ID_TRASFERIMENTO
            , trsf.ID_STATO_TRASFERIMENTO
            
        from 
			PARAMETRI, 
            ARVAX_APPROVVIGIONAMENTO.movimento mov
            INNER JOIN CENVAC ON CENVAC.ID_CENTRO = mov.ID_CV_ORIGINE
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.tipo_movimento tmov ON tmov.TIPO_MOVIMENTO_PK = mov.ID_TIPO_MOVIMENTO
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.LOTTO ltout ON ltout.LOTTO_PK = mov.ID_LOTTO_USCITA
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.NOME_COMMERCIALE ncout ON ncout.NOME_COMMERCIALE_PK = ltout.ID_NOME_COMMERCIALE
            LEFT JOIN ARVAX_APPROVVIGIONAMENTO.TRASFERIMENTO trsf ON trsf.TRASFERIMENTO_PK = mov.ID_TRASFERIMENTO
            INNER JOIN NOMI_COMM ON NOMI_COMM.NC_PK = ncout.NOME_COMMERCIALE_PK
        where 1 = 1 
        and mov.ID_CV_DESTINAZIONE <>  mov.ID_CV_ORIGINE
        and trunc(mov.TM_MOVIMENTO ) >= p_periodo_inizio
        and UPPER(mov.ID_TIPO_MOVIMENTO) in ( 'SCARICO', 'BONIFICA', 'TRASFERIMENTO' )
        AND UPPER(trsf.ID_STATO_TRASFERIMENTO) = 'COMPLETED' 
        
        UNION -- GIACENZE    
 
        SELECT 
            'GIAC' TIPO_TRSF
            , CENVAC.ID_CENTRO
            , CENVAC.COD_ATS
            , CENVAC.ATS
            , CENVAC.COD_ASST
            , CENVAC.ASST
            , CENVAC.TIPO_CV
            , CENVAC.CODICE_CENTRO
            , CENVAC.CENTRO
            ,
			
			NULL TIPO_MOVIMENTO,
			NULL DATA_MOVIMENTO, 

            NOMI_COMM.NC_PK,
            NOMI_COMM.NC_DES,

            CASE NVL( l.id_stato_congelamento, 'DILUITO' )
                WHEN 'CONGELATO' then COALESCE(lq.qt_reale, lq.qt_nominale) * NOMI_COMM.NC_DOSIFIALA
                WHEN 'DISPONIBILE' then COALESCE(lq.qt_reale, lq.qt_nominale) * NOMI_COMM.NC_DOSIFIALA
                ELSE COALESCE(lq.qt_reale, lq.qt_nominale)
            END QUANTITA,

            l.LOTTO_PK PK_LOTTO, 
            NULL ID_LOTTO, 
            l.CD_CODICE COD_LOTTO, 
            nc.DN_DESCRIZIONE DESC_LOTTO, 
            nc.CD_AIC AIC, 
            NOMI_COMM.MACROASSOCIAZIONE

            , l.id_stato_congelamento
            , COALESCE(lq.qt_reale, lq.qt_nominale) nr_quantita
            , NOMI_COMM.NC_DOSIFIALA
            , NULL ID_TIPO_MOVIMENTO
            , NULL ID_TRASFERIMENTO
            , NULL ID_STATO_TRASFERIMENTO
			
        FROM 
			PARAMETRI, 
            ARVAX_APPROVVIGIONAMENTO.LOTTO l
            INNER JOIN CENVAC ON CENVAC.ID_CENTRO = l.id_centro_vaccinale
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.lotto_quantita lq on (lq.id_lotto = l.lotto_pk)
            INNER JOIN NOMI_COMM ON NOMI_COMM.NC_PK = l.id_NOME_COMMERCIALE
            INNER JOIN ARVAX_APPROVVIGIONAMENTO.nome_commerciale nc on (nc.NOME_COMMERCIALE_PK = l.id_NOME_COMMERCIALE)
        WHERE 1=1 
        AND COALESCE(lq.qt_reale, lq.qt_nominale) > 0
        --AND lq.ID_STATO_LOTTO not in ('SCADUTO')
        AND lq.ID_STATO_LOTTO in ('ATTIVO', 'BONIFICATO')
        AND TRUNC( l.tm_scadenza ) > sysdate+1
           
    )
    group by 
        ID_CENTRO
        , COD_ATS
        , ATS
        , COD_ASST
        , ASST
        , TIPO_CV
        , CODICE_CENTRO
        , CENTRO
        , MACROASSOCIAZIONE
        , AIC
        , NC_DES    
)
,
SOMMINISTRAZIONI AS 
(
    SELECT 
        COD_ATS,
        COD_ASST, 
        ID_CENTRO, 
        MACROASSOCIAZIONE,
        --NC_PK, 
        NOME_COMMERCIALE_BREVE,
        CD_AIC, 
        --LOTTO_SOMM CD_LOTTO, 
        SUM(UNDER65) NR_SOMM_UNDER65, 
        SUM(OVER65) NR_SOMM_OVER65
    FROM
    (
        SELECT DISTINCT 
            CENVAC.COD_ATS
            , CENVAC.COD_ASST
            , v.ID_CENTRO_VACCINALE AS ID_CENTRO
            , v.TM_SOMMINISTRAZIONE 
            , cit.CD_CODICE_IDENTIFICATIVO
            , NOMI_COMM.MACROASSOCIAZIONE
            , CASE 
                  WHEN FLOOR(MONTHS_BETWEEN(v.TM_SOMMINISTRAZIONE, cit.DT_DATA_NASCITA)/12) <= 65 THEN 1
                  ELSE 0
              END UNDER65
            , CASE 
                  WHEN FLOOR(MONTHS_BETWEEN(v.TM_SOMMINISTRAZIONE, cit.DT_DATA_NASCITA)/12) > 65 THEN 1
                  ELSE 0
              END OVER65
            , NOMI_COMM.NC_PK
            , NVL(NOMI_COMM.NC_DES,'farmaco mancante') NOME_COMMERCIALE_BREVE 
            , v.CD_AIC
            , DECODE( NOMI_COMM.FL_COVID, '1', lot.ID_LOTTO_SECONDO_LIVELLO, v.id_lotto ) LOTTO_SOMM
            , v.id_lotto
--            , lot.LOTTO_PK
--            , lot.ID_LOTTO_SECONDO_LIVELLO
--            , NOMI_COMM.FL_COVID
        FROM 
			PARAMETRI, 
            ARVAX_USERMGR.CITTADINO_VACCINAZIONE v
            INNER JOIN CENVAC ON v.ID_CENTRO_VACCINALE = CENVAC.ID_CENTRO
            INNER JOIN ARVAX_USERMGR.CITTADINO cit on cit.CITTADINO_PK = v.ID_CITTADINO
            --INNER JOIN ARVAX_PROGRAMMAZIONE.ASS_VACCINO_ASSOCIAZIONE_VACCINALE avav ON avav.ID_ASSOCIAZIONE_VACCINALE = v.ID_ASSOCIAZIONE_VACCINALE
            --INNER JOIN ARVAX_PROGRAMMAZIONE.VACCINO vaccino ON vaccino.VACCINO_PK = avav.ID_VACCINO
            LEFT JOIN NOMI_COMM ON NOMI_COMM.NC_PK = v.ID_LOTTO_NOME_COMMERCIALE
            LEFT JOIN ARVAX_APPROVVIGIONAMENTO.LOTTO lot on lot.CD_CODICE = v.CD_LOTTO
        WHERE 1 = 1 
        and trunc( v.TM_SOMMINISTRAZIONE ) >= p_periodo_inizio
        and cit.FL_MERGE = 0
        AND v.FL_CONSENSO <> '0'
        AND v.FL_IDONEITA <> '0'
        AND NVL(v.FL_DELETE, '0') = '0' 
        AND v.DN_CREATO_DA not in ('Migrazione', 'Poste', 'Ministero')
        AND v.DN_MODIFICATO_DA not in ('Migrazione', 'Poste', 'Ministero')
    )
    GROUP BY
        COD_ATS,
        COD_ASST, 
        ID_CENTRO, 
        MACROASSOCIAZIONE,
        --NC_PK, 
        NOME_COMMERCIALE_BREVE,
        CD_AIC
        --, LOTTO_SOMM
)
SELECT
    COD_ATS                COD_ATS
    , ATS                  DESC_ATS
    , COD_ASST             COD_ASST
    , ASST                 DESC_ASST
    , TIPO_CV              TIPO_STRUTTURA
    , CODICE_CENTRO        CODICE_STRUTTURA
    , CENTRO               STRUTTURA
    , MACROASSOCIAZIONE    MACROASSOCIAZIONE
    , NC_DES               NOME_COMMERCIALE_BREVE
    
    , SUM( NVL( dosi_wait, 0 ) )        DOSI_IN_SOSPESO          
    , SUM( NVL( dosi_in, 0 ) )          DOSI_ENTRATE              
    , SUM( NVL( NR_SOMM_UNDER65, 0 ) )  DOSI_SOMM_UNDER_65
    , SUM( NVL( NR_SOMM_OVER65, 0 ) )   DOSI_SOMM_OVER_65
    , SUM( NVL( dosi_out, 0 ) )         DOSI_USCITE
    , SUM( NVL( dosi_giac, 0 ) )        DOSI_IN_GIACENZA
    
    --, SUM( NVL( dosi_wait, 0 ) ) + SUM( NVL( dosi_in, 0 ) ) - SUM( NVL( NR_SOMM_UNDER65, 0 ) ) - SUM( NVL( NR_SOMM_OVER65, 0 ) ) - SUM( NVL( dosi_out, 0 ) ) - SUM( NVL( dosi_giac, 0 ) ) quadratura
FROM
(
    SELECT 
        TRASFERIMENTI.COD_ATS               
        , TRASFERIMENTI.ATS                 
        , TRASFERIMENTI.COD_ASST            
        , TRASFERIMENTI.ASST                
        , TRASFERIMENTI.TIPO_CV             
        , TRASFERIMENTI.CODICE_CENTRO       
        , TRASFERIMENTI.CENTRO              
        , TRASFERIMENTI.MACROASSOCIAZIONE   
        , TRASFERIMENTI.NC_DES              
    --    ,
    --    TRASFERIMENTI.AIC, 
    --    TRASFERIMENTI.PK_LOTTO
    --    ,
        , TRASFERIMENTI.dosi_wait           
        , TRASFERIMENTI.dosi_in
        , SOMMINISTRAZIONI.NR_SOMM_UNDER65
        , SOMMINISTRAZIONI.NR_SOMM_OVER65
        , TRASFERIMENTI.dosi_out
        , TRASFERIMENTI.dosi_giac

    --    decode( TRASFERIMENTI.TIPO_TRSF, 'WAIT', TRASFERIMENTI.QUANTITA, 0 ) dosi_wait,
    --    decode( TRASFERIMENTI.TIPO_TRSF, 'IN', TRASFERIMENTI.QUANTITA, 0 ) dosi_in,
    --    decode( TRASFERIMENTI.TIPO_TRSF, 'OUT', TRASFERIMENTI.QUANTITA, 0 ) dosi_out,
    --    SOMMINISTRAZIONI.NR_SOMM_UNDER65, 
    --    SOMMINISTRAZIONI.NR_SOMM_OVER65, 
    --    decode( TRASFERIMENTI.TIPO_TRSF, 'GIAC', TRASFERIMENTI.QUANTITA, 0 ) dosi_giac

    FROM 
        TRASFERIMENTI
        LEFT JOIN SOMMINISTRAZIONI ON 
        ( 
            SOMMINISTRAZIONI.COD_ATS = TRASFERIMENTI.COD_ATS
            AND 
            SOMMINISTRAZIONI.COD_ASST = TRASFERIMENTI.COD_ASST
            AND 
            SOMMINISTRAZIONI.ID_CENTRO = TRASFERIMENTI.CODICE_CENTRO
            AND 
            SOMMINISTRAZIONI.CD_AIC = TRASFERIMENTI.AIC
    --        AND 
    --        SOMMINISTRAZIONI.CD_LOTTO = TRASFERIMENTI.PK_LOTTO
        ) 
    --GROUP BY
    --   TRASFERIMENTI.COD_ATS
    --    , TRASFERIMENTI.ATS
    --    , TRASFERIMENTI.COD_ASST
    --    , TRASFERIMENTI.ASST
    --    , TRASFERIMENTI.TIPO_CV
    --    , TRASFERIMENTI.CODICE_CENTRO
    --    , TRASFERIMENTI.CENTRO
    --    , TRASFERIMENTI.MACROASSOCIAZIONE
    --    , TRASFERIMENTI.NC_DES
    --    
)
group by 
    COD_ATS
    , ATS
    , COD_ASST
    , ASST
    , TIPO_CV
    , CODICE_CENTRO
    , CENTRO
    , MACROASSOCIAZIONE
    , NC_DES
order by
    COD_ATS
    , ATS
    , COD_ASST
    , ASST
    , TIPO_CV
    , CODICE_CENTRO
    , CENTRO
    , MACROASSOCIAZIONE
    , NC_DES
   ; 