#!/bin/sh
# Checks that a script's error does not end a program whose output is closed, as that of a game started
# without a console is.
#
#   sh test/closed-output.sh              every supported target
#   sh test/closed-output.sh cpp neko     just those
#
# `cppia` and `hl-bytecode` are programs that compile their scripts, on hxcpp and on HashLink, and have a compiled one
# fail as well. A program on HashLink is one made through C. `hlvm`, python and java are checked only when they are named.
#
# Such a program cannot say anything, so it answers with its exit code, which is 42 when it went on after the
# error. Each is run with its output open first, so that one that is broken either way does not count as
# broken by this.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
WORK="$ROOT/bin_test/closed"
HL=${HLPATH:-/c/hashlink/hashlink-1.16.0-win}

cd "$ROOT"
mkdir -p "$WORK"
. "$HERE/lib/known.sh"

have() {
	command -v "$1" >/dev/null 2>&1
}

SUPPORTED="cpp cppia hl hl-bytecode js neko"

build() {
	case "$1" in
		cpp) set -- -cpp "$WORK/cpp" ;;
		cppia) set -- -D hxs_compiled -D scriptable -D hxscript_cppia -dce no -cpp "$WORK/cppia" ;;
		hl) set -- -D hxscript_hl -D hxscript_no_jit -D hl-ver=1.16.0 -D no-compilation -hl "$WORK/hl/main.c" ;;
		hl-bytecode) set -- -D hxs_compiled -D hxscript_hl -D hl-ver=1.16.0 -D no-compilation -hl "$WORK/hl-bytecode/main.c" ;;
		js) set -- -js "$WORK/closed.js" ;;
		neko) set -- -neko "$WORK/closed.n" ;;
		python) set -- -python "$WORK/closed.py" ;;
		hlvm) set -- -hl "$WORK/closed.hl" ;;
		java) set -- --jvm "$WORK/closed.jar" ;;
	esac

	HLPATH="$HL" haxe test/lib/host.hxml -main ClosedOutput "$@" || return 1

	for lib in libhl.dll libhl.so libhl.dylib; do
		for made in hl hl-bytecode; do
			if [ -d "$WORK/$made" ] && [ -f "$HL/$lib" ]; then cp "$HL/$lib" "$WORK/$made/" || return 1; fi
		done
	done
}

# hxcpp and HashLink's own tool append .exe on Windows only.
binary() {
	if [ -x "$1.exe" ]; then echo "$1.exe"; else echo "$1"; fi
}

runner() {
	case "$1" in
		cpp|cppia) binary "$WORK/$1/ClosedOutput" ;;
		hl|hl-bytecode) binary "$WORK/$1/main" ;;
		js) echo "node $WORK/closed.js" ;;
		neko) echo "neko $WORK/closed.n" ;;
		python) echo "python -X utf8 $WORK/closed.py" ;;
		hlvm) if have hl; then echo "hl $WORK/closed.hl"; else echo "$HL/hl.exe $WORK/closed.hl"; fi ;;
		java) echo "java -jar $WORK/closed.jar" ;;
	esac
}

failed=0

# Prints one line, and counts it when the list does not expect it.
#
#   $1  the target    $2  which output is closed    $3  the exit code
say() {
	if [ "$3" -eq 42 ]; then
		if excused closed-output "$1, $2"; then
			echo "  FAIL  $1, $2: is listed as failing and does not"
			failed=1
		else
			echo "  ok    $1, $2"
		fi
	elif excused closed-output "$1, $2"; then
		echo "  known $1, $2: ended with $3"
	else
		echo "  FAIL  $1, $2: ended with $3"
		failed=1
	fi
}

echo "a script's error in a program whose output is closed"

for target in ${*:-$SUPPORTED}; do
	if ! build "$target" > "$WORK/$target.log" 2>&1; then
		if excused closed-output "$target, *"; then
			echo "  known $target: does not build"
		else
			echo "  FAIL  $target: does not build, see $WORK/$target.log"
			failed=1
		fi
		continue
	fi

	run=$(runner "$target")

	code=0; $run > "$WORK/$target.out" 2>&1 || code=$?
	say "$target" 'all open' "$code"
	code=0; $run > "$WORK/$target.out" 2>&- || code=$?
	say "$target" 'errors closed' "$code"
	code=0; $run >&- 2>&- || code=$?
	say "$target" 'all closed' "$code"
done

[ "$failed" = 0 ] || { echo "== FAILED =="; exit 1; }
echo "== ok =="
