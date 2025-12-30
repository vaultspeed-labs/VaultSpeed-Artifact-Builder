CREATE PROCEDURE [CN_Synapse_project_PROC].[SAT_SC1_CUSTOMERDETAIL_INIT] 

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

BEGIN -- SAT_TGT_DEL

	DELETE  FROM [CN_RDV].[SAT_SC1_CUSTOMER_DETAIL] 
	WHERE  1 = 1

	;
END;


BEGIN -- SAT_TGT

	WITH [STG_SRC] AS 
	( 
		SELECT 
			  [STG_INR_SRC].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
			, [STG_INR_SRC].[LOAD_DATE] AS [LOAD_DATE]
			, CONVERT(DATETIME2, '31/12/2999 23:59:59' , 103) AS [LOAD_END_DATE]
			, [STG_INR_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
			, UPPER(CONVERT(VARCHAR(40),HASHBYTES('SHA1',CONVERT(VARCHAR(MAX),
				COALESCE(REPLACE(REPLACE(RTRIM(REPLACE(REPLACE(  REPLACE(COALESCE(TRIM([STG_INR_SRC].[CUSTOMER_CODE]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( [STG_INR_SRC].[CUSTOMER_NAME]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( [STG_INR_SRC].[EMAIL]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( [STG_INR_SRC].[PHONE_NUMBER]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( [STG_INR_SRC].[ADDRESS]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( [STG_INR_SRC].[CITY]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( [STG_INR_SRC].[COUNTRY]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( [STG_INR_SRC].[POSTAL_CODE]),'~'),'\#','\' + '\#')+ '\#' +  REPLACE(COALESCE(TRIM( CONVERT(VARCHAR(300), [STG_INR_SRC].[DATE_OF_BIRTH], 103)),'~'),'\#','\' + '\#')+ '\#' ,' ','~' + '\#'),'\#' + '~',' ')),' ','\#' + '~'),'~' + '\#',' '),'~') )),2)) AS [HASH_DIFF]
			, 'N' AS [DELETE_FLAG]
			, [STG_INR_SRC].[cdc_timestamp] AS [cdc_timestamp]
			, [STG_INR_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
			, [STG_INR_SRC].[REF_POSTAL_CODE_FK] AS [REF_POSTAL_CODE_FK]
			, [STG_INR_SRC].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
			, [STG_INR_SRC].[CUSTOMER_NAME] AS [CUSTOMER_NAME]
			, [STG_INR_SRC].[EMAIL] AS [EMAIL]
			, [STG_INR_SRC].[PHONE_NUMBER] AS [PHONE_NUMBER]
			, [STG_INR_SRC].[ADDRESS] AS [ADDRESS]
			, [STG_INR_SRC].[CITY] AS [CITY]
			, [STG_INR_SRC].[COUNTRY] AS [COUNTRY]
			, [STG_INR_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
			, [STG_INR_SRC].[DATE_OF_BIRTH] AS [DATE_OF_BIRTH]
			, ROW_NUMBER()OVER(PARTITION BY [STG_INR_SRC].[CUSTOMER_HKEY] ORDER BY [STG_INR_SRC].[LOAD_DATE]) AS [DUMMY]
		FROM [SC1_STG].[CUSTOMER_DETAIL] [STG_INR_SRC]
	)
	INSERT INTO [CN_RDV].[SAT_SC1_CUSTOMER_DETAIL](
		 [CUSTOMER_HKEY]
		,[LOAD_DATE]
		,[LOAD_END_DATE]
		,[DV_LOAD_CYCLE_ID]
		,[HASH_DIFF]
		,[DELETE_FLAG]
		,[cdc_timestamp]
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
		  [STG_SRC].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
		, [STG_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [STG_SRC].[LOAD_END_DATE] AS [LOAD_END_DATE]
		, [STG_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [STG_SRC].[HASH_DIFF] AS [HASH_DIFF]
		, [STG_SRC].[DELETE_FLAG] AS [DELETE_FLAG]
		, [STG_SRC].[cdc_timestamp] AS [cdc_timestamp]
		, [STG_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [STG_SRC].[REF_POSTAL_CODE_FK] AS [REF_POSTAL_CODE_FK]
		, [STG_SRC].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
		, [STG_SRC].[CUSTOMER_NAME] AS [CUSTOMER_NAME]
		, [STG_SRC].[EMAIL] AS [EMAIL]
		, [STG_SRC].[PHONE_NUMBER] AS [PHONE_NUMBER]
		, [STG_SRC].[ADDRESS] AS [ADDRESS]
		, [STG_SRC].[CITY] AS [CITY]
		, [STG_SRC].[COUNTRY] AS [COUNTRY]
		, [STG_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
		, [STG_SRC].[DATE_OF_BIRTH] AS [DATE_OF_BIRTH]
	FROM [STG_SRC] [STG_SRC]
	WHERE  [STG_SRC].[DUMMY] = 1
	;
END;



END;

 
 
