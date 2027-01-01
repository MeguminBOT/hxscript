#!/bin/sh
# Collects one conformance column per way of running a script, surviving cases that end the process.
#
#   sh test/lib/conformance.sh                               every supported column that can run on this machine
#   sh test/lib/conformance.sh hlvm-interp                   HashLink's virtual machine, before a release
#   sh test/lib/conformance.sh hxcpp-cppia hxcpp-cppia-jit   just those
#   NOBUILD=1 sh test/lib/conformance.sh hxcpp-cppia         run what is already built
#   DCE=full sh test/lib/conformance.sh hxcpp-interp         with full dead code elimination
#   AT_ONCE=4 sh test/lib/conformance.sh                     four programs at the same time
#
# The columns are named in Columns.hx. `-interp` is the tree-walking interpreter on that target; the others
# compile scripts:
#
#   hxcpp-cppia, hxcpp-cppia-jit   one binary, the JIT off and on
#   hl-interp, hl-bytecode         HashLink compiled through C, without and with the bytecode loader
#
# The interpreter runs in HashLink's virtual machine as it does in a program made through C, so that column is
# collected only when it is named, as are those of eval, python, java, lua and php.
#
# Haxe's own tests are asked as well, which haxe-tests.sh fetches for the Haxe in use.
#
# The questions of a column are asked in pieces, each by a program of its own. Every question is asked twice: in a library
# no other script has used, and once more in one that all those before it in its piece have, as in a host with many scripts.
#
# A column is a file of tab separated rows under bin_test/conformance, and one more with `.again` in its name. Nothing
# here compares them: `Table` does, and a supported column that is not there counts as a failure.
#
# Every program is also asked what it takes the variables of the twins for, which goes into a file that ends in `.types`,
# beside what Haxe takes them for in haxe.types. The interpreted columns keep what Haxe itself says to the twins as well, in a
# file that ends in `.haxe`.
#
# **A case can end the process rather than throw.** A run that stops early is resumed past whatever stopped
# it, and that case is recorded as `killed`. A column that does not build or does not start is one row, `-1`,
# which says so.
set -eu

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUT=${OUT:-$ROOT/bin_test/conformance}
NOBUILD=${NOBUILD:-0}
HL=${HLPATH:-/c/hashlink/hashlink-1.16.0-win}

# How long one piece may take, in seconds, before the case it hangs on is given up. That has to be more than a piece needs:
# a case it is at when the time is over counts as one that ended the process.
LIMIT=${LIMIT:-7200}

# How many pieces there are, and how many of them run at the same time.
PIECES=${PIECES:-4}
AT_ONCE=${AT_ONCE:-1}

# `-dce no` on hxcpp is for the compiled columns: cppia resolves host classes by name while it loads. The
# interpreted column is built the same way, so that what the two can reach is the same. `DCE=full` builds it as
# a host that drops what no compiled code calls, and wants the same answers.
# What a process compiled stays loaded, which can be more than the 2 GB that hxcpp's collector takes without
# `HXCPP_GC_BIG_BLOCKS`.
CPP="-D scriptable -D HXCPP_GC_BIG_BLOCKS -dce ${DCE:-no}"

cd "$ROOT"
mkdir -p "$OUT"

# Whether this run has already built the binary hxcpp-cppia and hxcpp-cppia-jit share.
CPPIA_BUILT=0

have() {
	command -v "$1" >/dev/null 2>&1
}

hl_vm() {
	if have hl; then
		echo hl
	else
		echo "$HL/hl.exe"
	fi
}

# Every supported column whose runtime is installed.
present() {
	echo "hxcpp-interp hxcpp-cppia hxcpp-cppia-jit"
	[ -d "$HL" ] && echo "hl-interp hl-bytecode"
	have node && echo "js-interp"
	have neko && echo "neko-interp"
	return 0
}

MODES=${*:-$(present)}

probe() {
	haxe test/lib/host.hxml -main ConformanceProbe "$@"
}

# Builds a column, unless it shares a binary with one already built.
build() {
	[ "$NOBUILD" = "1" ] && return 0

	haxe -cp test/lib --run Results source > "$OUT/$1.source" || return 1

	case "$1" in
		eval-interp) ;;
		hxcpp-interp) probe $CPP -cpp "$OUT/hxcpp-interp" ;;
		hxcpp-cppia|hxcpp-cppia-jit)
			[ "$CPPIA_BUILT" = "1" ] && return 0
			probe $CPP -D hxscript_cppia -cpp "$OUT/hxcpp-cppia" || return 1
			CPPIA_BUILT=1
			;;
		hl-interp) hlc "$1" -D hxscript_no_jit ;;
		hl-bytecode) hlc "$1" ;;
		hlvm-interp) probe -hl "$OUT/$1/probe.hl" ;;
		js-interp) probe -js "$OUT/$1/probe.js" ;;
		neko-interp) probe -neko "$OUT/$1/probe.n" ;;
		python-interp) probe -python "$OUT/$1/probe.py" ;;
		java-interp) probe --jvm "$OUT/$1/probe.jar" ;;
		lua-interp) probe -lua "$OUT/$1/probe.lua" ;;
		php-interp) probe -php "$OUT/$1" ;;
	esac
}

