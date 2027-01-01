#!/bin/sh
# Checks that a compilation server gives the same program every time it is asked for one.
#
#   sh test/warm-server.sh            on port 6117
#   PORT=7000 sh test/warm-server.sh  on another
#
# An editor and `lime -watch` keep one running. It hands macros the types it kept from the build before, and
# those have been through more of the compiler than fresh ones, so a macro that reads a body can be right in
# the first build and wrong in the second. The suite is built for HashLink without a server, then four times by
# the same one: once cold, once with nothing changed, and twice after host classes were written again. All of them
# have to run the same.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
WORK="$ROOT/bin_test/warm"
PORT=${PORT:-6117}

cd "$ROOT"
. "$HERE/lib/known.sh"
. "$HERE/lib/hashlink.sh"
rm -rf "$WORK"
mkdir -p "$WORK/common"
cp test/common/fixtures/*.hx "$WORK/common/"

haxe --wait "$PORT" > "$WORK/server.log" 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT

# The server says nothing when it is ready, so it is asked until it answers.
tries=0
until haxe --connect "$PORT" -version > /dev/null 2>&1; do
	tries=$((tries + 1))
	if [ "$tries" -gt 50 ]; then
		echo "warm-server.sh: no server on port $PORT" >&2
		exit 1
	fi
	sleep 0.2
done

# Builds the suite and leaves what it printed, without the numbers a run makes up.
#
#   $1  a name    $2...  how haxe is called
made() {
	name=$1
	shift

	haxe "$@" test/lib/host.hxml -cp "$WORK/common" -main AllCommon -hl "$WORK/$name.hl" > "$WORK/$name.log" 2>&1 || return 1
	"$(hl_vm)" "$WORK/$name.hl" > "$WORK/$name.out" 2>&1 || true
	grep -E '^ +(ok|FAIL|known) |^==' "$WORK/$name.out" > "$WORK/$name.said"
}

failed=0

same() {
	what=$1
	name=$2
	shift 2

	if ! made "$name" "$@"; then
		said="does not build: $(grep -v Warning "$WORK/$name.log" | grep -v '^ *$' | head -1 | cut -c1-160)"
	elif cmp -s "$WORK/alone.said" "$WORK/$name.said"; then
		said=
	else
		said="answers differently: $(diff "$WORK/alone.said" "$WORK/$name.said" | sed -n 2p | cut -c1-160)"
	fi

	if [ -z "$said" ]; then
		if excused warm-server "$name"; then
			echo "  FAIL  $what: is listed as failing and does not"
			failed=1
		else
			echo "  ok    $what"
		fi
	elif excused warm-server "$name"; then
		echo "  known $what: $said"
	else
		echo "  FAIL  $what: $said"
		failed=1
	fi
}

echo "the same build through a compilation server"
made alone || { echo "  FAIL  it does not build without one, see $WORK/alone.log"; exit 1; }

same "the first time        " cold --connect "$PORT"
same "with nothing changed  " warm --connect "$PORT"

for file in "$WORK"/common/Host*.hx; do printf '\n' >> "$file"; done
same "with the hosts changed" changed --connect "$PORT"

for file in "$WORK"/common/Host[E-S]*.hx; do printf '\n' >> "$file"; done
same "with some of them     " some --connect "$PORT"

[ "$failed" = 0 ] || { echo "== FAILED =="; exit 1; }
echo "== ok =="
