#!/bin/sh
# Builds, and where possible runs, the test suite on every target.
#
#   sh test/run.sh              every target
#   sh test/run.sh cpp js       just those
#
# Exits non-zero only on an UNEXPECTED failure. A target listed in known-failing.txt is reported as
# `known-fail` and does not fail the run, so this can be wired to CI while those two are still open.
#
# Generation is real output rather than `--no-output`, and that is not incidental: the js and lua
# failures this suite was built to catch were generator-stage errors, which `--no-output` never
# reaches. A matrix that skipped generation reported every target green while four of them could not
# build, which is the whole reason for the extra wall time.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
BIN="$ROOT/bin_test"
KNOWN="$HERE/known-failing.txt"

THREADS=${HXCPP_COMPILE_THREADS:-8}
export HXCPP_COMPILE_THREADS="$THREADS"

ALL="eval cpp js java neko python lua php hl"
TARGETS=${*:-$ALL}

mkdir -p "$BIN"

# Whether this suite has a way to EXECUTE what it built for a target. eval and cpp always do; neko,
# python, hl and js do when their interpreter is on PATH, node for js. java, lua and php never do: no
# runner is wired up for them, so installing a JVM would not change this. They are built and left,
# which still catches every compile and generator error, and is the entire failure mode this suite
# exists for.
#
# `hl` runs when the HashLink VM is on PATH. It is worth putting there: the target had nine failures
# and fourteen gaps that only a real run could show, all of them one runtime cast.
#
# `js` used to be generation only, and its first run under node had thirty-one failures nobody had
# seen: abstract wrappers that could not find their implementation, methods called with `this` null,
# `[object Object]` for an abstract's value, and `Array` members a native array lacks.
runs() {
  case "$1" in
    eval|cpp) return 0 ;;
    neko) command -v neko >/dev/null 2>&1 ;;
    python) command -v python >/dev/null 2>&1 ;;
    hl) command -v hl >/dev/null 2>&1 ;;
    js) command -v node >/dev/null 2>&1 ;;
    *) return 1 ;;
  esac
}

# hxcpp appends .exe on Windows only. Prefer the file that was actually linked.
cpp_bin() {
  if [ -x "$1.exe" ]; then
    echo "$1.exe"
  else
    echo "$1"
  fi
}

# The command that runs a built target, empty when there is nothing to run.
runner() {
  case "$1" in
    cpp) cpp_bin "$BIN/cpp/common/AllCommon" ;;
    neko) echo "neko $BIN/neko/all.n" ;;
    python) echo "python $BIN/python/all.py" ;;
    hl) echo "hl $BIN/hl/all.hl" ;;
    js) echo "node $BIN/js/all.js" ;;
    *) echo "" ;;
  esac
}

known() {
  [ -f "$KNOWN" ] || return 1
  grep -q "^$1|" "$KNOWN"
}

unexpected=0
results=""

for t in $TARGETS; do
  if [ ! -f "$HERE/$t/build.hxml" ]; then
    results="$results\n$(printf '%-8s %s' "$t" 'skipped   no build.hxml')"
    continue
  fi

  log="$BIN/$t.log"
  if ! haxe "$HERE/$t/build.hxml" >"$log" 2>&1; then
    first=$(grep -v '^$' "$log" | head -1 | cut -c1-84)
    if known "$t"; then
      results="$results\n$(printf '%-8s %s' "$t" "known-fail  $first")"
    else
      results="$results\n$(printf '%-8s %s' "$t" "FAIL        $first")"
      unexpected=$((unexpected + 1))
    fi
    continue
  fi

  # eval runs during compilation, so the build output already holds its summary.
  if [ "$t" = "eval" ]; then
    line=$(grep -E 'passed, [0-9]+ failed' "$log" | tail -1)
    case "$line" in
      *' 0 failed'*) results="$results\n$(printf '%-8s %s' "$t" "ok          $line")" ;;
      '') results="$results\n$(printf '%-8s %s' "$t" 'FAIL        no summary')"; unexpected=$((unexpected + 1)) ;;
      *) results="$results\n$(printf '%-8s %s' "$t" "FAIL        $line")"; unexpected=$((unexpected + 1)) ;;
    esac
    continue
  fi

  if ! runs "$t"; then
    results="$results\n$(printf '%-8s %s' "$t" 'built       no runtime here, generation only')"
    continue
  fi

  out="$BIN/$t.out"
  if $(runner "$t") >"$out" 2>&1; then
    line=$(grep -E 'passed, [0-9]+ failed' "$out" | tail -1)
    results="$results\n$(printf '%-8s %s' "$t" "ok          ${line:-ran}")"
  else
    line=$(grep -E 'passed, [0-9]+ failed' "$out" | tail -1)
    if known "$t"; then
      results="$results\n$(printf '%-8s %s' "$t" "known-fail  ${line:-non-zero exit}")"
    else
      results="$results\n$(printf '%-8s %s' "$t" "FAIL        ${line:-non-zero exit}")"
      unexpected=$((unexpected + 1))
    fi
  fi
done

# The cppia suite, hxcpp only, and only when cpp was asked for.
case " $TARGETS " in
  *" cpp "*)
    cppia=$(cpp_bin "$BIN/cpp/cppia/AllCpp")
    if [ -x "$cppia" ]; then
      out="$BIN/cppia.out"
      if "$cppia" >"$out" 2>&1; then
        line=$(grep -E 'passed, [0-9]+ failed' "$out" | tail -1)
        results="$results\n$(printf '%-8s %s' 'cppia' "ok          ${line:-ran}")"
      else
        line=$(grep -E 'passed, [0-9]+ failed' "$out" | tail -1)
        results="$results\n$(printf '%-8s %s' 'cppia' "FAIL        ${line:-non-zero exit}")"
        unexpected=$((unexpected + 1))
      fi
    fi
    ;;
esac

printf '%b\n' "$results"
echo ""
if [ "$unexpected" -eq 0 ]; then
  echo "no unexpected failures"
else
  echo "$unexpected unexpected failure(s); logs in $BIN"
fi
exit $([ "$unexpected" -eq 0 ] && echo 0 || echo 1)
