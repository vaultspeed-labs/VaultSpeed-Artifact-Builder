CREATE PROCEDURE [CN_Synapse_project_PROC].[SET_FMC_MTD_FL_INIT_SC1] (@pipeline_name VARCHAR(MAX),
@run_id VARCHAR(MAX),
@LOAD_DATE VARCHAR(MAX))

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

BEGIN -- HIST_INS

	INSERT INTO [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY](
		 [pipeline_name]
		,[SRC_BK]
		,[LOAD_DATE]
		,[FMC_BEGIN_LW_TIMESTAMP]
		,[FMC_END_LW_TIMESTAMP]
		,[load_start_date]
		,[load_end_date]
		,[success_flag]
		,[run_id]
	)
	SELECT 
		  @pipeline_name AS [pipeline_name]
		, 'SC1' AS [SRC_BK]
		, CONVERT(DATETIME2, @LOAD_DATE, 121) AS [LOAD_DATE]
		, NULL AS [FMC_BEGIN_LW_TIMESTAMP]
		, CONVERT(DATETIME2, @LOAD_DATE, 121) AS [FMC_END_LW_TIMESTAMP]
		, CURRENT_TIMESTAMP AS [load_start_date]
		, NULL AS [load_end_date]
		, NULL AS [success_flag]
		, @run_id AS [run_id]
	WHERE  NOT EXISTS
	(
		SELECT 
			  1 AS [DUMMY]
		FROM [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY] [FMCH_SRC]
		WHERE  [FMCH_SRC].[run_id] = @run_id
	)
	;
END;


BEGIN -- LCI_INS

	TRUNCATE TABLE [SC1_MTD].[LOAD_CYCLE_INFO] ;

	INSERT INTO [SC1_MTD].[LOAD_CYCLE_INFO](
		 [DV_LOAD_CYCLE_ID]
		,[LOAD_DATE]
	)
	SELECT 
		  [FMCH_LCI_SRC].[DV_LOAD_CYCLE_ID] AS [DV_LOAD_CYCLE_ID]
		, CONVERT(DATETIME2, @LOAD_DATE, 121) AS [LOAD_DATE]
	FROM [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY] [FMCH_LCI_SRC]
	WHERE  [FMCH_LCI_SRC].[run_id] = @run_id
	;
END;



END;

 
 
