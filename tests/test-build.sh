#!/bin/sh
# Era of i | Local orchestration tests only. Never contact an IBM i.
set -eu
repo=$(CDPATH= cd "$(dirname "$0")/.." && pwd -P)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work/bin" "$work/project"
cp -R "$repo/build.sh" "$repo/sql" "$repo/src" "$work/project/"
export MOCK_LOG="$work/commands.log" MOCK_STATE="$work/state"
mkdir -p "$MOCK_STATE"
cat > "$work/bin/system" <<'MOCK'
#!/bin/sh
set -eu
# The run action uses -K -k to request and retain joblog output.
while [ "$#" -gt 0 ]; do
    case "$1" in -K|-k) shift ;; *) break ;; esac
done
cmd=$1
printf '%s\n' "$cmd" >> "$MOCK_LOG"
case "$cmd" in
    'QSYS/CHKOBJ OBJ(QSYS/DEMO123) OBJTYPE(*LIB)')
        if [ "${MOCK_DENIED:-0}" = 1 ]; then
            echo 'CPF9802: Not authorized.' >&2; exit 255
        fi
        [ -f "$MOCK_STATE/library" ] && exit 0
        echo 'CPF9801: Library object not found.' >&2; exit 255 ;;
    'QSYS/CHKOBJ OBJ(DEMO123/CUSTOMER) OBJTYPE(*FILE)')
        [ -f "$MOCK_STATE/table" ] && exit 0
        echo 'CPF9801: File not found.' >&2; exit 255 ;;
    QSYS/CRTLIB*) touch "$MOCK_STATE/library" ;;
    QSYS/RUNSQLSTM*schema.sql*)
        [ "${MOCK_NO_TABLE:-0}" = 1 ] || touch "$MOCK_STATE/table" ;;
    QSYS/RUNSQLSTM*sample-data.sql*) : ;;
    QSYS/CRTBNDRPG*|QSYS/CRTSQLRPGI*|QSYS/CRTBNDCL*)
        case "$cmd" in *"${MOCK_FAIL:-NO_SUCH_PROGRAM}"*)
            echo 'Simulated compile failure.' >&2; exit 255 ;;
        esac ;;
    QSYS/CALL*) : ;;
    *) echo "Unexpected mock command: $cmd" >&2; exit 99 ;;
esac
MOCK
chmod +x "$work/bin/system"
PATH="$work/bin:$PATH"; export PATH
build() { sh "$work/project/build.sh" "$@"; }
expect() { grep -F "$1" "$2" >/dev/null; }
reject() { if grep -F "$1" "$2" >/dev/null; then echo "Unexpected: $1" >&2; exit 1; fi; }
reset_log() { : > "$MOCK_LOG"; }

reset_log
build demo123 > "$work/out" 2>&1
expect 'BUILD SUCCESS: 3 program(s) in DEMO123' "$work/out"
expect 'QSYS/CRTLIB LIB(DEMO123)' "$MOCK_LOG"
expect "schema.sql') COMMIT(*NONE) NAMING(*SQL) DFTRDBCOL(DEMO123) ERRLVL(20)" "$MOCK_LOG"
expect "sample-data.sql') COMMIT(*NONE) NAMING(*SQL) DFTRDBCOL(DEMO123) ERRLVL(10)" "$MOCK_LOG"
expect 'QSYS/CRTBNDRPG PGM(DEMO123/HELLO)' "$MOCK_LOG"
expect 'QSYS/CRTSQLRPGI OBJ(DEMO123/CUSTLIST)' "$MOCK_LOG"
expect "HELLO.rpgle') TGTCCSID(*JOB)" "$MOCK_LOG"
expect "USRPRF(*USER) RPGPPOPT(*LVL1) COMPILEOPT('TGTCCSID(*JOB)')" "$MOCK_LOG"
expect 'DFTRDBCOL(DEMO123)' "$MOCK_LOG"
expect 'QSYS/CRTBNDCL PGM(DEMO123/START)' "$MOCK_LOG"
# Verify the exact operation order as well as presence.
actual=$(sed 's/ .*//' "$MOCK_LOG" | tr '\n' ' ')
[ "$actual" = 'QSYS/CHKOBJ QSYS/CRTLIB QSYS/CHKOBJ QSYS/RUNSQLSTM QSYS/CHKOBJ QSYS/RUNSQLSTM QSYS/CRTBNDRPG QSYS/CRTSQLRPGI QSYS/CRTBNDCL ' ]
printf 'PASS: first build, normalized library, command order\n'

