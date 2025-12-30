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


CREATE VIEW [CN_BDV].[LND_CUSTOMER_ADDRESS]  AS 
	SELECT 
		  [DVT_SRC].[LND_CUSTOMER_ADDRESS_HKEY] AS [LND_CUSTOMER_ADDRESS_HKEY]
		, [DVT_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [DVT_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, [DVT_SRC].[CUSTOMER_HKEY] AS [CUSTOMER_HKEY]
		, [DVT_SRC].[ADDRESS_HKEY] AS [ADDRESS_HKEY]
	FROM [CN_RDV].[LND_CUSTOMER_ADDRESS] [DVT_SRC]
	;

 
 
