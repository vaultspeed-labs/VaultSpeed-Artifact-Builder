CREATE PROCEDURE [CN_Synapse_project_PROC].[HUB_SC1_CUSTOMER_INCR] 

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

BEGIN -- HUB_TGT

	WITH [CHANGE_SET] AS 
	( 
		SELECT 
			  [STG_SRC1].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
			, [STG_SRC1].[LOAD_DATE] AS [LOAD_DATE]
			, [STG_SRC1].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, 0 AS [LOGPOSITION]
			, [STG_SRC1].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
			, [STG_SRC1].[SRC_BK] AS [SRC_BK]
			, 0 AS [GENERAL_ORDER]
		FROM [SC1_STG].[CUSTOMER] [STG_SRC1]
		WHERE  [STG_SRC1].[RECORD_TYPE] = 'S'
	)
	, [MIN_LOAD_TIME] AS 
	( 
		SELECT 
			  [CHANGE_SET].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
			, [CHANGE_SET].[LOAD_DATE] AS [LOAD_DATE]
			, [CHANGE_SET].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, [CHANGE_SET].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
			, [CHANGE_SET].[SRC_BK] AS [SRC_BK]
			, ROW_NUMBER()OVER(PARTITION BY [CHANGE_SET].[CUSTOMER_HKEY] ORDER BY [CHANGE_SET].[GENERAL_ORDER],
				[CHANGE_SET].[LOAD_DATE],[CHANGE_SET].[LOGPOSITION]) AS [DUMMY]
		FROM [CHANGE_SET] [CHANGE_SET]
	)
	INSERT INTO [CN_RDV].[HUB_CUSTOMER](
		 [CUSTOMER_HKEY]
		,[LOAD_DATE]
		,[DV_LOAD_CYCLE_ID]
		,[CUSTOMER_CODE_BK]
		,[SRC_BK]
	)
	SELECT 
		  [MIN_LOAD_TIME].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
		, [MIN_LOAD_TIME].[LOAD_DATE] AS [LOAD_DATE]
		, [MIN_LOAD_TIME].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [MIN_LOAD_TIME].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
		, [MIN_LOAD_TIME].[SRC_BK] AS [SRC_BK]
	FROM [MIN_LOAD_TIME] [MIN_LOAD_TIME]
	LEFT OUTER JOIN [CN_RDV].[HUB_CUSTOMER] [HUB_SRC] ON  [MIN_LOAD_TIME].[CUSTOMER_HKEY] = [HUB_SRC].[CUSTOMER_HKEY]
	WHERE  [MIN_LOAD_TIME].[DUMMY] = 1 AND [HUB_SRC].[CUSTOMER_HKEY] is NULL
	;
END;



END;

 
 
