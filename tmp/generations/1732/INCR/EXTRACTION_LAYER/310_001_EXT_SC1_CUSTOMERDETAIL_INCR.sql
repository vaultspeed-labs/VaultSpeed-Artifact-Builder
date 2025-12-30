CREATE PROCEDURE [CN_Synapse_project_PROC].[EXT_SC1_CUSTOMERDETAIL_INCR] 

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
SET @table_name = 'CUSTOMER_DETAIL'; 
BEGIN -- EXT_TGT

	TRUNCATE TABLE [SC1_EXT].[CUSTOMER_DETAIL] ;

	WITH [CALCULATE_BK] AS 
	( 
		SELECT 
			  [TDFV_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, COALESCE([TDFV_SRC].[JRN_FLAG],[MEX_SRC].[ATTRIBUTE_VARCHAR]) AS [JRN_FLAG]
			, [TDFV_SRC].[RECORD_TYPE] AS [RECORD_TYPE]
			, [TDFV_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [TDFV_SRC].[REF_POSTAL_CODE_FK] AS [REF_POSTAL_CODE_FK]
			, [TDFV_SRC].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
			, [TDFV_SRC].[CUSTOMER_NAME] AS [CUSTOMER_NAME]
			, [TDFV_SRC].[EMAIL] AS [EMAIL]
			, [TDFV_SRC].[PHONE_NUMBER] AS [PHONE_NUMBER]
			, [TDFV_SRC].[ADDRESS] AS [ADDRESS]
			, [TDFV_SRC].[CITY] AS [CITY]
			, [TDFV_SRC].[COUNTRY] AS [COUNTRY]
			, [TDFV_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
			, [TDFV_SRC].[DATE_OF_BIRTH] AS [DATE_OF_BIRTH]
		FROM [SC1_DFV].[VW_CUSTOMER_DETAIL] [TDFV_SRC]
		INNER JOIN [SC1_MTD].[MTD_EXCEPTION_RECORDS] [MEX_SRC] ON  1 = 1
		WHERE  [MEX_SRC].[RECORD_TYPE] = 'N'
	)
	, [EXT_UNION] AS 
	( 
		SELECT 
			  [LCI_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, CONVERT(DATETIME2, NULL , 103) AS [LOAD_DATE]
			, [CALCULATE_BK].[cdc_timestamp] AS [cdc_timestamp]
			, [CALCULATE_BK].[JRN_FLAG] AS [JRN_FLAG]
			, [CALCULATE_BK].[RECORD_TYPE] AS [RECORD_TYPE]
			, [CALCULATE_BK].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [CALCULATE_BK].[REF_POSTAL_CODE_FK] AS [REF_POSTAL_CODE_FK]
			, [CALCULATE_BK].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
			, [CALCULATE_BK].[CUSTOMER_NAME] AS [CUSTOMER_NAME]
			, [CALCULATE_BK].[EMAIL] AS [EMAIL]
			, [CALCULATE_BK].[PHONE_NUMBER] AS [PHONE_NUMBER]
			, [CALCULATE_BK].[ADDRESS] AS [ADDRESS]
			, [CALCULATE_BK].[CITY] AS [CITY]
			, [CALCULATE_BK].[COUNTRY] AS [COUNTRY]
			, [CALCULATE_BK].[POSTAL_CODE] AS [POSTAL_CODE]
			, [CALCULATE_BK].[DATE_OF_BIRTH] AS [DATE_OF_BIRTH]
		FROM [CALCULATE_BK] [CALCULATE_BK]
		INNER JOIN [SC1_MTD].[LOAD_CYCLE_INFO] [LCI_SRC] ON  1 = 1
	)
	INSERT INTO [SC1_EXT].[CUSTOMER_DETAIL](
		 [DV_LOAD_CYCLE_ID]
		,[LOAD_DATE]
		,[cdc_timestamp]
		,[JRN_FLAG]
		,[RECORD_TYPE]
		,[CUSTOMER_ID]
		,[REF_POSTAL_CODE_FK]
		,[CUSTOMER_CODE]
		,[CUSTOMER_NAME]
		,[EMAIL]
		,[PHONE_NUMBER]
		,[ADDRESS]
		,[CITY]
		,[COUNTRY]
		,[POSTAL_CODE]
		,[DATE_OF_BIRTH]
	)
	SELECT 
		  [EXT_UNION].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [EXT_UNION].[LOAD_DATE] AS [LOAD_DATE]
		, [EXT_UNION].[cdc_timestamp] AS [cdc_timestamp]
		, [EXT_UNION].[JRN_FLAG] AS [JRN_FLAG]
		, [EXT_UNION].[RECORD_TYPE] AS [RECORD_TYPE]
		, [EXT_UNION].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [EXT_UNION].[REF_POSTAL_CODE_FK] AS [REF_POSTAL_CODE_FK]
		, [EXT_UNION].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
		, [EXT_UNION].[CUSTOMER_NAME] AS [CUSTOMER_NAME]
		, [EXT_UNION].[EMAIL] AS [EMAIL]
		, [EXT_UNION].[PHONE_NUMBER] AS [PHONE_NUMBER]
		, [EXT_UNION].[ADDRESS] AS [ADDRESS]
		, [EXT_UNION].[CITY] AS [CITY]
		, [EXT_UNION].[COUNTRY] AS [COUNTRY]
		, [EXT_UNION].[POSTAL_CODE] AS [POSTAL_CODE]
		, [EXT_UNION].[DATE_OF_BIRTH] AS [DATE_OF_BIRTH]
	FROM [EXT_UNION] [EXT_UNION]
OPTION (LABEL = 'QUERYIDCUSTOMER_DETAIL') 	;
END;



END;

 
 
