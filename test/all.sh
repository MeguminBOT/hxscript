#!/bin/sh
# Every suite, in one command, reported by part rather than by file.
#
#   sh test/all.sh                  everything that can run here
#   sh test/all.sh --quick          only `modes` and `host`
#   sh test/all.sh --no-sandbox     skip the two sandboxes, which have to be built first
#
# There are five parts, and each answers a question of its own:
#
#   targets   does the library build and pass its tests on each Haxe target, and built other ways
#   steps     does what the library does to a host's build come out right
#   answers   are the answers written beside the cases Haxe's own
#   modes     does a script give them, interpreted and compiled, on each target
#   host      does a real project's interop hold up, interpreted against compiled
#
# `host` drives both sandboxes. The conformance projects of the heaps one are not carried by an ordinary build
# of it: build it with `./build.sh --with-tests`. What is not built is reported as skipped.
#
# Exit is non-zero only on an unexpected failure. What known-failing.txt lists does not fail the run.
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
	part targets '^[a-z0-9-]+ +(ok|built|FAIL|known-fail|skipped)' sh "$HERE/run.sh"
	part variants '^[a-z0-9-]+ +(ok|built|FAIL|known-fail|skipped)' sh "$HERE/run.sh" variants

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
	printf '\n=== host: a real project, interpreted against compiled ===\n\n'

	app="$ROOT/apps/sandbox-heaps/export/hlc/Sandbox.exe"

	if [ ! -x "$app" ]; then
		note "host" "skipped, no build at apps/sandbox-heaps/export/hlc"
		echo "  build it with: cd apps/sandbox-heaps && ./build.sh --with-tests"
	elif [ ! -d "$ROOT/apps/sandbox-heaps/export/hlc/assets/conformance" ]; then
		# The conformance projects are fixtures rather than shipped examples, so an ordinary build
		# leaves them out. Said plainly here, because "did not report" three times reads as the app
		# being broken rather than as the build not carrying what this drives.
		note "host" "skipped, built without the conformance projects"
		echo "  rebuild with: cd apps/sandbox-heaps && ./build.sh --with-tests"
	else
		differing=0

		for project in conform widgets heaps3d; do
			line=$(cd "$(dirname "$app")" && ./Sandbox.exe --conform "$project" 2>/dev/null | grep -E '^== ' || true)
			printf '  %-10s %s\n' "$project" "${line:-did not report}"

			case "$line" in
				*' 0 differ'*) ;;
				'') note "host/$project" "did not report"; differing=$((differing + 1)) ;;
				*) note "host/$project" "DIFFERS"; differing=$((differing + 1)) ;;
			esac
		done

		failures=$((failures + differing))

		# Written out rather than as `[ ... ] && note ...`, which under `set -e` ends the run as soon
		# as the test is false, so a single differing project would take the summary with it.
		if [ "$differing" -eq 0 ]; then
			note "host" "nothing differs"
		fi
	fi

	if [ -d "$ROOT/apps/sandbox/export" ]; then
		part sandbox '^==|FAIL' sh "$HERE/sandbox.sh"
	else
		note "sandbox" "skipped, no build of apps/sandbox"
		echo "  build it with: cd apps/sandbox && ./build.sh"
	fi
fi

printf '\n=== summary ===\n%s\n\n' "$summary"

if [ "$failures" -eq 0 ]; then
	echo "no unexpected failures"
	echo "detail: docs/support-table.md"
	exit 0
fi

echo "$failures unexpected failure(s); logs in bin_test"
exit 1
