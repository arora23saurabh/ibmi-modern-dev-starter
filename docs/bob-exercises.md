# IBM Bob: guided development playground

The exercises are optional and work with the existing starter kit. The project
is designed to be used in IBM Bob IDE with Code for IBM i installed. A paid or
trial Bob entitlement may be required; this template does not include access.

## Setup

Open the repository root in Bob, review `AGENTS.md`, `.bob/rules/01-project.md`,
`.bob/custom_modes.yaml` and `.bobignore`. Select **IBM i Starter Developer**.
If it does not appear, open Bob Settings > Modes > Edit Project Modes and check
the YAML, then reload the workspace. This mode restricts edits to supported
program source and does not grant execute or MCP tools. Keep edit approval on.
`.bobignore` is a file-access control, not a complete security sandbox. Use
only synthetic data and never include credentials or proprietary source.

## Exercise 1: Understand the repository (read only)

```text
Explain the project architecture, source discovery and build order. Read
AGENTS.md, build.sh, the existing program sources and SQL files. Explain
why the SQLRPGLE program can reference CUSTOMER without a library name.
Identify limitations. Do not edit files or deploy anything.
```

## Exercise 2: Add a customer search program (flagship demo)

```text
Implement one new fully free-form SQLRPGLE program named CUSTSRCH in
src/sqlrpgle/CUSTSRCH.sqlrpgle. Read AGENTS.md, the existing SQLRPGLE
program and the CUSTOMER schema first.

Interface: the program accepts one input parameter, CHAR(10), containing
a customer ID as text. Do not modify the input parameter. Validate that
it contains 1-9 decimal digits after trimming spaces, with a value > 0.
For invalid input, send a clear informational joblog message and return.
Use a separate INT(10) host variable for the converted ID. Use static
embedded SQL to retrieve CUST_NAME, CITY and STATUS from CUSTOMER.
Do not hardcode a library or override the build's DFTRDBCOL.
Handle SQLCODE 100 as not found, distinguish unexpected SQL failures
and send an escape message for those failures. On success, send the ID,
name, city and status to the joblog. Do not use DSPLY to QSYSOPR.

Create only the new source file. Do not change existing programs, SQL,
configuration or build.sh. Explain your implementation, assumptions and
expected results for existing, missing and invalid customer IDs. Do not
run commands, deploy, or claim compilation/testing was completed.
```

Review the diff before accepting it. In particular, check the CHAR(10)
parameter, numeric validation and conversion, SQL host variables, SQLCODE
checks, and source format. Then save all files and **manually** run the same
Deploy & Build action. It should discover the fourth program automatically.

With the initial sample data, manually test on your IBM i command line:

```cl
CALL PGM(DEMO123/CUSTSRCH) PARM('1')
CALL PGM(DEMO123/CUSTSRCH) PARM('999')
CALL PGM(DEMO123/CUSTSRCH) PARM('ABC')
CALL PGM(DEMO123/CUSTSRCH) PARM('0')
DSPJOBLOG
```

Expected: ID 1 returns Northwind Demo; 999 reports not found; ABC and 0
report invalid input. Use your actual library. A CL command-line character
literal is padded to at least 32 bytes, so a CHAR(10) read is valid for these
calls; other callers must supply a compatible parameter.

The initial template does not include CUSTSRCH; generating and testing it
is the learning exercise. Do not mistake predicted outcomes for test evidence.

## Exercise 3: Review and troubleshoot

```text
Review CUSTSRCH against CUSTOMER and AGENTS.md. Check parameter type,
range, validation, SQLCODE handling and schema resolution. Explain any
compiler error messages I paste in. Suggest the smallest correction.
Do not edit or execute anything until I explicitly approve the edit.
```

## Other exercises

- Ask for a read-only status count program grouped by active/inactive.
- Ask Bob to explain the SQL cursor and how to handle an empty table.
- Ask for boundary test cases and review the proposed code for performance.

Use human review, real compilation, test execution and Git diffs as evidence.
Bob may generate plausible but incorrect IBM i code. Do not pass unreviewed
AI output directly to deployment. Use a separate branch for experiments.
