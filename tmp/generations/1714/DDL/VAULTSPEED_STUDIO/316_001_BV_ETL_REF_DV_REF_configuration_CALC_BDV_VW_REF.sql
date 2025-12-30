/*
 __     __          _ _                           _      __  ___  __   __   
 \ \   / /_ _ _   _| | |_ ___ ____   ___  ___  __| |     \ \/ _ \/ /  /_/   
  \ \ / / _` | | | | | __/ __|  _ \ / _ \/ _ \/ _` |      \/ / \ \/ /\      
   \ V / (_| | |_| | | |_\__ \ |_) |  __/  __/ (_| |      / / \/\ \/ /      
    \_/ \__,_|\__,_|_|\__|___/ .__/ \___|\___|\__,_|     /_/ \/_/\__/       
                             |_|                                            

Vaultspeed version: 5.7.4.14, generation date: 2025/10/07 12:09:53
DV_NAME: DATAVAULT_REF - Release: Change loading type(3) - Comment: Change loading type - Release date: 2025/10/07 09:07:33, 
BV release: Create_Reference_template(2) - Comment:  - Release date: 2025/10/07 12:37:28, 
SRC_NAME: DATAVAULT_REF - Release: DATAVAULT_REF(3) - Comment:  - Release date: 2025/10/07 09:05:29
 */


CREATE VIEW [DATAVAULT_REF_BV].[REF_DV_REF_configuration_CALC]  AS 
	SELECT 
		  [REF_SRC].[key_1] AS [key_1]
		, [REF_SRC].[key_2] AS [key_2]
		, [REF_SRC].[key_3] AS [key_3]
		, [REF_SRC].[start_date] AS [start_date]
		, [REF_SRC].[LOAD_DATE] AS [LOAD_DATE]
		, [REF_SRC].[LOAD_CYCLE_ID] AS [LOAD_CYCLE_ID]
		, [REF_SRC].[code] AS [code]
		, [REF_SRC].[value] AS [value]
		, [REF_SRC].[code_ORG] AS [code_ORG]
		, [REF_SRC].[value_ORG] AS [value_ORG]
		, COALESCE(LEAD([REF_SRC].[start_date],1)OVER(PARTITION BY [REF_SRC].[key_1] ,  [REF_SRC].[key_2] ,  [REF_SRC].[key_3] ,
			[REF_SRC].[start_date] ORDER BY [REF_SRC].[start_date]), CONVERT(DATETIME2, '31/12/2999 23:59:59' , 103)) AS [LOAD_END_DTTM]
	FROM [DATAVAULT_REF_BV].[REF_DV_REF_configuration] [REF_SRC]
	;

 
 
