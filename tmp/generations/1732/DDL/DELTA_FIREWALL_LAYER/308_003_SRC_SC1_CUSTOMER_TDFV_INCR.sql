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


CREATE VIEW [SC1_DFV].[VW_CUSTOMER]  AS 
	WITH [DELTA_WINDOW] AS 
	( 
		SELECT 
			  [LWT_SRC].[FMC_BEGIN_LW_TIMESTAMP] AS [FMC_BEGIN_LW_TIMESTAMP]
			, [LWT_SRC].[FMC_END_LW_TIMESTAMP] AS [FMC_END_LW_TIMESTAMP]
		FROM [SC1_MTD].[FMC_LOADING_WINDOW_TABLE] [LWT_SRC]
	)
	, [DELTA_VIEW_FILTER] AS 
	( 
		SELECT 
			  [CDC_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, [CDC_SRC].[JRN_FLAG] AS [JRN_FLAG]
			, CAST('S'  AS VARCHAR(MAX)) AS [RECORD_TYPE]
			, [CDC_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [CDC_SRC].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
			, [CDC_SRC].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
			, [CDC_SRC].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
		FROM [SC1_SRC].[CUSTOMER_cdc] [CDC_SRC]
		INNER JOIN [DELTA_WINDOW] [DELTA_WINDOW] ON  1 = 1
		WHERE  [CDC_SRC].[cdc_timestamp] > [DELTA_WINDOW].[FMC_BEGIN_LW_TIMESTAMP] AND [CDC_SRC].[cdc_timestamp] <= [DELTA_WINDOW].[FMC_END_LW_TIMESTAMP]
	)
	, [DELTA_VIEW] AS 
	( 
		SELECT 
			  [DELTA_VIEW_FILTER].[cdc_timestamp] AS [cdc_timestamp]
			, [DELTA_VIEW_FILTER].[JRN_FLAG] AS [JRN_FLAG]
			, [DELTA_VIEW_FILTER].[RECORD_TYPE] AS [RECORD_TYPE]
			, [DELTA_VIEW_FILTER].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [DELTA_VIEW_FILTER].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
			, [DELTA_VIEW_FILTER].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
			, [DELTA_VIEW_FILTER].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
		FROM [DELTA_VIEW_FILTER] [DELTA_VIEW_FILTER]
	)
	, [PREPJOINBK] AS 
	( 
		SELECT 
			  [DELTA_VIEW].[cdc_timestamp] AS [cdc_timestamp]
			, [DELTA_VIEW].[JRN_FLAG] AS [JRN_FLAG]
			, [DELTA_VIEW].[RECORD_TYPE] AS [RECORD_TYPE]
			, COALESCE([DELTA_VIEW].[CUSTOMER_ID], CONVERT(INT, [MEX_BK_SRC].[KEY_ATTRIBUTE_INT], 1)) AS [CUSTOMER_ID]
			, [DELTA_VIEW].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
			, [DELTA_VIEW].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
			, [DELTA_VIEW].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
		FROM [DELTA_VIEW] [DELTA_VIEW]
		INNER JOIN [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_BK_SRC] ON  1 = 1
		WHERE  [MEX_BK_SRC].[RECORD_TYPE] = 'N'
	)
	SELECT 
		  [PREPJOINBK].[cdc_timestamp] AS [cdc_timestamp]
		, [PREPJOINBK].[JRN_FLAG] AS [JRN_FLAG]
		, [PREPJOINBK].[RECORD_TYPE] AS [RECORD_TYPE]
		, [PREPJOINBK].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [PREPJOINBK].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
		, [PREPJOINBK].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
		, [PREPJOINBK].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
	FROM [PREPJOINBK] [PREPJOINBK]
	;

 
 
