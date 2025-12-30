CREATE PROCEDURE [CN_Synapse_project_PROC].[EXT_SC1_CUSTOMER_INCR] 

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
DECLARE
 @row_count int;
DECLARE @a_load_cycle_id int;
DECLARE @table_name varchar(4000);
DECLARE @load_start_date datetime2;
DECLARE @load_end_date datetime2;
DECLARE @log_message varchar(4000);
 
SET @a_load_cycle_id = (
  SELECT
      [DV_LOAD_CYCLE_ID]
  FROM
        [SC1_MTD].[LOAD_CYCLE_INFO] 
         );
SET @load_start_date = CURRENT_TIMESTAMP;
SET @table_name = 'CUSTOMER'; 
BEGIN -- EXT_TGT

	TRUNCATE TABLE [SC1_EXT].[CUSTOMER] ;

	WITH [CALCULATE_BK] AS 
	( 
		SELECT 
			  [TDFV_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, COALESCE([TDFV_SRC].[JRN_FLAG],[MEX_SRC].[ATTRIBUTE_VARCHAR]) AS [JRN_FLAG]
			, [TDFV_SRC].[RECORD_TYPE] AS [RECORD_TYPE]
			, [TDFV_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, COALESCE(UPPER(REPLACE(TRIM( [TDFV_SRC].[CUSTOMER_CODE]),'\#','\' + '\#')),[MEX_SRC].[KEY_ATTRIBUTE_VARCHAR]) AS [CUSTOMER_CODE_BK]
			, [TDFV_SRC].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
			, [TDFV_SRC].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
		FROM [SC1_DFV].[VW_CUSTOMER] [TDFV_SRC]
		INNER JOIN [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_SRC] ON  1 = 1
		WHERE  [MEX_SRC].[RECORD_TYPE] = 'N'
	)
	, [EXT_UNION] AS 
	( 
		SELECT 
			  [LCI_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, dateadd(MICROSECOND, 2*row_number() over (PARTITION BY  [CALCULATE_BK].[CUSTOMER_CODE_BK]  ORDER BY  [CALCULATE_BK].[cdc_timestamp])
				, SYSDATETIME())   AS [LOAD_DATE]
			, [CALCULATE_BK].[cdc_timestamp] AS [cdc_timestamp]
			, [CALCULATE_BK].[JRN_FLAG] AS [JRN_FLAG]
			, [CALCULATE_BK].[RECORD_TYPE] AS [RECORD_TYPE]
			, [CALCULATE_BK].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [CALCULATE_BK].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
			, [CALCULATE_BK].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
			, [CALCULATE_BK].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
		FROM [CALCULATE_BK] [CALCULATE_BK]
		INNER JOIN [SC1_MTD].[LOAD_CYCLE_INFO] [LCI_SRC] ON  1 = 1
	)
	INSERT INTO [SC1_EXT].[CUSTOMER](
		 [DV_LOAD_CYCLE_ID]
		,[LOAD_DATE]
		,[cdc_timestamp]
		,[JRN_FLAG]
		,[RECORD_TYPE]
		,[CUSTOMER_ID]
		,[CUSTOMER_CODE_BK]
		,[CUSTOMER_FIRST_NAME]
		,[CUSTOMER_LAST_NAME]
	)
	SELECT 
		  [EXT_UNION].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [EXT_UNION].[LOAD_DATE] AS [LOAD_DATE]
		, [EXT_UNION].[cdc_timestamp] AS [cdc_timestamp]
		, [EXT_UNION].[JRN_FLAG] AS [JRN_FLAG]
		, [EXT_UNION].[RECORD_TYPE] AS [RECORD_TYPE]
		, [EXT_UNION].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [EXT_UNION].[CUSTOMER_CODE_BK] AS [CUSTOMER_CODE_BK]
		, [EXT_UNION].[CUSTOMER_FIRST_NAME] AS [CUSTOMER_FIRST_NAME]
		, [EXT_UNION].[CUSTOMER_LAST_NAME] AS [CUSTOMER_LAST_NAME]
	FROM [EXT_UNION] [EXT_UNION]
OPTION (LABEL = 'QUERYIDCUSTOMER') 	;
END;



END;

 
 
