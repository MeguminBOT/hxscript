#!/bin/sh
# Checks that a script's error does not end a program whose output is closed, as that of a game started
# without a console is.
#
#   sh test/closed-output.sh              every target whose runtime is installed
#   sh test/closed-output.sh cpp neko     just those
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

present() {
	echo cpp
	have node && echo js
	have neko && echo neko
	have python && echo python
	[ -x "$HL/hl.exe" ] || have hl && echo hl
	have java && echo java
	return 0
}

build() {
	case "$1" in
		cpp) set -- -cpp "$WORK/cpp" ;;
		js) set -- -js "$WORK/closed.js" ;;
		neko) set -- -neko "$WORK/closed.n" ;;
		python) set -- -python "$WORK/closed.py" ;;
		hl) set -- -hl "$WORK/closed.hl" ;;
		java) set -- --jvm "$WORK/closed.jar" ;;
	esac

	haxe test/lib/host.hxml -main ClosedOutput "$@"
}

runner() {
	case "$1" in
		cpp) if [ -x "$WORK/cpp/ClosedOutput.exe" ]; then echo "$WORK/cpp/ClosedOutput.exe"; else echo "$WORK/cpp/ClosedOutput"; fi ;;
		js) echo "node $WORK/closed.js" ;;
		neko) echo "neko $WORK/closed.n" ;;
		python) echo "python -X utf8 $WORK/closed.py" ;;
		hl) if have hl; then echo "hl $WORK/closed.hl"; else echo "$HL/hl.exe $WORK/closed.hl"; fi ;;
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

for target in ${*:-$(present)}; do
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
