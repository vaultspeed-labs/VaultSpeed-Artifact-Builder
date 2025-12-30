CREATE PROCEDURE [CN_Synapse_project_PROC].[LDS_SC1_CUSTOMERADDRESS_INIT] 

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

BEGIN -- LDS_TGT_DEL

	DELETE  FROM [CN_RDV].[LDS_SC1_CUSTOMER_ADDRESS] 
	WHERE  1 = 1

	;
END;


BEGIN -- LDS_TGT

	WITH [STG_DL_SRC] AS 
	( 
		SELECT 
			  [STG_DL_INR_SRC].[LND_CUSTOMER_ADDRESS_HKEY] AS [LND_CUSTOMER_ADDRESS_HKEY]
			, [STG_DL_INR_SRC].[ADDRESS_ID] AS [ADDRESS_ID]
			, [STG_DL_INR_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [STG_DL_INR_SRC].[LOAD_DATE] AS [LOAD_DATE]
			, [STG_DL_INR_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, CONVERT(DATETIME2, '31/12/2999 23:59:59' , 103) AS [LOAD_END_DATE]
			, UPPER(CONVERT(VARCHAR(40),HASHBYTES('SHA1',CONVERT(VARCHAR(MAX),
				COALESCE(REPLACE(REPLACE(RTRIM(REPLACE(REPLACE( REPLACE(COALESCE(TRIM([STG_DL_INR_SRC].[TYPE]),'~'),'\#','\' + '\#')+ '\#',' ','~' + '\#'),'\#' + '~',' ')),' ','\#' + '~'),'~' + '\#',' '),'~') )),2)) AS [HASH_DIFF]
			, 'N' AS [DELETE_FLAG]
			, [STG_DL_INR_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, [STG_DL_INR_SRC].[TYPE] AS [TYPE]
			, ROW_NUMBER()OVER(PARTITION BY [STG_DL_INR_SRC].[LND_CUSTOMER_ADDRESS_HKEY] ORDER BY [STG_DL_INR_SRC].[LOAD_DATE]) AS [DUMMY]
		FROM [SC1_STG].[CUSTOMER_ADDRESS] [STG_DL_INR_SRC]
	)
	INSERT INTO [CN_RDV].[LDS_SC1_CUSTOMER_ADDRESS](
		 [LND_CUSTOMER_ADDRESS_HKEY]
		,[ADDRESS_ID]
		,[CUSTOMER_ID]
		,[LOAD_DATE]
		,[DV_LOAD_CYCLE_ID]
		,[LOAD_END_DATE]
		,[HASH_DIFF]
		,[DELETE_FLAG]
		,[cdc_timestamp]
		,[TYPE]
	)
	SELECT 
		  [STG_DL_SRC].[LND_CUSTOMER_ADDRESS_HKEY] AS [LND_CUSTOMER_ADDRESS_HKEY]
		, [STG_DL_SRC].[ADDRESS_ID] AS [ADDRESS_ID]
		, [STG_DL_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [STG_DL_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [STG_DL_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [STG_DL_SRC].[LOAD_END_DATE] AS [LOAD_END_DATE]
		, [STG_DL_SRC].[HASH_DIFF] AS [HASH_DIFF]
		, [STG_DL_SRC].[DELETE_FLAG] AS [DELETE_FLAG]
		, [STG_DL_SRC].[cdc_timestamp] AS [cdc_timestamp]
		, [STG_DL_SRC].[TYPE] AS [TYPE]
	FROM [STG_DL_SRC] [STG_DL_SRC]
	WHERE  [STG_DL_SRC].[DUMMY] = 1
	;
END;



END;

 
 
