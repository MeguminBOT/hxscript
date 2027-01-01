#!/bin/sh
# Runs projects over lime, openfl and flixel in every way a host may run them, and compares what they answer with what
# they answer when Haxe compiles them.
#
#   sh test/sandbox.sh                 all of them
#   sh test/sandbox.sh interop         those whose name holds that
#
# It drives the app of apps/sandbox, which has to be built `--with-tests` first, as that puts the projects into it the
# way Haxe compiles them. SANDBOX names another folder it was built into. Each project runs interpreted, compiled
# without the jit and compiled with it, and the two `interop` ones also with every choice of their modules compiled and
# the rest interpreted.
#
# A run is right when it ends by itself, finds nothing wrong with itself (see `JitProbe`, which runs the projects), and
# answers what Haxe's own program does, line by line. One that is known not to is listed in known-failing.txt under
# `sandbox` by its name. The projects `decoy` and `decoy-stays` are wrong on purpose, and it is a failure when that is
# not noticed.
# What each printed is kept in bin_test/sandbox.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
OUT="$ROOT/bin_test/sandbox"
ONLY=${1:-}
FRAMES=10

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
	echo "sandbox.sh: no build of apps/sandbox. Build it with: cd apps/sandbox && ./build.sh --with-tests" >&2
	exit 2
fi

native() {
	if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi
}

SCREEN=
if [ -z "${DISPLAY:-}" ] && [ "$(uname -s)" = Linux ] && command -v xvfb-run >/dev/null 2>&1; then
	SCREEN="xvfb-run -a"
fi

LIMIT=
if command -v timeout >/dev/null 2>&1; then
	LIMIT="timeout 300"
fi

