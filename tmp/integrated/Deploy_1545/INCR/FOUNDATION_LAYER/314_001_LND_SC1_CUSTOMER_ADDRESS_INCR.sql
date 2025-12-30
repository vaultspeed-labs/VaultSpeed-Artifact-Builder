CREATE PROCEDURE [CN_Synapse_project_PROC].[LND_SC1_CUSTOMER_ADDRESS_INCR] 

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

BEGIN -- LND_TGT

	WITH [CHANGE_SET] AS 
	( 
		SELECT 
			  [STG_SRC1].[LND_CUSTOMER_ADDRESS_HKEY] AS [LND_CUSTOMER_ADDRESS_HKEY]
			, [STG_SRC1].[LOAD_DATE] AS [LOAD_DATE]
			, [STG_SRC1].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, [STG_SRC1].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
			, [STG_SRC1].[ADDRESS_HKEY] AS [ADDRESS_HKEY]
			, 0 AS [LOGPOSITION]
		FROM [SC1_STG].[CUSTOMER_ADDRESS] [STG_SRC1]
		WHERE  [STG_SRC1].[RECORD_TYPE] = 'S'
	)
	, [MIN_LOAD_TIME] AS 
	( 
		SELECT 
			  [CHANGE_SET].[LND_CUSTOMER_ADDRESS_HKEY] AS [LND_CUSTOMER_ADDRESS_HKEY]
			, [CHANGE_SET].[LOAD_DATE] AS [LOAD_DATE]
			, [CHANGE_SET].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, [CHANGE_SET].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
			, [CHANGE_SET].[ADDRESS_HKEY] AS [ADDRESS_HKEY]
			, ROW_NUMBER()OVER(PARTITION BY [CHANGE_SET].[LND_CUSTOMER_ADDRESS_HKEY] ORDER BY [CHANGE_SET].[LOAD_DATE],
				[CHANGE_SET].[LOGPOSITION]) AS [DUMMY]
		FROM [CHANGE_SET] [CHANGE_SET]
	)
	INSERT INTO [CN_RDV].[LND_CUSTOMER_ADDRESS](
		 [LND_CUSTOMER_ADDRESS_HKEY]
		,[LOAD_DATE]
		,[DV_LOAD_CYCLE_ID]
		,[CUSTOMER_HKEY]
		,[ADDRESS_HKEY]
	)
	SELECT 
		  [MIN_LOAD_TIME].[LND_CUSTOMER_ADDRESS_HKEY] AS [LND_CUSTOMER_ADDRESS_HKEY]
		, [MIN_LOAD_TIME].[LOAD_DATE] AS [LOAD_DATE]
		, [MIN_LOAD_TIME].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [MIN_LOAD_TIME].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
		, [MIN_LOAD_TIME].[ADDRESS_HKEY] AS [ADDRESS_HKEY]
	FROM [MIN_LOAD_TIME] [MIN_LOAD_TIME]
	LEFT OUTER JOIN [CN_RDV].[LND_CUSTOMER_ADDRESS] [LND_SRC] ON  [MIN_LOAD_TIME].[LND_CUSTOMER_ADDRESS_HKEY] = [LND_SRC].[LND_CUSTOMER_ADDRESS_HKEY]
	WHERE  [LND_SRC].[LND_CUSTOMER_ADDRESS_HKEY] IS NULL AND [MIN_LOAD_TIME].[DUMMY] = 1
	;
END;



END;

 
 
