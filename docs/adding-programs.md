# Adding and modifying programs

Save all changes before running the workspace Deploy & Build action.

| Source path | Build command | Object |
| --- | --- | --- |
| `src/rpgle/NAME.rpgle` | CRTBNDRPG | *PGM |
| `src/sqlrpgle/NAME.sqlrpgle` | CRTSQLRPGI | *PGM |
| `src/clle/NAME.clle` | CRTBNDCL | *PGM |

Use 1-10 character filenames (letters, digits, underscore, beginning with a letter), with the lowercase extension shown. The object name is normalized to uppercase. Do not reuse the same name across source types. Nested directories and uppercase extensions are not scanned.

The build discovers these files automatically. It compiles RPG, SQLRPGLE, then CL. Use standalone programs; the script is not a dependency manager. For a new program, do not edit the build script.

## Static SQL

The sample table is `CUSTOMER`. SQL naming and the configured library are supplied by `CRTSQLRPGI OPTION(*SQL) DFTRDBCOL(<STARTLIB>)`. Avoid hardcoding an environment-specific schema or overriding these compile options in embedded SQL. Use SQLCOD immediately after each executable SQL operation. Keep SQLRPGLE lines no longer than 100 characters.

`schema.sql` is a bootstrap, not a migration. Changes to that file will not alter a table that already exists. Add and apply reviewed migrations explicitly in your private development library. The script intentionally does not execute arbitrary SQL files.

## Delete and rename

The default All deployment method does not synchronize deleted files. Renamed or deleted source can remain in the remote IFS and the compiled object remains in the library. Inspect and remove stale source/objects manually only if they belong to your project. If you choose Code for IBM i's Compare deployment method, use a dedicated directory; it can delete remote files absent locally.

## First extension

Create a new program, run the build, then use `CALL PGM(YOURLIB/NEWPGM)` and `DSPJOBLOG`. Check that the target is correct and inspect the program object. Commit reviewed and tested source to Git; never commit `.env`.
