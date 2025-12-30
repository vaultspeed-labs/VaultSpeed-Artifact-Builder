CREATE PROCEDURE [CN_Synapse_project_PROC].[EXT_SC1_CUSTOMERADDRESS_INIT] 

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
SET @table_name = 'CUSTOMER_ADDRESS'; 
BEGIN -- EXT_TGT

	TRUNCATE TABLE [SC1_EXT].[CUSTOMER_ADDRESS] ;

	WITH [LOAD_INIT_DATA] AS 
	( 
		SELECT 
			  CAST('I'  AS VARCHAR(MAX)) AS [JRN_FLAG]
			, CAST('S' AS VARCHAR(MAX)) AS [RECORD_TYPE]
			, COALESCE([INI_SRC].[CUSTOMER_ID], CONVERT(INT, [MEX_INR_SRC].[KEY_ATTRIBUTE_INT], 1)) AS [CUSTOMER_ID]
			, COALESCE([INI_SRC].[ADDRESS_ID], CONVERT(INT, [MEX_INR_SRC].[KEY_ATTRIBUTE_INT], 1)) AS [ADDRESS_ID]
			, [INI_SRC].[TYPE] AS [TYPE]
		FROM [SC1_SRC].[CUSTOMER_ADDRESS] [INI_SRC]
		INNER JOIN [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_INR_SRC] ON  [MEX_INR_SRC].[RECORD_TYPE] = 'N'
	)
	, [PREP_EXCEP] AS 
	( 
		SELECT 
			  [LOAD_INIT_DATA].[JRN_FLAG] AS [JRN_FLAG]
			, [LOAD_INIT_DATA].[RECORD_TYPE] AS [RECORD_TYPE]
			, CONVERT(int, NULL ) AS [DV_LOAD_CYCLE_ID]
			, [LOAD_INIT_DATA].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [LOAD_INIT_DATA].[ADDRESS_ID] AS [ADDRESS_ID]
			, [LOAD_INIT_DATA].[TYPE] AS [TYPE]
		FROM [LOAD_INIT_DATA] [LOAD_INIT_DATA]
		UNION ALL 
		SELECT 
			  CAST('I'  AS VARCHAR(MAX)) AS [JRN_FLAG]
			, [MEX_EXT_SRC].[RECORD_TYPE] AS [RECORD_TYPE]
			, CONVERT(int, [MEX_EXT_SRC].[DV_LOAD_CYCLE_ID] ) AS [DV_LOAD_CYCLE_ID]
			, CONVERT(INT, [MEX_EXT_SRC].[KEY_ATTRIBUTE_INT], 1) AS [CUSTOMER_ID]
			, CONVERT(INT, [MEX_EXT_SRC].[KEY_ATTRIBUTE_INT], 1) AS [ADDRESS_ID]
			, [MEX_EXT_SRC].[ATTRIBUTE_VARCHAR] AS [TYPE]
		FROM [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_EXT_SRC]
	)
	, [CALCULATE_BK] AS 
	( 
		SELECT 
			  COALESCE([PREP_EXCEP].[DV_LOAD_CYCLE_ID],[LCI_SRC].[DV_LOAD_CYCLE_ID]) AS [DV_LOAD_CYCLE_ID]
			, [LCI_SRC].[LOAD_DATE] AS [LOAD_DATE]
			, [LCI_SRC].[LOAD_DATE] AS [cdc_timestamp]
			, [PREP_EXCEP].[JRN_FLAG] AS [JRN_FLAG]
			, [PREP_EXCEP].[RECORD_TYPE] AS [RECORD_TYPE]
			, [PREP_EXCEP].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [PREP_EXCEP].[ADDRESS_ID] AS [ADDRESS_ID]
			, UPPER( CONVERT(VARCHAR(100), [PREP_EXCEP].[ADDRESS_ID])) AS [ADDRESS_ID_FK_ADDRESSID_BK]
			, [PREP_EXCEP].[TYPE] AS [TYPE]
		FROM [PREP_EXCEP] [PREP_EXCEP]
		INNER JOIN [SC1_MTD].[LOAD_CYCLE_INFO] [LCI_SRC] ON  1 = 1
		INNER JOIN [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_SRC] ON  1 = 1
		WHERE  [MEX_SRC].[RECORD_TYPE] = 'N'
	)
	INSERT INTO [SC1_EXT].[CUSTOMER_ADDRESS](
		 [DV_LOAD_CYCLE_ID]
		,[LOAD_DATE]
		,[cdc_timestamp]
		,[JRN_FLAG]
		,[RECORD_TYPE]
		,[CUSTOMER_ID]
		,[ADDRESS_ID]
		,[ADDRESS_ID_FK_ADDRESSID_BK]
		,[TYPE]
	)
	SELECT 
		  [CALCULATE_BK].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [CALCULATE_BK].[LOAD_DATE] AS [LOAD_DATE]
		, [CALCULATE_BK].[cdc_timestamp] AS [cdc_timestamp]
		, [CALCULATE_BK].[JRN_FLAG] AS [JRN_FLAG]
		, [CALCULATE_BK].[RECORD_TYPE] AS [RECORD_TYPE]
		, [CALCULATE_BK].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [CALCULATE_BK].[ADDRESS_ID] AS [ADDRESS_ID]
		, [CALCULATE_BK].[ADDRESS_ID_FK_ADDRESSID_BK] AS [ADDRESS_ID_FK_ADDRESSID_BK]
		, [CALCULATE_BK].[TYPE] AS [TYPE]
	FROM [CALCULATE_BK] [CALCULATE_BK]
OPTION (LABEL = 'QUERYIDCUSTOMER_ADDRESS') 	;
END;



END;

 
 
