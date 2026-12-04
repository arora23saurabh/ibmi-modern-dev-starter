#!/bin/sh
# Era of i | IBM i Modern Development Starter Kit
# Run in IBM i PASE, not on a local Windows/Linux shell.
set -eu
LC_ALL=C
export LC_ALL

fail() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

# Intentionally limit names to letters/digits/underscore for predictable
# CL and SQL identifiers. Names are normalized to upper case.
valid_name() {
    case "$1" in
        ''|[!A-Z]*|*[!A-Z0-9_]*) return 1 ;;
    esac
    [ "${#1}" -le 10 ]
}

[ "$#" -ge 1 ] && [ "$#" -le 2 ] || fail 'Usage: sh build.sh DEVLIB [run]'
lib=$(printf '%s' "$1" | tr '[:lower:]' '[:upper:]')
mode=${2:-build}
valid_name "$lib" || fail 'Set STARTLIB in .env to a valid 1-10 character IBM i library name.'
case "$lib" in
    Q*|SYSIBM*|SYSTOOLS|SYSPROC|PROD*|PRD*|MYDEVLIB)
        fail "Refusing reserved, placeholder or production-like library: $lib" ;;
esac
case "$mode" in build|run) ;; *) fail 'Unknown operation. Use build or run.' ;; esac

root=$(CDPATH= cd "$(dirname "$0")" && pwd -P) || fail 'Cannot locate project root.'
case "$root" in *"'"*) fail 'An apostrophe in the IFS path is not supported.' ;; esac
command -v system >/dev/null 2>&1 || fail 'IBM i PASE system utility is required.'

run_cl() {
    printf '\n> %s\n' "$1"
    system "$1" || fail "IBM i command failed: $1"
}

# Distinguish missing objects from authorization and other errors.
# CHKOBJ escape messages are documented by IBM; never treat every failure
# as an instruction to create an object.
object_exists() {
    if result=$(system "QSYS/CHKOBJ OBJ($1) OBJTYPE($2)" 2>&1); then
        return 0
    fi
    case "$result" in
        *CPF9802*|*CPF9820*|*CPF9899*) fail "$result" ;;
        *CPF9801*|*CPF9810*) return 1 ;;
        *) fail "Cannot check $1 ($2): $result" ;;
    esac
}

if [ "$mode" = run ]; then
    printf 'Running demo in %s. See the job log for messages.\n' "$lib"
    cmd="QSYS/CALL PGM($lib/START) PARM('$lib')"
    printf "> %s\n" "$cmd"
    system -K -k "$cmd" || fail "IBM i command failed: $cmd"
    exit 0
fi

[ -f "$root/sql/schema.sql" ] && [ -f "$root/sql/sample-data.sql" ] ||
    fail 'Project SQL files are missing. Check the deployed directory.'

# Validate every program name and catch duplicate names before changing IBM i.
# A name can occur only once across the three source directories.
seen=' '
count=0
for source in "$root"/src/rpgle/*.rpgle "$root"/src/sqlrpgle/*.sqlrpgle "$root"/src/clle/*.clle; do
    [ -f "$source" ] || continue
    [ -r "$source" ] || fail "Source is not readable: $source"
    file=${source##*/}
    name=$(printf '%s' "${file%.*}" | tr '[:lower:]' '[:upper:]')
    valid_name "$name" || fail "Invalid program filename: $file"
    case "$seen" in *" $name "*) fail "Duplicate program object: $name" ;; esac
    seen="$seen$name "
    count=$((count + 1))
done
[ "$count" -gt 0 ] || fail 'No supported program source files found.'

printf '\nEra of i | Deploy & Build\nProject: %s\nTarget:  %s\nPrograms: %s\n' "$root" "$lib" "$count"

# Existing private development libraries (e.g. PUB400) are reused.
if object_exists "QSYS/$lib" '*LIB'; then
    printf 'Using existing library %s\n' "$lib"
else
    run_cl "QSYS/CRTLIB LIB($lib) TYPE(*TEST) AUT(*EXCLUDE) CRTAUT(*EXCLUDE) TEXT('Era of i starter development')"
fi

# Bootstrap DDL only if the table does not exist. Never replace/drop it.
# DFTRDBCOL keeps unqualified SQL names in the configured library.
if object_exists "$lib/CUSTOMER" '*FILE'; then
    printf 'CUSTOMER already exists; preserving its structure and rows.\n'
else
    # A plain private library may have no default journal. SQL7905 (severity
    # 20) is expected in that case: this demo deliberately uses COMMIT(*NONE).
    # Still stop for higher severity errors and verify that CUSTOMER exists.
    run_cl "QSYS/RUNSQLSTM SRCSTMF('$root/sql/schema.sql') COMMIT(*NONE) NAMING(*SQL) DFTRDBCOL($lib) ERRLVL(20)"
    object_exists "$lib/CUSTOMER" '*FILE' || fail 'Schema script did not create CUSTOMER.'
fi
# Insert missing demo IDs only. Existing values are never overwritten.
run_cl "QSYS/RUNSQLSTM SRCSTMF('$root/sql/sample-data.sql') COMMIT(*NONE) NAMING(*SQL) DFTRDBCOL($lib) ERRLVL(10)"

# Predictable build order: RPG, SQLRPGLE, then CL. Standalone programs only.
# All programs are rebuilt. The build is NOT atomic and does not roll back.
for source in "$root"/src/rpgle/*.rpgle "$root"/src/sqlrpgle/*.sqlrpgle "$root"/src/clle/*.clle; do
    [ -f "$source" ] || continue
    file=${source##*/}
    name=$(printf '%s' "${file%.*}" | tr '[:lower:]' '[:upper:]')
    case "$file" in
        *.rpgle)
            run_cl "QSYS/CRTBNDRPG PGM($lib/$name) SRCSTMF('$source') TGTCCSID(*JOB) DBGVIEW(*SOURCE) REPLACE(*YES) OUTPUT(*PRINT)" ;;
        *.sqlrpgle)
            run_cl "QSYS/CRTSQLRPGI OBJ($lib/$name) SRCSTMF('$source') OBJTYPE(*PGM) COMMIT(*NONE) OPTION(*SQL) DFTRDBCOL($lib) USRPRF(*USER) RPGPPOPT(*LVL1) COMPILEOPT('TGTCCSID(*JOB)') DBGVIEW(*SOURCE) REPLACE(*YES) OUTPUT(*PRINT)" ;;
        *.clle)
            run_cl "QSYS/CRTBNDCL PGM($lib/$name) SRCSTMF('$source') DFTACTGRP(*NO) ACTGRP(*NEW) DBGVIEW(*SOURCE) REPLACE(*YES) OUTPUT(*PRINT)" ;;
    esac
done
printf '\nBUILD SUCCESS: %s program(s) in %s\n' "$count" "$lib"
printf "Run: CALL PGM(%s/START) PARM('%s')\n" "$lib" "$lib"
