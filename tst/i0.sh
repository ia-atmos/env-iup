#!/bin/sh
# The check of I0: a program in C that opens a dialog with a button under
# a virtual display, presses it, and takes a screenshot (out/i0.png).
# Needs Xvfb and ImageMagick (import).
cd "$(dirname "$(realpath "$0")")/.." || exit 1
IUP=$PWD/iup
[ -f "$IUP/libiup.so" ] || ./get-iup.sh || exit 1
mkdir -p out
gcc -Wall -o out/i0 tst/i0.c -I"$IUP/include" -L"$IUP" -liup -Wl,-rpath,"$IUP" || exit 1
exec xvfb-run -a -s "-screen 0 640x480x24" out/i0
