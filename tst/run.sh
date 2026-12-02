#!/bin/sh
# Runs the tests, with no screen: each one is a program under a script
# of actions (the test mode of `env.atm`), whose output is compared
# with what is expected.
#
#   tst/run.sh [--asan] [name ...]
#
# With no names, it fetches IUP if it is not there (`./get-iup.sh`) and
# runs every test, plain and then with `--asan`.
#
# A test `name` is:
#
#   tst/name.atm or exs/name.atm    the program (`7guis-x` is
#                                   `exs/7guis/x.atm`)
#   tst/name.script                 the actions, one per line (optional)
#   tst/name.out                    the expected output
#   tst/name.env                    the environments, in order (optional;
#                                   by default this one alone)
#
# Each program is built by the compiler of `../lang` (or `LANG_DIR`),
# with its environments given by `--env` (this directory, and others
# such as `tst/primary` or `../env-uv`). A test whose environment is
# missing is skipped.
#
# A program with a `test` block at its top level is built with `-t`, and
# its tests drive it (see `tst/unit.atm`).
#
# Requires `xvfb-run`, and `import` and `compare` (ImageMagick) for the
# screenshots, which go to `out/`. A screenshot with a reference in
# `tst/shots/` must be identical to it, pixel by pixel; `UPDATE_SHOTS=1`
# records the references. The animations and the blink of the caret of
# GTK are off (`tst/gtk/`), so that the pixels are stable. With
# `--asan`, the programs run under the address sanitizer. GTK and
# the libraries under it leak on their own, so a leak only fails a test
# if the stack of its allocation has a function of the runtime of Atmos
# or of `env.atm`; any other error of the sanitizer always fails it.

cd "$(dirname "$(realpath "$0")")/.." || exit 1

# no names: both runs
if [ $# -eq 0 ]; then
    [ -f iup/libiup.so ] || ./get-iup.sh || exit 1
    tst/run.sh $(ls tst/*.out | sed 's|tst/||; s|\.out$||') || exit 1
    exec tst/run.sh --asan $(ls tst/*.out | sed 's|tst/||; s|\.out$||')
fi
debug=
if [ "$1" = "--asan" ]; then
    debug=--debug=asan
    shift
fi

mkdir -p out
LANG_DIR=${LANG_DIR:-$(cd ../lang 2>/dev/null && pwd)}
pass=0
fail=0
for t in "$@"; do
    prog=tst/$t.atm
    [ -f "$prog" ] || prog=exs/$t.atm
    [ -f "$prog" ] || prog=exs/7guis/${t#7guis-}.atm
    script=
    if [ -f "tst/$t.script" ]; then
        script=$(grep -v '^#' "tst/$t.script" | grep -v '^$' | paste -sd";" -)
    fi
    why=
    # the environments, in order (`tst/name.env`, directories from the
    # root of the repository), or this one alone
    envs=.
    [ -f "tst/$t.env" ] && envs=$(cat "tst/$t.env")
    opts=
    skip=
    for d in $envs; do
        if [ ! -f "$d/env.atm" ]; then
            skip=$d
        fi
        opts="$opts --env=$(cd "$d" 2>/dev/null && pwd)/"
    done
    if [ -n "$skip" ]; then
        echo "SKIP $t    (needs the environment $skip)"
        continue
    fi
    # a program with `test` blocks runs them (`-t`)
    opt=
    if grep -q '^test {' "$prog"; then
        opt=--test
    fi
    if ! "$LANG_DIR/atmos" $opts $opt $debug --emit=exe:"out/$t.exe" "$prog" \
            > "out/$t.log" 2>&1; then
        why="does not compile (see out/$t.log)"
    else
        XDG_CONFIG_HOME=$PWD/tst/gtk GTK_THEME=Adwaita LSAN_OPTIONS=exitcode=0 IUP_ATM_SCRIPT="$script" \
            timeout 60 xvfb-run -a -s "-screen 0 640x480x24" \
            sh -c '"$0" > "$1" 2> "$2"' "out/$t.exe" "out/$t.res" "out/$t.log"
        code=$?
        echo "exit $code" >> "out/$t.res"
        if ! diff "tst/$t.out" "out/$t.res" > "out/$t.diff"; then
            why="unexpected output (see out/$t.diff)"
        elif grep -qE '^ +#[0-9]+ .* in (ati_|atm_|a_)[A-Za-z0-9_]* ' "out/$t.log"; then
            why="leak (see out/$t.log)"
        fi
        # the screenshots, against the references in tst/shots
        for png in $(grep -o 'shot:out/[^;]*\.png' "tst/$t.script" 2>/dev/null | sed 's|shot:out/||'); do
            if [ -n "$UPDATE_SHOTS" ]; then
                mkdir -p tst/shots
                cp "out/$png" "tst/shots/$png"
            elif [ -f "tst/shots/$png" ] && [ -z "$why" ]; then
                ae=$(compare -metric AE "tst/shots/$png" "out/$png" null: 2>&1)
                if [ "$ae" != "0" ]; then
                    why="screenshot $png differs in $ae pixels"
                fi
            fi
        done
    fi
    if [ -z "$why" ]; then
        echo "OK   $t"
        pass=$((pass+1))
    else
        echo "FAIL $t    $why"
        fail=$((fail+1))
    fi
done

echo "pass=$pass fail=$fail"
[ $fail -eq 0 ]
