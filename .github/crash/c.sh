#!/bin/sh
# Writes the C of the small program: the twin, what it says, and nothing of the library.
set -e
haxe -cp src -cp test/common -cp test/common/fixtures -cp test/lib -cp .github/crash --macro "Grids.write()" -main Crash -D hl-ver=1.16.0 -D no-compilation -hl bin_test/crash/main.c
ls bin_test/crash | head
wc -l bin_test/crash/twins/followed/Emptied.c
