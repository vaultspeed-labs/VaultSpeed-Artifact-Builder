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


CREATE VIEW [CN_BDV].[SAT_SC1_ADDRESS_BUS_DATE]  AS 
	WITH [BUSINESSDATE_TGT] AS 
	( 
		SELECT 
			  [CALENDAR].[CTRL_CURRENT_BUSINESS_DAT] AS [CTRL_CURRENT_BUSINESS_DAT]
			, [CALENDAR].[LAST_UPDATE_DAT] AS [LAST_UPDATE_DAT]
			, COALESCE(LEAD([CALENDAR].[LAST_UPDATE_DAT])OVER(ORDER BY [CALENDAR].[CTRL_CURRENT_BUSINESS_DAT]),
				DATEADD(day,1,[CALENDAR].[LAST_UPDATE_DAT]) AS [LAST_UPDATE_DAT_NEXT]
		FROM [SCHEMANAME].[TABLENAME] [CALENDAR]
	)
	SELECT 
		  [SAT_SRC].[ADDRESS_HKEY] AS [ADDRESS_HKEY]
		, [SAT_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [SAT_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [SAT_SRC].[cdc_timestamp] AS [cdc_timestamp]
		, [SAT_SRC].[ADDRESS_ID] AS [ADDRESS_ID]
		, [SAT_SRC].[CUSTOMER_ID] AS [CUSTOMER_ID]
		, [SAT_SRC].[STREET] AS [STREET]
		, [SAT_SRC].[CITY] AS [CITY]
		, [SAT_SRC].[STATE] AS [STATE]
		, [SAT_SRC].[COUNTRY] AS [COUNTRY]
		, [SAT_SRC].[POSTAL_CODE] AS [POSTAL_CODE]
		, [BUSINESSDATE_TGT].[CALC_BUS_DATE] AS [CALC_BUS_DATE]
	FROM [CN_RDV].[SAT_SC1_ADDRESS] [SAT_SRC]
	INNER JOIN [BUSINESSDATE_TGT] [BUSINESSDATE_TGT] ON  [SAT_SRC].[cdc_timestamp] > [BUSINESSDATE_TGT].[LAST_UPDATE_DAT] AND [SAT_SRC].[cdc_timestamp] <= 
		[BUSINESSDATE_TGT].[LAST_UPDATE_DAT_NEXT]
	;

 
 
