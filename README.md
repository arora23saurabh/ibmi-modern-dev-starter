# IBM i Modern Development Starter Kit

**From Zero to Running RPG** | Era of i

**Clone. Connect. Build. Extend.**

A small, open-source, AI-ready project template for learning modern IBM i development. Deploy local IFS source from VS Code, build real RPG, SQLRPGLE and CL objects in your own IBM i development library, and extend the application without editing the build script. IBM Bob is optional.

> Development preview 0.1.1: shell orchestration is tested with a simulated IBM i command runner. Complete the real IBM i and IBM Bob checks in [Validation](docs/validation.md) before tagging a stable release or claiming platform compatibility.

## What you get

- One Code for IBM i workspace action to deploy and build the project.
- A simple POSIX shell build script; no TOBi, GNU Make, Node.js or additional build framework needed on the server.
- Automatic creation of a target library when authorized; reuse of an assigned private library on shared learning systems.
- Fully free-form RPG, SQLRPGLE, ILE CL and a small Db2 for i customer table.
- Automatic discovery of new standalone program source files.
- Repeatable builds without dropping the table or updating existing demo rows.
- IBM Bob workspace context, a project-specific development mode and hands-on AI exercises.

## 1. Prerequisites

- IBM i 7.5 or later with RPG/CL compilers and embedded SQL precompiler, PASE and SSH available. Compatible PTFs and authorities are required. For learning, [PUB400](https://pub400.com/) provides IBM i access and assigned private libraries.
- VS Code or IBM Bob IDE with [Code for IBM i](https://codefori.github.io/docs/). The IBM i Development Pack is recommended for language support.
- Git (to clone/extend the template). IBM Bob access is needed only for the AI exercises.
- Your own private IFS deployment folder and a dedicated, disposable development library. The build replaces same-named programs in this library. Never point it at production or a shared application library.

## 2. Clone and open

Use GitHub's **Use this template** option when enabled, or clone the repository from its GitHub page. Open the resulting repository root (the folder containing `build.sh`) in your IDE. Do not open its parent directory as the workspace.

In a local Windows PowerShell terminal, copy the configuration example:

```powershell
Copy-Item .env.example .env
```

On macOS/Linux:

```sh
cp .env.example .env
```

Open `.env` and replace the placeholder with your own authorized development library. Example only:

```dotenv
STARTLIB=DEMO123
```

On PUB400, use one of your assigned private libraries (with no conflicting objects); you may not be authorized to create a new library. `.env` is a local Code for IBM i Action variable file. The build script does not source it; Code for IBM i substitutes `&STARTLIB` when launching the action. Do not put passwords or connection details in it.

The root `iproj.json` exposes the configured object library to IBM i Project
Explorer using `&STARTLIB`. The project deliberately does not set a current
library or a separate Project Explorer build command: this permits the
PASE action to create a new target library when authorized and keeps the
Code for IBM i workspace action as the single deploy/build entry point.

## 3. Connect and configure deployment (once per workspace/system)

1. Connect to your IBM i through Code for IBM i.
2. Create a dedicated remote IFS directory in your home directory, for example `/home/MYUSER/ibmi-modern-dev-starter`. Use your actual home path and case. You can use the IFS Browser or an SSH terminal (`mkdir -p` on your own path).
3. Set that existing directory as the workspace deploy location. Code for IBM i prompts on initial connection; you can also change it from the IFS Browser's **Deploy Workspace to location** option. Confirm the effective deploy location is the project folder, not its parent or a doubly nested copy.
4. In connection settings under **Source Code**, choose **All** as the default deployment method for this small project. This includes files from a fresh clone and newly created source. Do not select a shared folder. Do not deploy private files or credentials.

If the actions are missing, verify `.vscode/actions.json` is present in the local workspace root (including the hidden `.vscode` folder), open a saved local source file, and reload the VS Code window. The actions are workspace actions, not remote-member actions. Do not replace them with a generated TOBi action.

The remote build action runs with its working directory set to the workspace deploy directory. After deployment, `build.sh`, `src/` and `sql/` should be directly under that directory. See [troubleshooting](docs/troubleshooting.md) if the actual upload adds an extra folder level.

## 4. One-click deploy and build

Open `build.sh` or any project source file, press **Ctrl+E** (Cmd+E on macOS), and choose **Era of i: Deploy & Build**. Save all files first. The action deploys the workspace and executes the build in IBM i PASE. On first setup there may be additional deployment prompts.

The script performs the following sequence:

1. Validate the explicit target library and all supported source names.
2. Check the target library and create it if absent and authorized.
3. Create the CUSTOMER table if missing; allow severity 20 during the bootstrap DDL (including SQL7905 for an unjournaled demo table), verify the table exists, then insert missing demo IDs only using ERRLVL(10).
4. Compile all `.rpgle`, `.sqlrpgle`, and `.clle` sources in order. RPG uses `TGTCCSID(*JOB)`; SQLRPGLE uses `RPGPPOPT(*LVL1)` and `COMPILEOPT('TGTCCSID(*JOB)')` for UTF-8 IFS source.
5. Stop immediately on a command failure; print success only after the full build completes.

Expected final message on a successful initial build:

```text
BUILD SUCCESS: 3 program(s) in DEMO123
```

The build never deletes a library or drops a table. It deliberately uses `REPLACE(*YES)` for programs; it is a **full, non-atomic development build**, not a deployment or rollback engine. A failed build can leave some objects successfully replaced. It does not automatically remove stale IFS files or objects.

## 5. Run and inspect

Use the **Era of i: Run Demo (already built)** action, or run these commands on a 5250 command line (substitute the actual library):

```cl
CALL PGM(DEMO123/HELLO)
CALL PGM(DEMO123/CUSTLIST)
CALL PGM(DEMO123/START) PARM('DEMO123')
DSPJOBLOG
```

`START` accepts a CHAR(10) library parameter and calls the two sample RPG programs in that library. The RPG examples send messages to the job log rather than the system operator message queue. The PASE run action requests a job log and retains spooled output; if the action output does not display RPG messages, inspect the generated job log/spool or use a 5250 session.

On a fresh database, expect the greeting and three synthetic customers, followed by `Customers found: 3`. To inspect the data, use ACS Run SQL Scripts or a connected Db2 for IBM i SQL editor:

```sql
SELECT * FROM DEMO123.CUSTOMER ORDER BY CUST_ID;
```

## 6. Extend the project

Create `src/rpgle/GREETING.rpgle`:

```rpgle
**free
ctl-opt dftactgrp(*no) actgrp(*new);

snd-msg 'A new program, built automatically!';
*inlr = *on;
return;
```

Save, select **Era of i: Deploy & Build** again, and verify that `GREETING` is included without changing the build script. Call `DEMO123/GREETING` and inspect the job log.

See [Adding programs](docs/adding-programs.md) for naming and SQL rules.

## 7. Extend with IBM Bob (optional)

Open the same workspace in IBM Bob IDE. The project includes `AGENTS.md`, workspace rules, `.bobignore`, and an **IBM i Starter Developer** custom mode that allows reading context and editing supported application source only. It does not grant terminal or MCP tools. Keep auto-approval off for edits and review generated source before manually building it.

In the mode picker, select **IBM i Starter Developer** and try:

> Read the existing code and database schema. Explain how the project deploys and builds, and why CUSTLIST can use an unqualified table name.

Then ask Bob to add a real feature: a customer search program. The full prompt, interface contract and test cases are in [IBM Bob exercises](docs/bob-exercises.md). Do not enter real customer data or credentials.

## Architecture

```mermaid
flowchart LR
    A[Local Git workspace] --> B[Code for IBM i action]
    E[IBM Bob optional] -. reviews and edits .-> A
    B -->|SSH deployment| C[Private IFS directory]
    C --> D[PASE build.sh]
    D --> F[Development library]
    F --> G[Db2 CUSTOMER table]
    F --> H[RPG / SQLRPGLE / CL programs]
```

| Path | Purpose |
| --- | --- |
| `iproj.json` | Project Explorer metadata; object library from `&STARTLIB` |
| `.vscode/` | Shared development actions and extension recommendations |
| `.bob/`, `AGENTS.md`, `.bobignore` | Optional AI project guidance and tool scope |
| `src/rpgle/` | Standalone RPG programs |
| `src/sqlrpgle/` | Standalone RPG programs with embedded SQL |
| `src/clle/` | Standalone ILE CL programs |
| `sql/` | Bootstrap table and sample data |
| `build.sh` | Full server-side build script |
| `docs/` | Extension, AI exercises, troubleshooting and validation |
| `tests/` | Local shell orchestration tests (simulated commands only) |

## Deliberate limitations

- Target IBM i 7.5+; actual IBM i execution and Bob mode loading must be verified before a stable release.
- Single library, one bootstrap table and standalone *PGM objects. SQL files are explicitly listed in `build.sh`; arbitrary new DDL is not auto-discovered. The existing CUSTOMER definition is preserved; use reviewed migrations to evolve it.
- Sample IDs 1-3 are reinserted if missing on a later build, but existing values are not updated. COMMIT(*NONE) is used for this teaching example, not as a recommendation for production applications.
- Program filenames must be unique, at most 10 characters, begin with a letter, and use letters/digits/underscores. Lowercase extensions are required. Only direct files in the three source folders are compiled.
- No service programs, modules, incremental dependency tracking, automatic object cleanup, transactional rollback or EVFEVENT Problems-view integration. Use printed compiler messages/listings to troubleshoot. For larger projects, consider IBM TOBi.
- The build is designed for a private SYSBAS development library. It has basic name guards but cannot determine whether a valid library name belongs to production. Verify the connection and library yourself before executing.
- Use independently owned code, synthetic data and authorized development systems only.

## Documentation and references

- [Adding programs](docs/adding-programs.md)
- [IBM Bob exercises](docs/bob-exercises.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Validation checklist](docs/validation.md)
- [Code for IBM i local Actions](https://codefori.github.io/docs/developing/local/actions/)
- [Code for IBM i local development and deployment](https://codefori.github.io/docs/developing/local/getting-started/)
- [IBM RPG compiler: compile from Unicode source](https://www.ibm.com/support/pages/compile-rpg-unicode-source-new-tgtccsid-parameter-71-72-73)
- [IBM PASE system utility](https://www.ibm.com/docs/en/i/7.4.0?topic=utilities-pase-i-system-utility)
- [IBM Db2 default collection](https://www.ibm.com/docs/en/i/7.5.0?topic=objects-default-collection-name)
- [IBM Bob custom modes](https://bob.ibm.com/docs/ide/configuration/custom-modes)
- [IBM Bob rules](https://bob.ibm.com/docs/ide/configuration/rules)
- [IBM Bob ignore rules](https://bob.ibm.com/docs/ide/configuration/bobignore)

## License

MIT. Independent community project by Era of i; not an official IBM or Code for IBM i product. IBM, IBM i, Db2 and IBM Bob are names of their respective owners.
