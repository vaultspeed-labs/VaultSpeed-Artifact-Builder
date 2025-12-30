/*
 __     __          _ _                           _      __  ___  __   __   
 \ \   / /_ _ _   _| | |_ ___ ____   ___  ___  __| |     \ \/ _ \/ /  /_/   
  \ \ / / _` | | | | | __/ __|  _ \ / _ \/ _ \/ _` |      \/ / \ \/ /\      
   \ V / (_| | |_| | | |_\__ \ |_) |  __/  __/ (_| |      / / \/\ \/ /      
    \_/ \__,_|\__,_|_|\__|___/ .__/ \___|\___|\__,_|     /_/ \/_/\__/       
                             |_|                                            

Vaultspeed version: 5.7.4.21, generation date: 2025/12/29 16:36:25
DV_NAME: CN - Release: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID(2) - Comment: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID - Release date: 2025/07/23 11:58:16, 
BV release: init(1) - Comment: initial release - Release date: 2025/07/23 11:58:43
 */

/* DROP TABLES */

-- START
PRINT 'DROP TABLE [CN_Synapse_project_FMC].[FMC_BV_LOADING_WINDOW_TABLE]'
IF OBJECT_ID('[CN_Synapse_project_FMC].[FMC_BV_LOADING_WINDOW_TABLE]', 'U') IS NOT NULL
DROP TABLE [CN_Synapse_project_FMC].[FMC_BV_LOADING_WINDOW_TABLE];
PRINT 'DROP TABLE [CN_Synapse_project_FMC].[LOAD_CYCLE_INFO]'
IF OBJECT_ID('[CN_Synapse_project_FMC].[LOAD_CYCLE_INFO]', 'U') IS NOT NULL
DROP TABLE [CN_Synapse_project_FMC].[LOAD_CYCLE_INFO];
PRINT 'DROP TABLE [CN_Synapse_project_FMC].[DV_LOAD_CYCLE_INFO]'
IF OBJECT_ID('[CN_Synapse_project_FMC].[DV_LOAD_CYCLE_INFO]', 'U') IS NOT NULL
DROP TABLE [CN_Synapse_project_FMC].[DV_LOAD_CYCLE_INFO];

-- END


/* CREATE TABLES */

-- START

PRINT 'CREATE TABLE [CN_Synapse_project_FMC].[FMC_BV_LOADING_WINDOW_TABLE]'
CREATE TABLE [CN_Synapse_project_FMC].[FMC_BV_LOADING_WINDOW_TABLE]
(
	[FMC_BEGIN_LW_TIMESTAMP] DATETIME2(7),
	[FMC_END_LW_TIMESTAMP] DATETIME2(7)
);



PRINT 'CREATE TABLE [CN_Synapse_project_FMC].[LOAD_CYCLE_INFO]'
CREATE TABLE [CN_Synapse_project_FMC].[LOAD_CYCLE_INFO]
(
	[DV_LOAD_CYCLE_ID] INT,
	[LOAD_DATE] DATETIME2(7)
);



PRINT 'CREATE TABLE [CN_Synapse_project_FMC].[DV_LOAD_CYCLE_INFO]'
CREATE TABLE [CN_Synapse_project_FMC].[DV_LOAD_CYCLE_INFO]
(
	[DV_DV_LOAD_CYCLE_ID] INT
);



-- END


