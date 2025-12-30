/*
 __     __          _ _                           _      __  ___  __   __   
 \ \   / /_ _ _   _| | |_ ___ ____   ___  ___  __| |     \ \/ _ \/ /  /_/   
  \ \ / / _` | | | | | __/ __|  _ \ / _ \/ _ \/ _` |      \/ / \ \/ /\      
   \ V / (_| | |_| | | |_\__ \ |_) |  __/  __/ (_| |      / / \/\ \/ /      
    \_/ \__,_|\__,_|_|\__|___/ .__/ \___|\___|\__,_|     /_/ \/_/\__/       
                             |_|                                            

Vaultspeed version: 5.7.4.21, generation date: 2025/12/29 16:36:25
DV_NAME: CN - Release: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID(2) - Comment: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID - Release date: 2025/07/23 11:58:16
 */

/* DROP TABLES */

-- START

PRINT 'DROP TABLE [SC2_STG].[CUSTOMER]'
IF OBJECT_ID('[SC2_STG].[CUSTOMER]', 'U') IS NOT NULL
DROP TABLE [SC2_STG].[CUSTOMER];
PRINT 'DROP TABLE [SC2_STG].[CUSTOMER_DETAIL]'
IF OBJECT_ID('[SC2_STG].[CUSTOMER_DETAIL]', 'U') IS NOT NULL
DROP TABLE [SC2_STG].[CUSTOMER_DETAIL];
-- END


/* CREATE TABLES */

-- START


PRINT 'CREATE TABLE [SC2_STG].[CUSTOMER]'
CREATE TABLE [SC2_STG].[CUSTOMER]
(
    [CUSTOMER_HKEY] VARCHAR(40)
   ,[LOAD_DATE] DATETIME2(7)
   ,[SRC_BK] VARCHAR(200)
   ,[DV_LOAD_CYCLE_ID] INT
   ,[cdc_timestamp] DATETIME2(7)
   ,[JRN_FLAG] VARCHAR(8000)
   ,[RECORD_TYPE] VARCHAR(8000)
   ,[CUSTOMER_CODE_BK] VARCHAR(1500)
   ,[CUSTOMER_ID] INT
   ,[CUSTOMER_FIRST_NAME] VARCHAR(750)
   ,[CUSTOMER_LAST_NAME] VARCHAR(750)
);



PRINT 'CREATE TABLE [SC2_STG].[CUSTOMER_DETAIL]'
CREATE TABLE [SC2_STG].[CUSTOMER_DETAIL]
(
    [CUSTOMER_HKEY] VARCHAR(40)
   ,[LOAD_DATE] DATETIME2(7)
   ,[SRC_BK] VARCHAR(200)
   ,[DV_LOAD_CYCLE_ID] INT
   ,[cdc_timestamp] DATETIME2(7)
   ,[JRN_FLAG] VARCHAR(8000)
   ,[RECORD_TYPE] VARCHAR(8000)
   ,[CUSTOMER_CODE_FK_CUSTOMERID_BK] VARCHAR(1500)
   ,[CUSTOMER_ID] INT
   ,[CUSTOMER_CODE] VARCHAR(150)
   ,[CUSTOMER_NAME] VARCHAR(300)
   ,[EMAIL] VARCHAR(300)
   ,[PHONE_NUMBER] VARCHAR(60)
   ,[ADDRESS] VARCHAR(765)
   ,[CITY] VARCHAR(300)
   ,[COUNTRY] VARCHAR(300)
   ,[POSTAL_CODE] VARCHAR(60)
   ,[DATE_OF_BIRTH] DATE
);



-- END


