#!/bin/sh
# Builds the portable suite on every target and runs it there.
#
#   sh test/run.sh              every supported target
#   sh test/run.sh cpp js       just those, where the runtime of another one is not installed
#   sh test/run.sh variants     the same suite built other ways: see VARIANTS
#   sh test/run.sh hlvm         on HashLink's virtual machine, before a release
#
# Eval, python, java, lua and php are built and run only when they are named.
#
# `cpp` also builds and runs the suite for compiled scripts, which is reported as `cppia` and, with the JIT off, as
# `cppia-nojit`. So does `hl`, which makes both programs through C and reports the second one as `hl-bytecode`.
#
# What is known to fail is listed in known-failing.txt under `suite-` and the target, by the name of the
# check, or `*` for a target that does not build or start. Exits non-zero on anything else that fails, on a target
# that was asked for and could not be run, and on a listed check that passes. The outcome is kept in bin_test/results.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
BIN="$ROOT/bin_test"
HL=${HLPATH:-/c/hashlink/hashlink-1.16.0-win}
export HXCPP_COMPILE_THREADS="${HXCPP_COMPILE_THREADS:-8}"

ALL="cpp js neko hl"

# What a host may add to its build: full dead code elimination, a build that checks every null, modern js.
VARIANTS="cpp-full cpp-checked js-full js-es6"

TARGETS=${*:-$ALL}
if [ "$TARGETS" = variants ]; then TARGETS=$VARIANTS; fi

cd "$ROOT"
mkdir -p "$BIN"
. "$HERE/lib/known.sh"
SOURCE=$(haxe -cp test/lib --run Results source)

unexpected=0

have() {
	command -v "$1" >/dev/null 2>&1
}

# Builds one suite.
build() {
	case "$1" in
		hl)
			HLPATH="$HL" haxe test/hl/build.hxml || return 1

			for lib in libhl.dll libhl.so libhl.dylib; do
				if [ -f "$HL/$lib" ]; then
					cp "$HL/$lib" "$BIN/hl/common/" || return 1
					cp "$HL/$lib" "$BIN/hl/bytecode/" || return 1
				fi
			done
			;;
		hlvm) haxe test/hl/vm.hxml ;;
		cpp-full) variant "$1" -dce full -cpp "$BIN/$1" ;;
		cpp-checked) variant "$1" -debug -D HXCPP_CHECK_POINTER -cpp "$BIN/$1" ;;
		js-full) variant "$1" -cp test/js -dce full -js "$BIN/js/full.js" ;;
		js-es6) variant "$1" -cp test/js -D js-es=6 -js "$BIN/js/es6.js" ;;
		*) haxe "test/$1/build.hxml" ;;
	esac
}

variant() {
	name=$1
	shift
	haxe test/lib/host.hxml -D hxs_suite="$name" -main AllCommon "$@"
}

# The command that runs a built suite, or nothing where its runtime is not installed.
runner() {
	case "$1" in
		cpp) binary "$BIN/cpp/common/AllCommon" ;;
		cpp-full) binary "$BIN/$1/AllCommon" ;;
		cpp-checked) binary "$BIN/$1/AllCommon-debug" ;;
		cppia) binary "$BIN/cpp/cppia/AllCpp" ;;
		cppia-nojit) echo "env HXSCRIPT_NO_JIT=1 $(binary "$BIN/cpp/cppia/AllCpp")" ;;
		hl) binary "$BIN/hl/common/main" ;;
		hl-bytecode) binary "$BIN/hl/bytecode/main" ;;
		js) have node && echo "node $BIN/js/all.js" ;;
		js-full) have node && echo "node $BIN/js/full.js" ;;
		js-es6) have node && echo "node $BIN/js/es6.js" ;;
		neko) have neko && echo "neko $BIN/neko/all.n" ;;
		python) have python && echo "python -X utf8 $BIN/python/all.py" ;;
		java) have java && echo "java -jar $BIN/java/all.jar" ;;
		lua) have lua && echo "lua $BIN/lua/all.lua" ;;
		php) have php && echo "php $BIN/php/index.php" ;;
		hlvm)
			if have hl; then
				echo "hl $BIN/hl/all.hl"
			elif [ -x "$HL/hl.exe" ]; then
				echo "$HL/hl.exe $BIN/hl/all.hl"
			fi
			;;
	esac
	return 0
}

# hxcpp appends .exe on Windows only.
binary() {
	if [ -x "$1.exe" ]; then echo "$1.exe"; else echo "$1"; fi
}

# Prints how a target did and keeps it: name, passed or failed, how many failures the list names, what was said.
report() {
	printf '%-12s %-12s %s\n' "$1" "$2" "$4"

	case "$2" in
		FAIL) verdict=failed; unexpected=$((unexpected + 1)) ;;
		*) verdict=passed ;;
	esac

	haxe -cp test/lib --run Results write "suite-$1" "$SOURCE" "$verdict" "$3" "$4"
}

# Reads what a suite printed. A run that was cut short has no totals.
judge() {
	line=$(grep -E '^== [0-9]+ passed' "$2" | tail -1 | tr -d '=\r' | sed 's/^ *//; s/ *$//' || true)
	listed=$(printf '%s' "$line" | sed -n 's/.*, \([0-9]*\) known to fail.*/\1/p')

	if [ -z "$line" ]; then
		said=$(grep -v '^ *$' "$2" | tail -1 | tr -d '\r' | cut -c1-120 || true)
		if excused "suite-$1" '*'; then report "$1" known-fail 1 "$said"; else report "$1" FAIL 0 "no totals: $said"; fi
	elif [ "$3" -eq 0 ]; then
		report "$1" ok "${listed:-0}" "$line"
	else
		report "$1" FAIL "${listed:-0}" "$line, see $2"
	fi
}

execute() {
	command=$(runner "$1")

	if [ -z "$command" ]; then
		report "$1" FAIL 0 'was built and not run, its runtime is not installed'
		return 0
	fi

	code=0
	$command > "$BIN/$1.out" 2>&1 || code=$?
	judge "$1" "$BIN/$1.out" "$code"
}

for target in $TARGETS; do
	if [ "$target" = hl ] && [ ! -d "$HL" ]; then
		report hl FAIL 0 'no HashLink at HLPATH'
		continue
	fi

	code=0
	build "$target" > "$BIN/$target.log" 2>&1 || code=$?

	# The eval suite runs while it compiles.
	if [ "$target" = eval ]; then
		judge eval "$BIN/eval.log" "$code"
	elif [ "$code" -ne 0 ]; then
		said=$(grep -v '^ *$' "$BIN/$target.log" | grep -v Warning | tail -1 | tr -d '\r' | cut -c1-120)
		if excused "suite-$target" '*'; then
			report "$target" known-fail 1 "does not build: $said"
		else
			report "$target" FAIL 0 "does not build: $said"
		fi
	else
		execute "$target"
		if [ "$target" = cpp ]; then execute cppia; execute cppia-nojit; fi
		if [ "$target" = hl ]; then execute hl-bytecode; fi
	fi
done

echo
if [ "$unexpected" -eq 0 ]; then
	echo "no unexpected failures"
else
	echo "$unexpected unexpected failure(s); logs in $BIN"
	exit 1
fi