# Generates C for the probe and links it, through the setup a host gets from `-lib hxscript`: one haxe
# command, and the native module compiled into the binary by the macro that wires everything else in.
hlc() {
	dir="$OUT/$1"
	shift
	rm -rf "$dir"

	HLPATH="$HL" probe -D hxscript_hl -D hl-ver=1.16.0 -D no-compilation "$@" -hl "$dir/main.c" || return 1
	[ -f "$dir/main.exe" ] || [ -f "$dir/main" ] || { echo "no binary was linked in $dir" >&2; return 1; }

	# The binary links libhl by path and has to find it again when it runs.
	for lib in libhl.dll libhl.so libhl.dylib; do
		if [ -f "$HL/$lib" ]; then cp "$HL/$lib" "$dir/" || return 1; fi
	done
}

# How a program is started in its directory: $1 the directory, $2 its name. It ends in .exe on Windows only.
binary() {
	if [ -x "$1/$2.exe" ]; then
		echo "./$2.exe"
	else
		echo "./$2"
	fi
}

# The directory a column runs in, which is where its binary looks for what it needs.
where() {
	case "$1" in
		eval-interp) echo "$ROOT" ;;
		hxcpp-cppia-jit) echo "$OUT/hxcpp-cppia" ;;
		*) echo "$OUT/$1" ;;
	esac
}

# The command that runs it there.
runner() {
	case "$1" in
		eval-interp) echo "haxe test/lib/host.hxml -main ConformanceProbe --interp" ;;
		hxcpp-interp|hxcpp-cppia-jit) binary "$(where "$1")" ConformanceProbe ;;
		hxcpp-cppia) echo "$(binary "$(where "$1")" ConformanceProbe) --nojit" ;;
		hl-interp|hl-bytecode) binary "$(where "$1")" main ;;
		hlvm-interp) echo "$(hl_vm) probe.hl" ;;
		js-interp) echo "node probe.js" ;;
		neko-interp) echo "neko probe.n" ;;
		python-interp) echo "python -X utf8 probe.py" ;;
		java-interp) echo "java -jar probe.jar" ;;
		lua-interp) echo "lua probe.lua" ;;
		php-interp) echo "php index.php" ;;
	esac
}

limited() {
	if have timeout; then
		timeout -k 5 "$LIMIT" "$@"
	else
		"$@"
	fi
}

# Leaves the one row of a column that has no answers.
#
#   $1  the column    $2  what it cannot do    $3...  the files that say why
unable() {
	name=$1
	what=$2
	shift 2
	said=$(cat "$@" | tr -d '\r' | grep -v '^ *$' | grep -v Warning | tail -1 | tr '\t' ' ' | cut -c1-200)
	printf -- '-1\t*\tstopped\t-\t%s: %s\t\n' "$what" "$said" > "$OUT/$name.tsv"
	printf '  %s: %s: %s\n' "$name" "$what" "$said" >&2
}

# One column, piece by piece.
#
#   $1  the column    $2  the name its rows are kept under    $3  what the program is told besides, if anything
collect() {
	mode=$1
	into=$2
	told=${3:-}
	dir=$(where "$mode")
	run=$(runner "$mode")
	: > "$OUT/$into.tsv"
	: > "$OUT/$into.log"

	(cd "$dir" && HXS_CONFORMANCE="--rows --to 0 $told" limited $run) > "$OUT/$into.out" 2>> "$OUT/$into.log" || true
	grep '^#list' "$OUT/$into.out" | tr -d '\r' | cut -f2- > "$OUT/$into.list" || true
	total=$(grep '^#done' "$OUT/$into.out" | tail -1 | tr -d '\r' | cut -f2 || true)
	if [ -z "$total" ]; then
		unable "$into" 'does not start' "$OUT/$into.out" "$OUT/$into.log"
		rm -f "$OUT/$into.out"
		return 0
	fi

	rm -f "$OUT/$into."*.piece "$OUT/$into.stopped"
	worker=0
	while [ "$worker" -lt "$AT_ONCE" ]; do
		work "$worker" &
		worker=$((worker + 1))
	done
	wait

	for part in $(seq 0 $((PIECES - 1))); do
		cat "$OUT/$into.$part.piece" >> "$OUT/$into.tsv"
		cat "$OUT/$into.$part.said" >> "$OUT/$into.log"
	done
	[ -f "$OUT/$into.stopped" ] && unable "$into" 'does not start' "$OUT/$into.stopped"
	rm -f "$OUT/$into."*.piece "$OUT/$into."*.said "$OUT/$into."*.out "$OUT/$into.out" "$OUT/$into.stopped"
	printf '%-22s %s rows\n' "$into" "$(wc -l < "$OUT/$into.tsv" | tr -d ' ')" >&2
}

