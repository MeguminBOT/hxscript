#!/bin/sh
# Fetches the tests Haxe itself is released with, for the Haxe in use, into bin_test/haxe-tests. The conformance
# columns ask them as well once they are there: see HaxeTests.hx.
#
#   sh test/lib/haxe-tests.sh
set -eu

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUT=$ROOT/bin_test/haxe-tests
VERSION=$(haxe --version | tr -d '\r')

if [ "$(cat "$OUT/version" 2>/dev/null)" = "$VERSION" ]; then
	echo "Haxe's tests for $VERSION are there"
	exit 0
fi

rm -rf "$OUT"
mkdir -p "$OUT"
git clone -q --depth 1 --branch "$VERSION" --filter=blob:none --sparse https://github.com/HaxeFoundation/haxe "$OUT/haxe"
git -C "$OUT/haxe" sparse-checkout set tests/unit/src
cp -r "$OUT/haxe/tests/unit/src" "$OUT/src"
rm -rf "$OUT/haxe"
echo "$VERSION" > "$OUT/version"
echo "Haxe's tests for $VERSION: $(find "$OUT/src" -name '*.hx' | wc -l | tr -d ' ') files"
