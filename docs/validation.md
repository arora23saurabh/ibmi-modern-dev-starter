# Release validation

Use this checklist before tagging v1.0. Record the IBM i release, PTF/compiler
levels if known, Code for IBM i version, Bob version (if used), and test date.
Never publish a pass without running the corresponding check.

| Check | Expected result | Status in this preview |
| --- | --- | --- |
| Shell syntax and simulated commands | Valid syntax; correct order, Unicode compiler flags, schema postcondition and stop-on-error | Tested locally |
| Fresh workspace deploy | One remote project folder; build.sh at root | First preview reached compilation on PUB400; retest updated preview |
| Missing target library (if authorized) | Library created; three programs compiled | Pending on IBM i |
| Existing private library | Reused; no CRTLIB attempt | First preview reused assigned library on PUB400; retest |
| First build and call | CUSTOMER plus HELLO, CUSTLIST, START; 3 demo rows | Pending on IBM i |
| Repeated build | No drop/replace table; no duplicate seed rows | Pending on IBM i |
| Existing row change | Change a demo name; rebuild leaves it unchanged | Pending on IBM i |
| Add standalone program | New object compiled without script edits | Pending on IBM i |
| Invalid source | Build stops, reports failing command, no success banner | Pending on IBM i |
| Recovery | Correct the error and rebuild successfully | Pending on IBM i |
| Bob workspace and custom mode | Context loaded; correct source-only edit scope | Pending in Bob IDE |
| Bob CUSTSRCH exercise | Review diff; compile; valid, missing, invalid IDs | Pending on IBM i/Bob |
| Standard VS Code without Bob | Build and run unaffected by AI configuration | Pending on IBM i |

If library creation is prohibited on the test environment, record that check
as not tested, and use the assigned private library for the other tests. Do
not claim universal out-of-the-box support.

## Local simulated tests

In a local Unix shell (Linux, macOS, or Git Bash/WSL), run:

```sh
sh -n build.sh
sh tests/test-build.sh
```

The tests substitute a fake `system` command through PATH. They check the
shell orchestration only, not IBM i command behavior, compiler syntax, SQL
execution, Code for IBM i integration or Bob mode loading.

## Demo recording outline

1. Show the public repository and explain the small project structure.
2. Clone/open a fresh workspace; connect and configure the private library
   and deployment folder without revealing credentials.
3. Run Deploy & Build and inspect the real objects and SQL sample rows.
4. Run the sample; show the actual joblog.
5. Modify HELLO, then add GREETING; show automatic source discovery.
6. Open Bob, select the custom mode, and explain the project context.
7. Give Bob the CUSTSRCH exercise, inspect the diff, manually build, and run
   the four test cases. Explain any corrections you needed to make.
8. Commit verified source, point viewers to the template and docs, and invite
   feedback.

Capture the actual outputs, environment versions, repository release URL,
recording and community feedback as evidence of the finished work.
