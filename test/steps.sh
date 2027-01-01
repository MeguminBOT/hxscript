#!/bin/sh
# Runs every check of a build step: what the library does to a host's build before any script runs.
#
#   sh test/steps.sh                 all of them
#   sh test/steps.sh preset          one, by the name of its file
#
# Each is a script of its own beside this one and can be run alone. One that is known to fail is listed in
# known-failing.txt under `steps` by that name. The outcome is kept in bin_test/results.
#
# They build with `-lib hxscript`, which is whatever haxelib says it is. Started from here it is this checkout:
# bin_test gets a haxelib repository of its own for as long as they run, which names it, and the libraries
# the completion check builds against where the usual repository has them.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
BIN="$ROOT/bin_test"

ALL="blocked-types bridge-abstract-loop bridge-class-value bridge-default-argument bridge-extractor bridge-names preset completion warm-server closed-output"

cd "$ROOT"
mkdir -p "$BIN"
. "$HERE/lib/known.sh"
SOURCE=$(haxe -cp test/lib --run Results source)

native() {
	if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi
}

library() {
	mkdir -p "$BIN/.haxelib/$1"
	printf '%s/' "$(native "$2")" > "$BIN/.haxelib/$1/.dev"
}

rm -rf "$BIN/.haxelib"
others=$(for lib in hxcpp ${GAME-flixel}; do haxelib path "$lib" 2>/dev/null || true; done | tr -d '\r' | sed -n 's/^-D \([^=]*\)=.*/\1/p' | sort -u)

for lib in $others; do
	library "$lib" "$(haxelib libpath "$lib" | tr -d '\r' | sed 's,[\\/]*$,,')"
done

library hxscript "$ROOT"
trap 'rm -rf "$BIN/.haxelib"' EXIT

wrong=""
listed=0
count=0

for step in ${*:-$ALL}; do
	count=$((count + 1))

	if sh "$HERE/$step.sh" > "$BIN/step-$step.log" 2>&1; then
		if excused steps "$step"; then
			echo "$step: FAIL, is listed as failing and does not"
			wrong="$wrong $step"
		else
			echo "$step: ok"
		fi
	elif excused steps "$step"; then
		echo "$step: known to fail"
		listed=$((listed + 1))
	else
		echo "$step: FAIL, see $BIN/step-$step.log"
		sed 's/^/    /' "$BIN/step-$step.log" | tail -12
		wrong="$wrong $step"
	fi
done

if [ -z "$wrong" ]; then verdict=passed; else verdict=failed; fi

if [ $# -eq 0 ]; then
	haxe -cp test/lib --run Results write steps "$SOURCE" "$verdict" "$listed" "$count checks, $listed known to fail${wrong:+, failed:$wrong}"
fi

[ "$verdict" = passed ]
