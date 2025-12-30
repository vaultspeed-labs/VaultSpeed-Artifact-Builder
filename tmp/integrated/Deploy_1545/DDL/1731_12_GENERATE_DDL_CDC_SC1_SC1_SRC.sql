/*
 __     __          _ _                           _      __  ___  __   __   
 \ \   / /_ _ _   _| | |_ ___ ____   ___  ___  __| |     \ \/ _ \/ /  /_/   
  \ \ / / _` | | | | | __/ __|  _ \ / _ \/ _ \/ _` |      \/ / \ \/ /\      
   \ V / (_| | |_| | | |_\__ \ |_) |  __/  __/ (_| |      / / \/\ \/ /      
    \_/ \__,_|\__,_|_|\__|___/ .__/ \___|\___|\__,_|     /_/ \/_/\__/       
                             |_|                                            

Vaultspeed version: 5.7.4.21, generation date: 2025/12/29 16:36:25
DV_NAME: CN - Release: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID(2) - Comment: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID - Release date: 2025/07/23 11:58:16, 
SRC_NAME: SC1 - Release: SC1(5) - Comment: Add reference table province - Release date: 2025/03/24 10:37:25
 */

/* DROP TABLES */

-- START

PRINT 'DROP TABLE [SC1_SRC].[ADDRESS_cdc]'
IF OBJECT_ID('[SC1_SRC].[ADDRESS_cdc]', 'U') IS NOT NULL
DROP TABLE [SC1_SRC].[ADDRESS_cdc];
PRINT 'DROP TABLE [SC1_SRC].[CUSTOMER_ADDRESS_cdc]'
IF OBJECT_ID('[SC1_SRC].[CUSTOMER_ADDRESS_cdc]', 'U') IS NOT NULL
DROP TABLE [SC1_SRC].[CUSTOMER_ADDRESS_cdc];
PRINT 'DROP TABLE [SC1_SRC].[CUSTOMER_cdc]'
IF OBJECT_ID('[SC1_SRC].[CUSTOMER_cdc]', 'U') IS NOT NULL
DROP TABLE [SC1_SRC].[CUSTOMER_cdc];
PRINT 'DROP TABLE [SC1_SRC].[CUSTOMER_DETAIL_cdc]'
IF OBJECT_ID('[SC1_SRC].[CUSTOMER_DETAIL_cdc]', 'U') IS NOT NULL
DROP TABLE [SC1_SRC].[CUSTOMER_DETAIL_cdc];
PRINT 'DROP TABLE [SC1_SRC].[PROVINCE_cdc]'
IF OBJECT_ID('[SC1_SRC].[PROVINCE_cdc]', 'U') IS NOT NULL
DROP TABLE [SC1_SRC].[PROVINCE_cdc];

-- END


/* CREATE TABLES */

-- START


PRINT 'CREATE TABLE [SC1_SRC].[ADDRESS_cdc]'
CREATE TABLE [SC1_SRC].[ADDRESS_cdc]
(
    [ADDRESS_ID] INT
   ,[CUSTOMER_ID] INT
   ,[STREET] VARCHAR(765)
   ,[CITY] VARCHAR(300)
   ,[STATE] VARCHAR(300)
   ,[COUNTRY] VARCHAR(300)
   ,[POSTAL_CODE] VARCHAR(60)
   ,[cdc_timestamp] DATETIME2(7)
   ,[JRN_FLAG] VARCHAR(8000)
);



PRINT 'CREATE TABLE [SC1_SRC].[CUSTOMER_ADDRESS_cdc]'
CREATE TABLE [SC1_SRC].[CUSTOMER_ADDRESS_cdc]
(
    [CUSTOMER_ID] INT
   ,[ADDRESS_ID] INT
   ,[TYPE] VARCHAR(150)
   ,[cdc_timestamp] DATETIME2(7)
   ,[JRN_FLAG] VARCHAR(8000)
);



PRINT 'CREATE TABLE [SC1_SRC].[CUSTOMER_cdc]'
CREATE TABLE [SC1_SRC].[CUSTOMER_cdc]
(
    [CUSTOMER_ID] INT
   ,[CUSTOMER_CODE] VARCHAR(30)
   ,[CUSTOMER_FIRST_NAME] VARCHAR(750)
   ,[CUSTOMER_LAST_NAME] VARCHAR(750)
   ,[cdc_timestamp] DATETIME2(7)
   ,[JRN_FLAG] VARCHAR(8000)
);



PRINT 'CREATE TABLE [SC1_SRC].[CUSTOMER_DETAIL_cdc]'
CREATE TABLE [SC1_SRC].[CUSTOMER_DETAIL_cdc]
(
    [CUSTOMER_ID] INT
   ,[CUSTOMER_CODE] VARCHAR(150)
   ,[CUSTOMER_NAME] VARCHAR(300)
   ,[EMAIL] VARCHAR(300)
   ,[PHONE_NUMBER] VARCHAR(60)
   ,[ADDRESS] VARCHAR(765)
   ,[CITY] VARCHAR(300)
   ,[COUNTRY] VARCHAR(300)
   ,[POSTAL_CODE] VARCHAR(60)
   ,[DATE_OF_BIRTH] DATE
   ,[cdc_timestamp] DATETIME2(7)
   ,[JRN_FLAG] VARCHAR(8000)
);



PRINT 'CREATE TABLE [SC1_SRC].[PROVINCE_cdc]'
CREATE TABLE [SC1_SRC].[PROVINCE_cdc]
(
    [POSTAL_CODE] VARCHAR(60)
   ,[CITY] VARCHAR(600)
   ,[PROVINCE] VARCHAR(600)
   ,[cdc_timestamp] DATETIME2(7)
   ,[JRN_FLAG] VARCHAR(8000)
);



-- END


