CREATE PROCEDURE [CN_Synapse_project_PROC].[SET_FMC_MTD_BV_INIT_CN] (@pipeline_name VARCHAR(MAX),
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

Vaultspeed version: 5.7.4.21, generation date: 2025/12/29 15:37:33
DV_NAME: CN - Release: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID(2) - Comment: CHANGE LOAD_CYCLE_ID TO DV_LOAD_CYCLE_ID - Release date: 2025/07/23 09:58:16, 
BV release: init(1) - Comment: initial release - Release date: 2025/07/23 11:58:43, 
SRC_NAME: SC1 - Release: SC1(5) - Comment: Add reference table province - Release date: 2025/03/24 09:37:25
 */


BEGIN 

BEGIN -- HIST_INS

	WITH [SRC_WINDOW] AS 
	( 
		SELECT 
			  MIN([FMCH_SRC].[FMC_END_LW_TIMESTAMP]) AS [FMC_BEGIN_LW_TIMESTAMP]
		FROM [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY] [FMCH_SRC]
		WHERE  [FMCH_SRC].[SRC_BK] IN('SC1', 'SC2') AND [FMCH_SRC].[success_flag] = 1
	)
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
		, 'CN' AS [SRC_BK]
		, CONVERT(DATETIME2, @LOAD_DATE, 121) AS [LOAD_DATE]
		, [SRC_WINDOW].[FMC_BEGIN_LW_TIMESTAMP] AS [FMC_BEGIN_LW_TIMESTAMP]
		, CONVERT(DATETIME2, @LOAD_DATE, 121) AS [FMC_END_LW_TIMESTAMP]
		, CURRENT_TIMESTAMP AS [load_start_date]
		, NULL AS [load_end_date]
		, NULL AS [success_flag]
		, @run_id AS [run_id]
	FROM [SRC_WINDOW] [SRC_WINDOW]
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

	TRUNCATE TABLE [CN_Synapse_project_FMC].[LOAD_CYCLE_INFO] ;

	INSERT INTO [CN_Synapse_project_FMC].[LOAD_CYCLE_INFO](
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


BEGIN -- LWT_INS

	TRUNCATE TABLE [CN_Synapse_project_FMC].[FMC_BV_LOADING_WINDOW_TABLE] ;

	WITH [SRC_WINDOW_LWT] AS 
	( 
		SELECT 
			  MIN([FMCH_SRC].[FMC_END_LW_TIMESTAMP]) AS [FMC_BEGIN_LW_TIMESTAMP]
		FROM [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY] [FMCH_SRC]
		WHERE  [FMCH_SRC].[SRC_BK] in('SC1', 'SC2') AND [FMCH_SRC].[success_flag] = 1
	)
	INSERT INTO [CN_Synapse_project_FMC].[FMC_BV_LOADING_WINDOW_TABLE](
		 [FMC_BEGIN_LW_TIMESTAMP]
		,[FMC_END_LW_TIMESTAMP]
	)
	SELECT 
		  [SRC_WINDOW_LWT].[FMC_BEGIN_LW_TIMESTAMP] AS [FMC_BEGIN_LW_TIMESTAMP]
		, CONVERT(DATETIME2, @LOAD_DATE, 121) AS [FMC_END_LW_TIMESTAMP]
	FROM [SRC_WINDOW_LWT] [SRC_WINDOW_LWT]
	;
END;


BEGIN -- DV_LCI_INS

	TRUNCATE TABLE [CN_Synapse_project_FMC].[DV_LOAD_CYCLE_INFO] ;

	INSERT INTO [CN_Synapse_project_FMC].[DV_LOAD_CYCLE_INFO](
		 [DV_DV_LOAD_CYCLE_ID]
	)
	SELECT 
		  [FMCH_LCI].[DV_LOAD_CYCLE_ID] AS [DV_DV_LOAD_CYCLE_ID]
	FROM [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY] [FMCH_LCI]
	WHERE  [FMCH_LCI].[SRC_BK] IN('SC1', 'SC2') AND [FMCH_LCI].[success_flag] = 1
	;
END;



END;

 
 
