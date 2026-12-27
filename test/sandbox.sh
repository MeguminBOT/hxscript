#!/bin/sh
# Runs projects over lime, openfl and flixel in every way a host may run them, and compares the answers.
#
#   sh test/sandbox.sh                 all of them
#   sh test/sandbox.sh interop         those whose name holds that
#
# It drives the app of apps/sandbox, which has to be built first: SANDBOX names another folder it was built
# into. Each project runs interpreted, compiled without the jit and compiled with it, and the two `interop`
# ones also with every choice of their modules compiled and the rest interpreted.
#
# A run is right when it ends by itself, nothing in it is wrong by its own account, and it says what the same
# project says interpreted. One that is known not to is listed in known-failing.txt under `sandbox` by its name.
# What each printed is kept in bin_test/sandbox.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
OUT="$ROOT/bin_test/sandbox"
ONLY=${1:-}

. "$HERE/lib/known.sh"

find_app() {
	for folder in ${SANDBOX:-"$ROOT/apps/sandbox/export/windows/bin" "$ROOT/apps/sandbox/export/linux/bin" "$ROOT/apps/sandbox/export/macos/bin/Sandbox.app/Contents/MacOS"}; do
		for name in Sandbox.exe Sandbox; do
			if [ -f "$folder/$name" ]; then echo "$folder/$name"; return 0; fi
		done
	done
}

APP=$(find_app)

if [ -z "$APP" ]; then
	echo "sandbox.sh: no build of apps/sandbox. Build it with: cd apps/sandbox && ./build.sh" >&2
	exit 2
fi

native() {
	if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi
}

SCREEN=
if [ -z "${DISPLAY:-}" ] && [ "$(uname -s)" = Linux ] && command -v xvfb-run >/dev/null 2>&1; then
	SCREEN="xvfb-run -a"
fi

rm -rf "$OUT"
mkdir -p "$OUT/projects"
cp -r "$ROOT"/apps/sandbox/assets/templates/* "$ROOT"/apps/sandbox/test/projects/* "$OUT/projects/"
PROJECTS=$(native "$OUT/projects")

count=0
listed=0
wrong=0

# What a run answered: everything after the line that says what is run, without times.
answers() {
	sed -n '/^--- [^p].* ---/,$p' "$1" | grep -v '^--- interpreter did\|^uptime\|^  Called from' || true
}

# Runs one project and says how it went.
#
#   $1  a name    $2  the run it has to agree with    $3...  what the app is told
run() {
	name=$1
	like=$2
	shift 2

	case "$name" in
		*"$ONLY"*) ;;
		*) return 0 ;;
	esac

	count=$((count + 1))
	file="$OUT/$name.txt"
	code=0
	(cd "$(dirname "$APP")" && $SCREEN "$APP" --projects "$PROJECTS" "$@") > "$file" 2>&1 || code=$?
	said=

	if [ "$code" -ne 0 ]; then
		said="ended with $code: $(grep -v '^ *$' "$file" | tail -1 | cut -c1-120)"
	elif grep -q '^BAD\|THREW\|did not construct' "$file"; then
		said=$(grep -m1 '^BAD\|THREW\|did not construct' "$file" | cut -c1-160)
	elif [ -f "$OUT/$like.txt" ]; then
		answers "$OUT/$like.txt" > "$OUT/want"
		answers "$file" > "$OUT/got"
		cmp -s "$OUT/want" "$OUT/got" || said="not as interpreted: $(diff "$OUT/want" "$OUT/got" | sed -n 2p | cut -c1-140)"
	fi

	if [ -z "$said" ]; then
		if excused sandbox "$name"; then
			echo "  FAIL  $name: is listed as failing and does not"
			wrong=$((wrong + 1))
		else
			echo "  ok    $name"
		fi
	elif excused sandbox "$name"; then
		echo "  known $name: $said"
		listed=$((listed + 1))
	else
		echo "  FAIL  $name: $said"
		wrong=$((wrong + 1))
	fi
}

# Runs one project in the three ways.
#
#   $1  a name    $2...  what the app is told
every() {
	name=$1
	shift
	run "$name-interp" "$name-interp" "$@" --interp
	run "$name-nojit" "$name-interp" "$@" --nojit
	run "$name-jit" "$name-interp" "$@"
}

# Runs one of the two `interop` projects with every choice of its modules compiled.
mixes() {
	set -- "$1" Run Actor Hero Numbers Words
	project=$1
	choice=1

	while [ "$choice" -lt 31 ]; do
		names=
		[ $((choice & 1)) -ne 0 ] && names="$names,$2"
		[ $((choice & 2)) -ne 0 ] && names="$names,$3"
		[ $((choice & 4)) -ne 0 ] && names="$names,$4"
		[ $((choice & 8)) -ne 0 ] && names="$names,$5"
		[ $((choice & 16)) -ne 0 ] && names="$names,$6"
		names=${names#,}
		run "$project-nojit-$names" "$project-interp" --probe "$project" --call Run.go --only "$names" --nojit
		run "$project-jit-$names" "$project-interp" --probe "$project" --call Run.go --only "$names"
		choice=$((choice + 1))
	done
}

every flixel --probe flixel --make Playground --tick 20
every openfl --probe openfl --make Shapes --tick 5
every lime --probe lime --make Bars --tick 5
every plain --probe plain --call Report.main

for bit in GroupByModule GroupByName PlainGroup BorderStyle ShortSuper NoConstructor WithConstructor SpriteNoConstructor; do
	every "$bit" --probe bits --call "$bit.go"
done

for project in interop interop-full; do
	every "$project" --probe "$project" --call Run.go
	every "$project-using" --probe "$project" --call UsingRun.go
	mixes "$project"
done

for project in flixel openfl lime interop interop-full; do
	run "$project-twice" none --probe "$project,$project"
done

run interop-again none --probe interop,interop --call Run.go
run one-after-another none --probe flixel,openfl,lime,plain,interop,flixel

echo "== $count runs, $wrong wrong, $listed known to be =="
[ "$wrong" -eq 0 ]
