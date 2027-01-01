#!/bin/sh
# Checks that a bridged base whose constructor loops over an abstract with an inline iterator still compiles.
#
#   sh test/bridge-abstract-loop.sh
#
# Why this exists. The bridge rebuilds its base's constructor from `getTypedExpr`, which prints the
# iterator such a loop calls (OpenFL's `Vector` is an abstract over an interface) as
# `for (x in (cast v).iterator())`. That `cast` has no type, so the rebuilt loop iterated a `Dynamic`
# value, which the compiler rejects.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
. "$HERE/lib/bridged.sh"
WORK="$ROOT/bin_test/bridge-abstract-loop"

rm -rf "$WORK"
mkdir -p "$WORK"

cat > "$WORK/Bag.hx" <<'EOF'
interface IBag<T> {
	function iterator():Iterator<T>;
}

class ArrayBag<T> implements IBag<T> {
	var items:Array<T>;

	public function new(items:Array<T>)
		this.items = items;

	public function iterator():Iterator<T>
		return items.iterator();
}

abstract Bag<T>(IBag<T>) {
	public function new(items:Array<T>)
		this = new ArrayBag(items);

	public inline function iterator():Iterator<T>
		return this.iterator();
}
EOF

cat > "$WORK/Store.hx" <<'EOF'
class Store {
	public var count = 0;

	public static function bag():Bag<Int>
		return new Bag([1, 2]);

	public function new(v:Bag<Int>) {
		for (x in v)
			count += x;
	}
}
EOF

cat > "$WORK/script.hx" <<'EOF'
class Kept extends Store {
	public function new() {
		var more = 10;
		super(Store.bag());
		count += more;
	}
}

class Script {
	public static function run() {
		return new Kept().count;
	}
}
EOF

bridged "bridge to a base looping over an abstract" "13"
