#!/bin/sh
# Every suite, in one command, reported by part rather than by file.
#
#   sh test/all.sh                  everything
#   sh test/all.sh --quick          only `modes` and `host`
#   sh test/all.sh --no-sandbox     skip the two sandboxes, which have to be built first
#
# There are five parts, and each answers a question of its own:
#
#   targets   does the library build and pass its tests on each Haxe target, and built other ways
#   steps     does what the library does to a host's build come out right
#   answers   are the answers written beside the cases Haxe's own
#   modes     does a script give them, interpreted and compiled, on each target
#   host      does a real project answer as Haxe does, interpreted and compiled
#
# `host` drives both sandboxes, which have to be built with `./build.sh --with-tests`: an ordinary build does not carry
# their test projects, nor what Haxe itself makes of them.
#
# Exit is non-zero on an unexpected failure and on anything that could not be run: what was not checked is not right.
# What known-failing.txt lists does not fail the run.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
BIN="$ROOT/bin_test"

QUICK=0
SANDBOX=1

for arg in "$@"; do
	case "$arg" in
		--quick) QUICK=1 ;;
		--no-sandbox) SANDBOX=0 ;;
		*) echo "test/all.sh: no option called '$arg'" >&2; exit 2 ;;
	esac
done

cd "$ROOT"
mkdir -p "$BIN"

failures=0
summary=""

note() {
	summary="$summary
$(printf '  %-22s %s' "$1" "$2")"
}

# Runs one part, shows the lines of it that say how each thing did, and keeps the rest in a log.
#
#   $1  its name    $2  what those lines look like    $3...  the command
part() {
	name=$1
	lines=$2
	shift 2
	log="$BIN/all-$name.log"

	if "$@" > "$log" 2>&1; then
		note "$name" "ok"
	else
		note "$name" "FAILED, see bin_test/all-$name.log"
		failures=$((failures + 1))
	fi

	grep -E "$lines" "$log" || true
}

if [ "$QUICK" = "0" ]; then
	printf '\n=== targets: the library on each Haxe target ===\n\n'
	part targets '^[a-z0-9-]+ +(ok|FAIL|known-fail)' sh "$HERE/run.sh"
	part variants '^[a-z0-9-]+ +(ok|FAIL|known-fail)' sh "$HERE/run.sh" variants

	printf '\n=== steps: what the library does to a build ===\n\n'
	part steps '^[a-z-]+: ' sh "$HERE/steps.sh"

	printf '\n=== answers: the written ones against Haxe ===\n\n'
	part answers '^(  [a-z]|==)' haxe "$HERE/lib/judge.hxml"
fi

printf '\n=== modes: one script, every way of running it ===\n\n'

# Collected first, then judged. `conformance.sh` writes one column per mode and decides nothing;
# `Table` is where every judgement lives, so that two columns cannot disagree about what agreement
# means. It prints the by-part grid and writes the page.
part collecting 'rows$|: (does not|resuming)' sh "$HERE/lib/conformance.sh"
part modes '' haxe "$HERE/lib/table.hxml"

if [ "$SANDBOX" = "1" ]; then
	printf '\n=== host: a real project, as Haxe answers it ===\n\n'

	# Asks the heaps sandbox about one project. It ends with 1 when an answer is wrong or nothing was compared.
	heaps() (
		cd "$ROOT/apps/sandbox-heaps/export/hlc" || exit 1
		if [ -x ./Sandbox.exe ]; then ./Sandbox.exe --conform "$1"; else ./Sandbox --conform "$1"; fi
	)

	for project in conform widgets heaps3d; do
		part "heaps-$project" '^==' heaps "$project"
	done

	part sandbox '^==|FAIL' sh "$HERE/sandbox.sh"
fi

printf '\n=== summary ===\n%s\n\n' "$summary"

if [ "$failures" -eq 0 ]; then
	echo "no unexpected failures"
	echo "detail: docs/support-table.md"
	exit 0
fi

echo "$failures unexpected failure(s); logs in bin_test"
exit 1
