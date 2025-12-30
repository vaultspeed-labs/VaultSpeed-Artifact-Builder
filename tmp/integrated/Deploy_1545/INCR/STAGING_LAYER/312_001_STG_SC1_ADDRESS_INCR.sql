CREATE PROCEDURE [CN_Synapse_project_PROC].[STG_SC1_ADDRESS_INCR] 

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

	TRUNCATE TABLE [SC1_STG].[ADDRESS] ;

	WITH [CALC_HASH_KEYS] AS 
	( 
		SELECT 
			  UPPER(CONVERT(VARCHAR(40),HASHBYTES('SHA1',CONVERT(VARCHAR(MAX),  'SC1' + '\#' + [EXT_SRC].[ADDRESS_ID_BK] +
				'\#' )),2)) AS [ADDRESS_HKEY]
			, [EXT_SRC].[LOAD_DATE] AS [LOAD_DATE]
			, [EXT_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, CAST('SC1'  AS VARCHAR(MAX)) AS [SRC_BK]
			, [EXT_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, [EXT_SRC].[JRN_FLAG] AS [JRN_FLAG]
			, [EXT_SRC].[RECORD_TYPE] AS [RECORD_TYPE]
			, [EXT_SRC].[ADDRESS_ID] AS [ADDRESS_ID]
			, [EXT_SRC].[ADDRESS_ID_BK] AS [ADDRESS_ID_BK]
			, [EXT_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [EXT_SRC].[STREET] AS [STREET]
			, [EXT_SRC].[CITY] AS [CITY]
			, [EXT_SRC].[STATE] AS [STATE]
			, [EXT_SRC].[COUNTRY] AS [COUNTRY]
			, [EXT_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
		FROM [SC1_EXT].[ADDRESS] [EXT_SRC]
		INNER JOIN [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_SRC] ON  [MEX_SRC].[RECORD_TYPE] = 'U'
	)
	INSERT INTO [SC1_STG].[ADDRESS](
		 [ADDRESS_HKEY]
		,[LOAD_DATE]
		,[DV_LOAD_CYCLE_ID]
		,[SRC_BK]
		,[cdc_timestamp]
		,[JRN_FLAG]
		,[RECORD_TYPE]
		,[ADDRESS_ID]
		,[ADDRESS_ID_BK]
		,[CUSTOMER_ID]
		,[STREET]
		,[CITY]
		,[STATE]
		,[COUNTRY]
		,[POSTAL_CODE]
	)
	SELECT 
		  [CALC_HASH_KEYS].[ADDRESS_HKEY] AS [ADDRESS_HKEY]
		, [CALC_HASH_KEYS].[LOAD_DATE] AS [LOAD_DATE]
		, [CALC_HASH_KEYS].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [CALC_HASH_KEYS].[SRC_BK] AS [SRC_BK]
		, [CALC_HASH_KEYS].[cdc_timestamp] AS [cdc_timestamp]
		, [CALC_HASH_KEYS].[JRN_FLAG] AS [JRN_FLAG]
		, [CALC_HASH_KEYS].[RECORD_TYPE] AS [RECORD_TYPE]
		, [CALC_HASH_KEYS].[ADDRESS_ID] AS [ADDRESS_ID]
		, [CALC_HASH_KEYS].[ADDRESS_ID_BK] AS [ADDRESS_ID_BK]
		, [CALC_HASH_KEYS].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [CALC_HASH_KEYS].[STREET] AS [STREET]
		, [CALC_HASH_KEYS].[CITY] AS [CITY]
		, [CALC_HASH_KEYS].[STATE] AS [STATE]
		, [CALC_HASH_KEYS].[COUNTRY] AS [COUNTRY]
		, [CALC_HASH_KEYS].[POSTAL_CODE] AS [POSTAL_CODE]
	FROM [CALC_HASH_KEYS] [CALC_HASH_KEYS]
	;
END;



END;

 
 
