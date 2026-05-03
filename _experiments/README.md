# _experiments

Working folder for proposed sp_Blitz check additions and refactors.

Items here are **not** integrated into `sp_Blitz.sql` yet — they're
standalone candidates for review before being merged into the main
procs. Each file should follow the existing check pattern:

- `IF NOT EXISTS ... #SkipChecks` guard
- `@StringToExecute` dynamic SQL
- `@Debug RAISERROR` printing
- 7-field `INSERT INTO #BlitzResults`
- A unique CheckID past the highest currently in use

## Current candidates

| File | CheckID | What it does |
|------|---------|--------------|
| `check_277_proactive_backup_compression.sql` | 277 | Proactive companion to existing CheckID 116 — fires whenever server-level backup compression default is OFF, regardless of backup history. Skips Azure SQL DB. |
