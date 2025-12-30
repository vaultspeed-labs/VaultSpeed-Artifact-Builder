CREATE PROCEDURE [CN_Synapse_project_PROC].[REF_SC1_PROVINCE_INCR] 

AS 
/*
 __     __          _ _                           _      __  ___  __   __   
 \ \   / /_ _ _   _| | |_ ___ ____   ___  ___  __| |     \ \/ _ \/ /  /_/   
  \ \ / / _` | | | | | __/ __|  _ \ / _ \/ _ \/ _` |      \/ / \ \/ /\      
   \ V / (_| | |_| | | |_\__ \ |_) |  __/  __/ (_| |      / / \/\ \/ /      
    \_/ \__,_|\__,_|_|\__|___/ .__/ \___|\___|\__,_|     /_/ \/_/\__/       
                             |_|                                            

Vaultspeed version: 5.7.4.21, generation date: 2025/12/29 15:37:04
DV_NAME: CN - Release: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID(2) - Comment: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID - Release date: 2025/07/23 09:58:16, 
BV release: init(1) - Comment: initial release - Release date: 2025/07/23 11:58:43, 
SRC_NAME: SC1 - Release: SC1(5) - Comment: Add reference table province - Release date: 2025/03/24 09:37:25
 */


BEGIN 

BEGIN -- REF_UPD_TGT

	WITH [CHANGE_SET] AS 
	( 
		SELECT 
			  [TDFV_MIV_SRC].[CITY] AS [CITY]
			, [TDFV_MIV_SRC].[PROVINCE] AS [PROVINCE]
			, [TDFV_MIV_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
			, [TDFV_MIV_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, ROW_NUMBER()OVER(PARTITION BY [TDFV_MIV_SRC].[POSTAL_CODE] ORDER BY [TDFV_MIV_SRC].[cdc_timestamp] DESC) AS [DUMMY]
		FROM [SC1_DFV].[VW_PROVINCE] [TDFV_MIV_SRC]
	)
	, [MIV] AS 
	( 
		SELECT 
			  [CHANGE_SET].[CITY] AS [CITY]
			, [CHANGE_SET].[PROVINCE] AS [PROVINCE]
			, [CHANGE_SET].[POSTAL_CODE] AS [POSTAL_CODE]
			, [LCI_MIV_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, [LCI_MIV_SRC].[LOAD_DATE] AS [LOAD_DATE]
		FROM [CHANGE_SET] [CHANGE_SET]
		INNER JOIN [SC1_MTD].[LOAD_CYCLE_INFO] [LCI_MIV_SRC] ON  1 = 1
		WHERE  [CHANGE_SET].[DUMMY] = 1
	)
	UPDATE [CN_RDV].[REF_SC1_PROVINCE]

	SET 
		 [CITY] =  [MIV].[CITY]
		,[PROVINCE] =  [MIV].[PROVINCE]
		,[DV_LOAD_CYCLE_ID] =  [MIV].[DV_LOAD_CYCLE_ID]
		,[LOAD_DATE] =  [MIV].[LOAD_DATE]
	FROM  [MIV]
	JOIN [CN_RDV].[REF_SC1_PROVINCE] [REF_UPD_TGT] ON 1 = 1 
	WHERE [REF_UPD_TGT].[POSTAL_CODE] =  [MIV].[POSTAL_CODE]
	;
END;


BEGIN -- REF_TGT

	WITH [NEW_SET] AS 
	( 
		SELECT 
			  [TDFV_SRC].[CITY] AS [CITY]
			, [TDFV_SRC].[PROVINCE] AS [PROVINCE]
			, [TDFV_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
			, [TDFV_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, ROW_NUMBER()OVER(PARTITION BY [TDFV_SRC].[POSTAL_CODE] ORDER BY [TDFV_SRC].[cdc_timestamp] DESC) AS [DUMMY]
		FROM [SC1_DFV].[VW_PROVINCE] [TDFV_SRC]
	)
	INSERT INTO [CN_RDV].[REF_SC1_PROVINCE](
		 [POSTAL_CODE]
		,[DV_LOAD_CYCLE_ID]
		,[LOAD_DATE]
		,[CITY]
		,[PROVINCE]
	)
	SELECT 
		  [NEW_SET].[POSTAL_CODE] AS [POSTAL_CODE]
		, [LCI_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [LCI_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [NEW_SET].[CITY] AS [CITY]
		, [NEW_SET].[PROVINCE] AS [PROVINCE]
	FROM [NEW_SET] [NEW_SET]
	INNER JOIN [SC1_MTD].[LOAD_CYCLE_INFO] [LCI_SRC] ON  1 = 1
	LEFT OUTER JOIN [CN_RDV].[REF_SC1_PROVINCE] [REF_SRC] ON  [NEW_SET].[POSTAL_CODE] = [REF_SRC].[POSTAL_CODE]
	WHERE  [NEW_SET].[DUMMY] = 1 AND [REF_SRC].[POSTAL_CODE] IS NULL
	;
END;



END;

 
 
