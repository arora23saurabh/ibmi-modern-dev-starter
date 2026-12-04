# Troubleshooting

## Build script not found after deployment

The action runs relative to Code for IBM i's effective deployment directory.
If the directory shown in the action output is `/home/MYUSER/builds` but
`build.sh` is in `/home/MYUSER/builds/ibmi-modern-dev-starter`, the deploy
location is one level too high. If the actual upload has a duplicate
`ibmi-modern-dev-starter/ibmi-modern-dev-starter` folder, it is one level too
low or the workspace was opened from the wrong parent.

Open the actual local project root, pre-create a private remote project
folder, set it as the deploy directory, and verify the actual uploaded files
in the IFS Browser. The deploy location must contain `build.sh` directly.
Check in PASE:

```sh
pwd
ls -la
```

Do not automatically search and run a different copy of the build script.
Correct the deployment configuration rather than embedding a username/path
in a shared action. If using Code for IBM i's context menu to set deployment,
verify its resulting location because it can depend on the selected folder.

## Missing workspace actions or project metadata

Open the local folder containing `build.sh`, `iproj.json`, and
`.vscode/actions.json`. Verify hidden files and directories were extracted.
Reload the VS Code window if needed; open a saved local project file and
press Ctrl+E (Cmd+E on macOS). The action is defined in the workspace, not
in the global action list. IBM i Project Explorer reads `iproj.json` and
resolves its object library from `STARTLIB` in `.env`. Use the included
Code for IBM i action to deploy and build; TOBi is not required.

## Missing or invalid STARTLIB

Copy `.env.example` to `.env`, replace the placeholder with your authorized
private development library, then retry. The build deliberately rejects
common reserved/production-like names (including Q*, PROD*, PRD*), but name
checks cannot guarantee a safe environment. Confirm the active connection
and library independently. The variable is substituted by Code for IBM i;
`build.sh` does not read `.env` itself.

## Library creation or access denied

PUB400 provides assigned private libraries. Choose an assigned library that
is safe to use for these sample objects. On your own system, request authority
to create a private test library or ask the administrator to create it.
Do not request broader authorities just to bypass a build failure.

## Compiler failure

Read the command printed immediately before `ERROR` in the action output and
the compiler listing/messages. `system` prints CL errors; the build stops on
nonzero status. If output is insufficient, inspect the job log or rerun the
specific compiler command with appropriate job logging in a private session.
The starter does not convert EVFEVENT to VS Code Problems entries.

### RNS9339 / unable to open an RPG IFS source

If the source exists and PASE can read it, check its CCSID and permissions.
A UTF-8 (1208) source requires an explicit EBCDIC target CCSID for the RPG
compiler. The script uses `TGTCCSID(*JOB)` on CRTBNDRPG and
`RPGPPOPT(*LVL1) COMPILEOPT('TGTCCSID(*JOB)')` on CRTSQLRPGI.
Do not retag or convert files blindly; if the problem persists, inspect the
actual stream file attributes and detailed compiler job log.

```sh
pwd
ls -l src/rpgle/HELLO.rpgle
head -n 5 src/rpgle/HELLO.rpgle
```

See [IBM's Unicode RPG compiler guidance](https://www.ibm.com/support/pages/compile-rpg-unicode-source-new-tgtccsid-parameter-71-72-73).

### SQL7905 / table created but not journaled

This can occur on a private development library without a default journal.
The demo uses COMMIT(*NONE). The schema bootstrap permits severity 20 and
checks that CUSTOMER exists. Sample-data SQL retains ERRLVL(10). This is
not a general recommendation to ignore SQL errors or journaling in real
applications.

An SQL precompile error about CUSTOMER usually indicates missing DDL,
insufficient authority or an unexpected existing table. Confirm the actual
schema and `DFTRDBCOL` in the logged command. Do not drop a table to fix this
without first verifying that it belongs to the demo and contains no data you
need. Use a different private library if necessary.

For a SQLRPGLE source line longer than 100 characters, shorten it; the
stream-file SQL precompiler ignores text after that column on the documented
IBM i 7.5 command.

## No program messages visible in the Action output

The samples use SND-MSG, which writes to the job log. The Run Demo action
uses the PASE system utility with `-K -k` to request a job log and retain
spooled output. Inspect the relevant job log/spool or call the program in a
5250 session and run `DSPJOBLOG`. Do not interpret absent console messages as
proof that the program failed or passed.

## New file was not compiled

Confirm the local file is saved, directly in a supported source folder, has
the correct lowercase extension, and has been uploaded. Use All deployment
for this small project. Check the program count and the compiler commands.
Remote source removed locally may remain after All deployment; see
[Adding programs](adding-programs.md).

## Running directly from IBM i PASE

If the editor action needs diagnosis, change to the actual remote project
folder and run (replace the example library with your own):

```sh
/QOpenSys/usr/bin/sh ./build.sh DEMO123
/QOpenSys/usr/bin/sh ./build.sh DEMO123 run
```

This bypasses the editor, not the compilation process. Do not run the build
script from a local Windows/Linux shell against a real IBM i connection.
