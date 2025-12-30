CREATE PROCEDURE [CN_Synapse_project_PROC].[FMC_UPD_RUN_STATUS_BV_CN] (@success_flag VARCHAR(MAX))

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

BEGIN -- HIST_UPD

	UPDATE [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY]

	SET 
		 [success_flag] =  CONVERT(int, @success_flag)
		,[load_end_date] =  CURRENT_TIMESTAMP
	FROM [CN_Synapse_project_FMC].[LOAD_CYCLE_INFO] [LCI_SRC]
	JOIN [CN_Synapse_project_FMC].[FMC_LOADING_HISTORY] [HIST_UPD] ON 1 = 1 
	WHERE [HIST_UPD].[DV_LOAD_CYCLE_ID] =  [LCI_SRC].[DV_LOAD_CYCLE_ID]
	;
END;



END;

 
 
