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



-- POINT_IN_TIME

PRINT 'CREATE TABLE [CN_BDV].[PIT_CUSTOMER_LOAD_DETAIL]'

CREATE TABLE [CN_BDV].[PIT_CUSTOMER_LOAD_DETAIL]
(
		 [PIT_HKEY] VARCHAR(8000)
		,[CUSTOMER_HKEY] VARCHAR(40)
		,[CUSTOMER_CODE_BK] VARCHAR(1500)
		,[SNAPSHOT_DTTM] DATETIME2(7)
		,[END_SNAPSHOT_DTTM] DATETIME2(7)
		,[SATEL_CUSTOMER_HKEY_SAT_SC1_CUSTOMER] VARCHAR(40)
		,[SATEL_CUSTOMER_HKEY_SAT_SC1_CUSTOMER_DETAIL] VARCHAR(40)
		,[SATEL_CUSTOMER_HKEY_SAT_SC2_CUSTOMER] VARCHAR(40)
		,[SATEL_CUSTOMER_HKEY_SAT_SC2_CUSTOMER_DETAIL] VARCHAR(40)
		,[SATEL_LOAD_DATE_SAT_SC1_CUSTOMER] DATETIME2(7)
		,[SATEL_LOAD_DATE_SAT_SC1_CUSTOMER_DETAIL] DATETIME2(7)
		,[SATEL_LOAD_DATE_SAT_SC2_CUSTOMER] DATETIME2(7)
		,[SATEL_LOAD_DATE_SAT_SC2_CUSTOMER_DETAIL] DATETIME2(7)
);



 
 
