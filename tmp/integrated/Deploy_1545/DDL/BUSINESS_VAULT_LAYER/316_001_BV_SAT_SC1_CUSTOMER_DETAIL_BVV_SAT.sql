/*
 __     __          _ _                           _      __  ___  __   __   
 \ \   / /_ _ _   _| | |_ ___ ____   ___  ___  __| |     \ \/ _ \/ /  /_/   
  \ \ / / _` | | | | | __/ __|  _ \ / _ \/ _ \/ _` |      \/ / \ \/ /\      
   \ V / (_| | |_| | | |_\__ \ |_) |  __/  __/ (_| |      / / \/\ \/ /      
    \_/ \__,_|\__,_|_|\__|___/ .__/ \___|\___|\__,_|     /_/ \/_/\__/       
                             |_|                                            

Vaultspeed version: 5.7.4.21, generation date: 2025/12/29 15:37:33
DV_NAME: CN - Release: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID(2) - Comment: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID - Release date: 2025/07/23 09:58:16, 
BV release: init(1) - Comment: initial release - Release date: 2025/07/23 11:58:43, 
SRC_NAME: SC1 - Release: SC1(5) - Comment: Add reference table province - Release date: 2025/03/24 09:37:25
 */


CREATE VIEW [CN_BDV].[SAT_SC1_CUSTOMER_DETAIL]  AS 
	SELECT 
		  [DVT_SRC].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
		, [DVT_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [DVT_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [DVT_SRC].[LOAD_END_DATE] AS [LOAD_END_DATE]
		, [DVT_SRC].[HASH_DIFF] AS [HASH_DIFF]
		, [DVT_SRC].[DELETE_FLAG] AS [DELETE_FLAG]
		, [DVT_SRC].[cdc_timestamp] AS [cdc_timestamp]
		, [DVT_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [DVT_SRC].[REF_POSTAL_CODE_FK] AS [REF_POSTAL_CODE_FK]
		, [DVT_SRC].[CUSTOMER_CODE] AS [CUSTOMER_CODE]
		, [DVT_SRC].[CUSTOMER_NAME] AS [CUSTOMER_NAME]
		, [DVT_SRC].[EMAIL] AS [EMAIL]
		, [DVT_SRC].[PHONE_NUMBER] AS [PHONE_NUMBER]
		, [DVT_SRC].[ADDRESS] AS [ADDRESS]
		, [DVT_SRC].[CITY] AS [CITY]
		, [DVT_SRC].[COUNTRY] AS [COUNTRY]
		, [DVT_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
		, [DVT_SRC].[DATE_OF_BIRTH] AS [DATE_OF_BIRTH]
	FROM [CN_RDV].[SAT_SC1_CUSTOMER_DETAIL] [DVT_SRC]
	;

 
 
