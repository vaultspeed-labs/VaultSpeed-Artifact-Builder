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

PRINT 'DROP TABLE [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY]'
IF OBJECT_ID('[CN_Synapse_project_FMC].[FMC_LOADING_HISTORY]', 'U') IS NOT NULL
DROP TABLE [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY];

PRINT 'CREATE TABLE [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY]'
CREATE TABLE [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY]
(
	[pipeline_name] VARCHAR(8000),
	[SRC_BK] VARCHAR(200),
	[DV_LOAD_CYCLE_ID] BIGINT IDENTITY(1,1) NOT NULL,
	[LOAD_DATE] DATETIME2(7),
	[FMC_BEGIN_LW_TIMESTAMP] DATETIME2(7),
	[FMC_END_LW_TIMESTAMP] DATETIME2(7),
	[load_start_date] DATETIMEOFFSET(7),
	[load_end_date] DATETIMEOFFSET(7),
	[success_flag] INT,
	[run_id] uniqueidentifier
);


