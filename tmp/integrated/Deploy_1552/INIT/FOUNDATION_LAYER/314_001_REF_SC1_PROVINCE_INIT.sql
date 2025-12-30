CREATE PROCEDURE [CN_Synapse_project_PROC].[REF_SC1_PROVINCE_INIT] 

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

BEGIN -- REF_TGT

	TRUNCATE TABLE [CN_RDV].[REF_SC1_PROVINCE] ;

	WITH [PREP_EXCEP] AS 
	( 
		SELECT 
			  [INI_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
			, CONVERT(int, NULL ) AS [DV_LOAD_CYCLE_ID]
			, [INI_SRC].[CITY] AS [CITY]
			, [INI_SRC].[PROVINCE] AS [PROVINCE]
		FROM [SC1_SRC].[PROVINCE] [INI_SRC]
		UNION 
		SELECT 
			  [MEX_EX_SRC].[KEY_ATTRIBUTE_VARCHAR] AS [POSTAL_CODE]
			, CONVERT(int, [MEX_EX_SRC].[DV_LOAD_CYCLE_ID] ) AS [DV_LOAD_CYCLE_ID]
			, [MEX_EX_SRC].[ATTRIBUTE_VARCHAR] AS [CITY]
			, [MEX_EX_SRC].[ATTRIBUTE_VARCHAR] AS [PROVINCE]
		FROM [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_EX_SRC]
	)
	INSERT INTO [CN_RDV].[REF_SC1_PROVINCE](
		 [POSTAL_CODE]
		,[DV_LOAD_CYCLE_ID]
		,[LOAD_DATE]
		,[CITY]
		,[PROVINCE]
	)
	SELECT 
		  [PREP_EXCEP].[POSTAL_CODE] AS [POSTAL_CODE]
		, COALESCE([PREP_EXCEP].[DV_LOAD_CYCLE_ID],[LCI_SRC].[DV_LOAD_CYCLE_ID]) AS [DV_LOAD_CYCLE_ID]
		, [LCI_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [PREP_EXCEP].[CITY] AS [CITY]
		, [PREP_EXCEP].[PROVINCE] AS [PROVINCE]
	FROM [PREP_EXCEP] [PREP_EXCEP]
	INNER JOIN [SC1_MTD].[LOAD_CYCLE_INFO] [LCI_SRC] ON  1 = 1
	;
END;



END;

 
 
