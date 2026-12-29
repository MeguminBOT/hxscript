#!/bin/sh
# Clones the prepatched hxcpp, puts the commits of .github/fork.bundle on top, and makes it the hxcpp in use.
set -e
bundle=$PWD/.github/fork.bundle
want=$(cat .github/fork.sha)
fork=$RUNNER_TEMP/hxcpp-fork
if command -v cygpath > /dev/null; then fork=$(cygpath -m "$fork"); bundle=$(cygpath -m "$bundle"); fi
git clone -q -c core.autocrlf=false --branch patched-hxscript --single-branch https://github.com/MeguminBOT/hxcpp "$fork"
base=$(git -C "$fork" rev-parse HEAD)
git -C "$fork" fetch -q "$bundle" HEAD
git -C "$fork" merge -q --ff-only FETCH_HEAD
[ "$(git -C "$fork" rev-parse HEAD)" = "$want" ] || { echo "not the commits that are meant"; exit 1; }
git -C "$fork" log --oneline "$base..HEAD"
[ -n "$GITHUB_ENV" ] && { echo "FORK=$fork" >> "$GITHUB_ENV"; echo "BASE=$base" >> "$GITHUB_ENV"; }
haxelib git utest https://github.com/haxe-utest/utest --quiet > /dev/null
haxelib git hx4compat https://github.com/HaxeFoundation/hx4compat --quiet > /dev/null
haxelib dev hxcpp "$fork"
(cd "$fork/tools/run" && haxe compile.hxml)
(cd "$fork/tools/hxcpp" && haxe compile.hxml)
haxelib path hxcpp
