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

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'CN_RDV') EXEC('CREATE SCHEMA [CN_RDV]')

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'CN_BDV') EXEC('CREATE SCHEMA [CN_BDV]')

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'CN_Synapse_project_PROC') EXEC('CREATE SCHEMA [CN_Synapse_project_PROC]')

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'CN_Synapse_project_FMC') EXEC('CREATE SCHEMA [CN_Synapse_project_FMC]')

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'CN_Synapse_project_PL_PROC') EXEC('CREATE SCHEMA [CN_Synapse_project_PL_PROC]')