rm -rf "$OUT"
mkdir -p "$OUT/projects"
cp -r "$ROOT"/apps/sandbox/assets/templates/* "$ROOT"/apps/sandbox/test/projects/* "$OUT/projects/"
PROJECTS=$(native "$OUT/projects")

count=0
listed=0
wrong=0
said=

# Whether a run was asked for.
chosen() {
	case "$1" in
		*"$ONLY"*) return 0 ;;
	esac
	return 1
}

# Runs the app and keeps what it printed as <name>.txt, what it complained of as <name>.err, and its answers, which are
# the lines that are not about the run, as <name>.answers. What is wrong with the run by itself is in `said` then.
#
#   $1  a name    $2...  what the app is told
ask() {
	file="$OUT/$1"
	shift
	code=0
	(cd "$(dirname "$APP")" && $SCREEN sh -c 'err=$1; shift; exec "$@" 2> "$err"' ask "$file.err" $LIMIT "$APP" --projects "$PROJECTS" "$@") > "$file.txt" || code=$?
	grep -v '^# ' "$file.txt" | tr -d '\r' | sed -E 's/(^|[^A-Za-z0-9_.])own\.[a-z_]+\./\1/g' > "$file.answers" || true

	said=
	if grep -q '^# WRONG' "$file.txt"; then
		said=$(grep -m1 '^# WRONG' "$file.txt" | tr -d '\r' | cut -c9-190)
	elif [ "$code" -ne 0 ]; then
		said="ended with $code: $(cat "$file.txt" "$file.err" | grep -v '^[[:space:]]*$' | tail -1 | tr -d '\r' | cut -c1-140)"
	elif [ ! -s "$file.answers" ]; then
		said="answers nothing"
	fi
}

# Says how a run went.
#
#   $1  its name    $2  what is wrong with it, or nothing
tell() {
	count=$((count + 1))

	if [ -z "$2" ]; then
		if excused sandbox "$1"; then
			echo "  FAIL  $1: is listed as failing and does not"
			wrong=$((wrong + 1))
		else
			echo "  ok    $1"
		fi
	elif excused sandbox "$1"; then
		echo "  known $1: $2"
		listed=$((listed + 1))
	else
		echo "  FAIL  $1: $2"
		wrong=$((wrong + 1))
	fi
}

# Has a project answer the way Haxe compiled it, once.
#
#   $1  a name    $2...  what the app is told
own() {
	[ -f "$OUT/$1-own.answers" ] && return 0
	title="$1-own"
	shift
	ask "$title" "$@" --own
	if [ -z "$said" ] && grep -q '^BAD' "$OUT/$title.answers"; then
		said="a written answer is not Haxe's: $(grep -m1 '^BAD' "$OUT/$title.answers" | cut -c1-160)"
	fi
	tell "$title" "$said"
}

# What has to be noticed about a project that is wrong on purpose, in what is said of the run or in its own complaints.
noticed() {
	case "$1" in
		decoy-throws-*) echo threw ;;
		decoy-reports-interp) echo reported ;;
		decoy-reports-*) echo threw ;;
		decoy-stays-*) echo 'left interpreted' ;;
		decoy-*) echo 'not as Haxe' ;;
	esac
}

# Runs one project and compares its answers with those of Haxe's own program.
#
#   $1  a name    $2  whose answers it has to give    $3  how the scripts are run    $4...  what the app is told
run() {
	name=$1
	want="$OUT/$2-own.answers"
	how=$3
	shift 3
	ask "$name" "$@" $how

	if [ -z "$said" ]; then
		if [ ! -s "$want" ]; then
			said="there is nothing to compare it with"
		elif ! cmp -s "$want" "$OUT/$name.answers"; then
			said="not as Haxe, whose answer is first: $(diff "$want" "$OUT/$name.answers" | grep '^[<>]' | head -2 | cut -c1-120 | tr '\n' ' ')"
		fi
	fi

	lie=$(noticed "$name")
	if [ -n "$lie" ]; then
		case "$said $(grep '^# WRONG' "$OUT/$name.txt" || true)" in
			*"$lie"*) said= ;;
			*) said="is wrong on purpose, and all that was noticed is: ${said:-nothing}" ;;
		esac
	fi

	tell "$name" "$said"
}

# Runs one project in some of the three ways.
#
#   $1  a name    $2  the ways    $3...  what the app is told
ways() {
	group=$1
	ways=$2
	shift 2

	for way in $ways; do
		chosen "$group-$way" || continue
		own "$group" "$@"
		run "$group-$way" "$group" "$(flags "$way")" "$@"
	done
}

# How the app is told one of the three ways.
flags() {
	case "$1" in
		interp) echo --interp ;;
		nojit) echo --nojit ;;
	esac
}

ALL="interp nojit jit"

# Runs one of the two `interop` projects with every choice of its modules compiled.
mixes() {
	project=$1
	set -- Run Actor Hero Numbers Words
	choice=1

	while [ "$choice" -lt 31 ]; do
		names=
		[ $((choice & 1)) -ne 0 ] && names="$names,$1"
		[ $((choice & 2)) -ne 0 ] && names="$names,$2"
		[ $((choice & 4)) -ne 0 ] && names="$names,$3"
		[ $((choice & 8)) -ne 0 ] && names="$names,$4"
		[ $((choice & 16)) -ne 0 ] && names="$names,$5"
		names=${names#,}

		for way in nojit jit; do
			chosen "$project-$way-$names" || continue
			own "$project" --probe "$project" --play "$FRAMES"
			run "$project-$way-$names" "$project" "$(flags "$way") --only $names" --probe "$project" --play "$FRAMES"
		done
		choice=$((choice + 1))
	done
}

# Runs projects one after the other in one program, where each has to answer as it does alone.
#
#   $1  a name    $2...  the projects
after_another() {
	group=$1
	shift

	for way in $ALL; do
		chosen "$group-$way" || continue

		: > "$OUT/$group.joined"
		for project in "$@"; do
			own "$project" --probe "$project" --play "$FRAMES"
			cat "$OUT/$project-own.answers" >> "$OUT/$group.joined"
		done
		mv "$OUT/$group.joined" "$OUT/$group-own.answers"

		run "$group-$way" "$group" "$(flags "$way")" --probe "$(echo "$*" | tr ' ' ',')" --play "$FRAMES"
	done
}

for project in flixel openfl lime plain interop interop-full; do
	ways "$project" "$ALL" --probe "$project" --play "$FRAMES"
done

for bit in GroupByModule GroupByName PlainGroup BorderStyle ShortSuper NoConstructor WithConstructor SpriteNoConstructor; do
	ways "$bit" "$ALL" --probe bits --call "$bit.go"
done

for project in interop interop-full; do
	ways "$project-using" "$ALL" --probe "$project" --call UsingRun.go
	mixes "$project"
done

for project in flixel openfl lime plain interop interop-full; do
	after_another "$project-twice" "$project" "$project"
done

after_another one-after-another flixel openfl lime plain interop flixel

for lie in differs stops throws reports; do
	ways "decoy-$lie" "$ALL" --probe decoy --call "Decoy.$lie"
done

for entry in State Shape Layer; do
	ways "decoy-$entry" "$ALL" --probe decoy --play "$FRAMES" --entry "$entry"
done

ways decoy-stays "nojit jit" --probe decoy-stays --call Stays.go

echo "== $count runs, $wrong wrong, $listed known to be =="
[ "$count" -gt 0 ] && [ "$wrong" -eq 0 ]
