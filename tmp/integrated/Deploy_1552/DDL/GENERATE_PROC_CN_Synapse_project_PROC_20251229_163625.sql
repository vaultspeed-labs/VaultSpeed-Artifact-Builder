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


IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[CN_Synapse_project_PROC].[TRIM]') AND type IN ('FN'))
			BEGIN
			DROP FUNCTION [CN_Synapse_project_PROC].TRIM;
			END
			GO
CREATE FUNCTION [CN_Synapse_project_PROC].TRIM(
			@string VARCHAR)
	    RETURNS VARCHAR
			AS
			BEGIN
		    RETURN (LTRIM(RTRIM(@string)));
	    END;
			GO

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[CN_Synapse_project_PROC].date_trunc') AND type IN ('FN'))
			BEGIN
			DROP FUNCTION [CN_Synapse_project_PROC].date_trunc;
			END
			GO
CREATE FUNCTION [CN_Synapse_project_PROC].date_trunc(
			@timestamp DATETIME2,
			@level nvarchar(100))
	    RETURNS DATETIME2
			AS
			BEGIN
			RETURN
		CASE
		WHEN @level = 'year' THEN
			CONVERT(DATETIME, CONVERT(VARCHAR(4), @timestamp, 120) + '-01-01')
		WHEN @level = 'month' THEN
			CONVERT(DATETIME, CONVERT(VARCHAR(7), @timestamp, 120) + '-01')
		WHEN @level = 'week' THEN
			CONVERT(DATETIME, CONVERT(VARCHAR(10), @timestamp, 120)) - DATEPART(dw,@timestamp) + 1
		WHEN @level = 'day' THEN
			CONVERT(DATETIME, CONVERT(VARCHAR(10), @timestamp, 120))
		WHEN @level = 'hour' THEN
			CONVERT(DATETIME, CONVERT(VARCHAR(13), @timestamp, 120) + ':00:00')
		WHEN @level = 'minute' THEN
			CONVERT(DATETIME, CONVERT(VARCHAR(16), @timestamp, 120) + ':00')
		ELSE
			@timestamp
		END
	    END;
		