# Every so many pieces of a column, as many as run at the same time, beginning with one of them.
work() {
	part=$1
	while [ "$part" -lt "$PIECES" ]; do
		piece "$part" $((total * part / PIECES)) $((total * (part + 1) / PIECES))
		part=$((part + AT_ONCE))
	done
}

# One piece, resuming past anything that ends the process.
#
#   $1  its number    $2  the question it begins with    $3  the one it stops before
piece() {
	at=$2
	rows="$OUT/$into.$1.piece"
	log="$OUT/$into.$1.said"
	out="$OUT/$into.$1.out"
	: > "$rows"
	: > "$log"

	# **The error stream goes to a file and never to the null device.** An hxcpp program writing to a closed
	# error stream ends there and then, see HXCPP-ISSUES.md. The file also keeps what was said.
	while [ "$at" -lt "$3" ]; do
		(cd "$dir" && HXS_CONFORMANCE="--rows --from $at --to $3 $told" limited $run) > "$out" 2>> "$log" || true

		# A dying runtime prints a complaint of its own, so only whole rows count.
		grep -E '^[0-9]+	' "$out" >> "$rows" || true
		if grep -q '^#done' "$out"; then
			break
		fi

		culprit=$(grep '^#ask' "$out" | tail -1 | tr -d '\r' | cut -f2 || true)
		named=$(grep '^#ask' "$out" | tail -1 | tr -d '\r' | cut -f3 || true)
		if [ -z "$culprit" ]; then
			cat "$out" "$log" > "$OUT/$into.stopped"
			break
		fi

		printf '%s\t%s\tkilled\t-\tended the process\t\n' "$culprit" "$named" >> "$rows"
		at=$((culprit + 1))
		printf '  %s: resuming at %s\n' "$into" "$at" >&2
	done
}

# What the program of one column takes for another type than Haxe does.
inferred() {
	types=../haxe.types
	[ "$1" = eval-interp ] && types=$OUT/haxe.types
	(cd "$(where "$1")" && HXS_CONFORMANCE="--types $types" limited $(runner "$1")) > "$OUT/$1.types" 2>> "$OUT/$1.log" || true
}

# What Haxe itself says to the twins in the program of an interpreted column, which Disputed.hx makes its list of.
witness() {
	case "$1" in
		hxcpp-interp|hl-interp) (cd "$(where "$1")" && HXS_CONFORMANCE=--haxe limited $(runner "$1")) > "$OUT/$1.haxe" 2>> "$OUT/$1.log" || true ;;
	esac
}

for mode in $MODES; do
	if [ -z "$(runner "$mode")" ]; then
		echo "conformance.sh: no column called '$mode'" >&2
		exit 2
	fi
done

if [ "$NOBUILD" != "1" ]; then
	sh "$ROOT/test/lib/haxe-tests.sh" >&2 || echo "conformance.sh: Haxe's own tests could not be fetched and are not asked" >&2
	rm -f "$OUT/haxe.types"
	haxe test/lib/inferred.hxml > "$OUT/haxe.build" 2>&1 || cat "$OUT/haxe.build" >&2
fi

for mode in $MODES; do
	printf '\n=== %s ===\n' "$mode" >&2

	# The old column goes before the build does, so that a build that fails cannot leave one behind.
	rm -f "$OUT/$mode.tsv" "$OUT/$mode.list" "$OUT/$mode.again.tsv" "$OUT/$mode.again.list" "$OUT/$mode.types" "$OUT/$mode.haxe"

	if build "$mode" > "$OUT/$mode.build" 2>&1; then
		collect "$mode" "$mode"
		collect "$mode" "$mode.again" --after-others
		inferred "$mode"
		witness "$mode"
	else
		unable "$mode" 'does not build' "$OUT/$mode.build"
	fi
done

printf '\ncolumns are in %s\n' "$OUT" >&2
