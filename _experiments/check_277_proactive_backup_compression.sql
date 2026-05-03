/*
================================================================================
 CheckID 277 — Backup Compression Default Off (Proactive)
================================================================================
 Companion to existing CheckID 116, which only fires when uncompressed full
 backups have actually happened in the last 14 days. CheckID 116 is reactive
 and silent on:
   - Newly-built instances where no backups have yet run
   - Azure SQL Managed Instance estates where backups are managed by the
     platform but the server-level default still governs ad-hoc backups and
     backup-to-URL costs
   - DR / read-scale replicas that have never taken a manual backup
 This proactive check fires whenever the server-level default is OFF on any
 supported edition, regardless of backup history.

 Engine compatibility:
   - SQL Server 2008+ on-prem (Standard, Enterprise, Developer)
   - Azure SQL Managed Instance (EngineEdition 8) — server-level config exists
   - SKIPS Azure SQL Database (EngineEdition 5) — no instance-level config
================================================================================
*/

IF NOT EXISTS ( SELECT  1
                FROM    #SkipChecks
                WHERE   DatabaseName IS NULL AND CheckID = 277 )
    AND CONVERT(INT, SERVERPROPERTY('EngineEdition')) <> 5  /* Skip Azure SQL DB */
    AND EXISTS ( SELECT 1 FROM sys.configurations WHERE configuration_id = 1579 )
    BEGIN

        IF @Debug IN (1, 2) RAISERROR('Running CheckId [%d].', 0, 1, 277) WITH NOWAIT;

        SET @StringToExecute = 'INSERT INTO #BlitzResults
                ( CheckID,
                  Priority,
                  FindingsGroup,
                  Finding,
                  URL,
                  Details
                )
                SELECT  277 AS CheckID,
                        200 AS Priority,
                        ''Informational'' AS FindingsGroup,
                        ''Backup Compression Default Off (Proactive)'' AS Finding,
                        ''https://www.brentozar.com/go/backup'' AS URL,
                        (''Server-level backup compression default is OFF. Even if no uncompressed backups have run recently, any future ad-hoc or scheduled backup will be uncompressed by default. On Azure SQL Managed Instance and any environment using backup-to-URL, this directly increases storage and egress costs. Enable with: EXEC sp_configure ''''backup compression default'''', 1; RECONFIGURE;'') AS Details
                FROM sys.configurations
                WHERE configuration_id = 1579
                  AND CAST(value_in_use AS INT) = 0
                OPTION (RECOMPILE);';

        IF @Debug = 2 AND @StringToExecute IS NOT NULL PRINT @StringToExecute;
        IF @Debug = 2 AND @StringToExecute IS NULL PRINT '@StringToExecute has gone NULL, for some reason.';

        EXECUTE(@StringToExecute);
    END;
