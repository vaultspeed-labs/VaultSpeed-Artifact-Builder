CREATE PROCEDURE [CN_Synapse_project_PROC].[STG_SC2_CUSTOMER_INCR] 

AS 
/*
 __     __          _ _                           _      __  ___  __   __   
 \ \   / /_ _ _   _| | |_ ___ ____   ___  ___  __| |     \ \/ _ \/ /  /_/   
  \ \ / / _` | | | | | __/ __|  _ \ / _ \/ _ \/ _` |      \/ / \ \/ /\      
   \ V / (_| | |_| | | |_\__ \ |_) |  __/  __/ (_| |      / / \/\ \/ /      
    \_/ \__,_|\__,_|_|\__|___/ .__/ \___|\___|\__,_|     /_/ \/_/\__/       
                             |_|                                            

Vaultspeed version: 5.7.4.21, generation date: 2025/12/29 15:36:40
DV_NAME: CN - Release: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID(2) - Comment: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID - Release date: 2025/07/23 09:58:16, 
BV release: init(1) - Comment: initial release - Release date: 2025/07/23 11:58:43, 
SRC_NAME: SC2 - Release: SC2(1) - Comment:  - Release date: 2025/03/04 14:59:01
 */


BEGIN 

BEGIN -- STG_TGT

	TRUNCATE TABLE [SC2_STG].[CUSTOMER] ;

	WITH [CALC_HASH_KEYS] AS 
	( 
		SELECT 
			  UPPER(CONVERT(VARCHAR(40),HASHBYTES('SHA1',CONVERT(VARCHAR(MAX),  'SC1' + '\#' + [EXT_SRC].[CUSTOMER_CODE_BK] +
				'\#' )),2)) AS [CUSTOMER_HKEY]
			, [EXT_SRC].[LOAD_DATE] AS [LOAD_DATE]
			, [EXT_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, CAST('SC1'  AS VARCHAR(MAX)) AS [SRC_BK]
			, [EXT_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, [EXT_SRC].[JRN_FLAG] AS [JRN_FLAG]
			, [EXT_SRC].[RECORD_TYPE] AS [RECORD_TYPE]
			, [EXT_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [EXT_SRC].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
			, [EXT_SRC].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
			, [EXT_SRC].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
		FROM [SC2_EXT].[CUSTOMER] [EXT_SRC]
		INNER JOIN [SC2_MTD].[MTD_EXCEPTION_RECORDS] [MEX_SRC] ON  [MEX_SRC].[RECORD_TYPE] = 'U'
	)
	INSERT INTO [SC2_STG].[CUSTOMER](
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
		  [CALC_HASH_KEYS].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
		, [CALC_HASH_KEYS].[LOAD_DATE] AS [LOAD_DATE]
		, [CALC_HASH_KEYS].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [CALC_HASH_KEYS].[SRC_BK] AS [SRC_BK]
		, [CALC_HASH_KEYS].[cdc_timestamp] AS [cdc_timestamp]
		, [CALC_HASH_KEYS].[JRN_FLAG] AS [JRN_FLAG]
		, [CALC_HASH_KEYS].[RECORD_TYPE] AS [RECORD_TYPE]
		, [CALC_HASH_KEYS].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [CALC_HASH_KEYS].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
		, [CALC_HASH_KEYS].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
		, [CALC_HASH_KEYS].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
	FROM [CALC_HASH_KEYS] [CALC_HASH_KEYS]
	;
END;



END;

 
 