reset_log
build DEMO123 > "$work/out" 2>&1
reject 'QSYS/CRTLIB' "$MOCK_LOG"
reject 'schema.sql' "$MOCK_LOG"
expect 'sample-data.sql' "$MOCK_LOG"
expect 'BUILD SUCCESS: 3' "$work/out"
printf 'PASS: repeat build reuses library and table\n'

cp "$work/project/src/rpgle/HELLO.rpgle" "$work/project/src/rpgle/GREETING.rpgle"
reset_log
build DEMO123 > "$work/out" 2>&1
expect 'BUILD SUCCESS: 4' "$work/out"
expect 'PGM(DEMO123/GREETING)' "$MOCK_LOG"
printf 'PASS: automatic new-program discovery\n'

reset_log
export MOCK_FAIL=CUSTLIST
if build DEMO123 > "$work/out" 2>&1; then exit 1; fi
unset MOCK_FAIL
expect 'IBM i command failed:' "$work/out"
reject 'QSYS/CRTBNDCL' "$MOCK_LOG"
reject 'BUILD SUCCESS' "$work/out"
printf 'PASS: compilation failure stops later commands\n'

reset_log
export MOCK_DENIED=1
if build DEMO123 > "$work/out" 2>&1; then exit 1; fi
unset MOCK_DENIED
expect 'CPF9802' "$work/out"
reject 'QSYS/CRTLIB' "$MOCK_LOG"
printf 'PASS: authority failure does not trigger create\n'

for invalid in MYDEVLIB QGPL PROD01 'BAD;CMD' '&STARTLIB' '' TOOLONGLIB1; do
    reset_log
    if build "$invalid" > "$work/out" 2>&1; then exit 1; fi
    [ ! -s "$MOCK_LOG" ]
done
printf 'PASS: invalid/placeholder/reserved targets rejected before commands\n'

reset_log
cp "$work/project/src/rpgle/HELLO.rpgle" "$work/project/src/sqlrpgle/hello.sqlrpgle"
if build DEMO123 > "$work/out" 2>&1; then exit 1; fi
expect 'Duplicate program object: HELLO' "$work/out"
[ ! -s "$MOCK_LOG" ]
rm "$work/project/src/sqlrpgle/hello.sqlrpgle"
printf 'PASS: duplicate names rejected before commands\n'

reset_log
cp "$work/project/src/rpgle/HELLO.rpgle" "$work/project/src/rpgle/TOO-LONG.rpgle"
if build DEMO123 > "$work/out" 2>&1; then exit 1; fi
expect 'Invalid program filename' "$work/out"
[ ! -s "$MOCK_LOG" ]
rm "$work/project/src/rpgle/TOO-LONG.rpgle"
printf 'PASS: invalid source filename rejected before commands\n'

reset_log
build DEMO123 run > "$work/out" 2>&1
expect "QSYS/CALL PGM(DEMO123/START) PARM('DEMO123')" "$MOCK_LOG"
[ "$(wc -l < "$MOCK_LOG" | tr -d ' ')" = 1 ]
printf 'PASS: run action does not rebuild\n'
reset_log
rm -f "$MOCK_STATE/table"
export MOCK_NO_TABLE=1
if build DEMO123 > "$work/out" 2>&1; then exit 1; fi
unset MOCK_NO_TABLE
expect 'Schema script did not create CUSTOMER.' "$work/out"
reject 'sample-data.sql' "$MOCK_LOG"
reject 'QSYS/CRTBNDRPG' "$MOCK_LOG"
printf 'PASS: schema postcondition prevents compilation without table\n'
printf '\n10 local simulated checks passed. No IBM i execution performed.\n'
