CREATE PROCEDURE [CN_Synapse_project_PROC].[STG_SC1_CUSTOMER_INIT] 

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

BEGIN -- STG_TGT

	TRUNCATE TABLE [SC1_STG].[CUSTOMER] ;

	INSERT INTO [SC1_STG].[CUSTOMER](
		 [CUSTOMER_HKEY]
		,[LOAD_DATE]
		,[DV_LOAD_CYCLE_ID]
		,[SRC_BK]
		,[cdc_timestamp]
		,[JRN_FLAG]
		,[RECORD_TYPE]
		,[CUSTOMER_ID]
		,[CUSTOMER_CODE_BK]
		,[CUSTOMER_FIRST_NAME]
		,[CUSTOMER_LAST_NAME]
	)
	SELECT 
		  UPPER(CONVERT(VARCHAR(40),HASHBYTES('SHA1',CONVERT(VARCHAR(MAX),  'SC1' + '\#' + [EXT_SRC].[CUSTOMER_CODE_BK] +
			'\#' )),2)) AS [CUSTOMER_HKEY]
		, [EXT_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [EXT_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, 'SC1' AS [SRC_BK]
		, [EXT_SRC].[cdc_timestamp] AS [cdc_timestamp]
		, [EXT_SRC].[JRN_FLAG] AS [JRN_FLAG]
		, [EXT_SRC].[RECORD_TYPE] AS [RECORD_TYPE]
		, [EXT_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [EXT_SRC].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
		, [EXT_SRC].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
		, [EXT_SRC].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
	FROM [SC1_EXT].[CUSTOMER] [EXT_SRC]
	INNER JOIN [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_SRC] ON  [MEX_SRC].[RECORD_TYPE] = 'U'
	;
END;



END;

 
 
