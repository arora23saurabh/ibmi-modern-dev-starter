# Era of i - IBM i Modern Development Starter Kit

## Purpose

Help developers clone, connect, deploy and extend a working IBM i example with
Code for IBM i. IBM Bob is optional; the project builds without AI or TOBi.
Use synthetic data only and work in a private development library.

## Project map

- `src/rpgle/`: standalone fully free-form RPG programs.
- `src/sqlrpgle/`: standalone fully free-form RPG with static embedded SQL.
- `src/clle/`: standalone ILE CL programs.
- `sql/schema.sql`: initial CUSTOMER table definition, created only if absent.
- `sql/sample-data.sql`: inserts missing synthetic IDs on each build.
- `build.sh`: discovers the three source types and performs a full build on IBM i PASE.
- `iproj.json`: IBM i Project Explorer metadata, object library from `STARTLIB`.
- `.vscode/actions.json`: deploy/build and run actions; `STARTLIB` comes from local `.env`.
- `docs/bob-exercises.md`: guided AI-assisted development exercises.

## Development conventions

- Use IBM i 7.5+ fully free-form RPG (`**free`); keep SQLRPGLE lines within 100 columns.
- Source filenames use a valid, unique system object name (1-10 letters/digits/underscores, starts with a letter), plus a lowercase extension. Use uppercase object names by convention.
- Static SQL uses unqualified table names; compilation supplies the development library through DFTRDBCOL. Do not override it in source or rely on the current user profile.
- CUSTOMER columns: CUST_ID INTEGER, CUST_NAME VARCHAR(24), CITY VARCHAR(20), STATUS CHAR(1) ('A' or 'I'); all NOT NULL.
- Check SQLCOD after each executable SQL statement; distinguish SQLCODE 100 where expected from errors. Prefer SND-MSG to the joblog; use *ESCAPE for unexpected failures.
- New standalone programs in the supported directories require no build script edits. Do not add modules, service programs, binding directories or dependency management to v1 unless explicitly requested.
- Preserve existing table rows. DDL migrations are manual in v1; never use DROP or CREATE OR REPLACE to apply changes automatically.
- Keep changes small; explain the change, expected output and test commands. Do not claim successful IBM i compilation or execution without evidence.

## Source code standards

These standards apply to new or modified application source in `src/` and new
or modified SQL scripts in `sql/`. They take precedence over formatting in
older sample programs. Do not reformat unrelated files just to match this guide.

### Mandatory source header

Every new application program must begin with this header, in the exact field
order shown below. For RPGLE and SQLRPGLE, `**free` must remain the first line
in column 1; place the header immediately after it and before `ctl-opt`.

```rpgle
**free
// ========================================================================
// Program     : <system program name>
// Description : <one-line business purpose>
// Project     : Era of i - IBM i Modern Development Starter Kit
// Parameters  : <input/output parameters and types, or None>
// ========================================================================
```

- Replace every placeholder with accurate information from the implementation.
- Keep the labels, capitalization, field order, and separator lines consistent.
- For CLLE, use the same header fields inside a `/* ... */` block before `PGM`.
- For SQL scripts, use `--` comments and replace `Program` with `Script`; use
  the script filename and `Parameters : None` where appropriate.
- When modifying an existing file, preserve accurate authorship and change
  history. Never invent author names, dates, or previous changes.

### Indentation and formatting

- Indent each nested block by exactly three spaces. Use spaces, never tabs,
  for indentation; do not use two- or four-space indentation.
- Keep RPG top-level declarations and statements at column 1. Indent the body
  of IF, ELSEIF, ELSE, SELECT, WHEN, OTHER, DOW, DOU, FOR, and MONITOR/ON-ERROR
  blocks by three spaces per nesting level. Align closing statements with
  their corresponding opening block. Indent procedure and subroutine bodies
  by three spaces relative to their opening statements.
- In CLLE, keep PGM and ENDPGM at column 1; indent the program body three
  spaces and nested blocks by another three spaces per level.
- Indent continued expressions and embedded SQL clause lines by three spaces
  relative to the statement they continue. Preserve required syntax and never
  change whitespace inside string literals solely to meet formatting rules.
- Use lowercase RPG keywords and BIFs, camelCase RPG variables, and uppercase
  SQL keywords and unquoted database identifiers. Keep SQL host variables in
  their declared case.
- Keep SQLRPGLE lines within 100 columns. Avoid trailing whitespace and leave
  a newline at the end of each source file.

Example RPG block (three spaces per nesting level):

```rpgle
if SQLCOD = 0;
   if custStatus = 'A';
      snd-msg 'Customer is active.';
   endif;
elseif SQLCOD = 100;
   snd-msg 'Customer not found.';
else;
   snd-msg *escape ('SQL failed: ' + %char(SQLCOD));
endif;
```

### Pre-delivery review

Before presenting a new or modified source file, review the actual file for
header compliance, indentation, source format, naming, SQL error handling,
and the build/deployment rules above. Correct any violations within the
requested edit scope. Summarize the review and flag anything not verified.
Do not claim compilation or runtime success without human-provided evidence.

## Safety and developer control

- Never access production or employer/client systems or data. Never request or store credentials.
- Do not read `.env` or other private configuration files; use `.env.example` for context.
- Do not deploy, execute CL commands, change system authorities, or run SQL on IBM i on the developer's behalf. The developer reviews and deploys manually.
- Do not change build configuration, data definitions, or other existing files for a simple new program unless explicitly requested.
- Do not use destructive operations or overwrite unrelated data.
