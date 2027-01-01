#!/bin/sh
# Checks that a bridged base whose constructor iterates an optional, non-basic argument still compiles.
#
#   sh test/bridge-default-argument.sh
#
# Why this exists. The bridge rebuilds its base's constructor as `__constructSuper`, and an argument
# with a default value was left untyped there, so that hxcpp does not compile a `Null<Float>` as
# `Dynamic`. A map argument (`?m:IMap<String, Int>`) became `Dynamic` too, and
# `for (k in m.keys())` in the rebuilt body failed with "You can't iterate on a Dynamic value".
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
. "$HERE/lib/bridged.sh"
WORK="$ROOT/bin_test/bridge-default-argument"

rm -rf "$WORK"
mkdir -p "$WORK"

cat > "$WORK/Store.hx" <<'EOF'
class Store {
	public var count = 0;

	public function new(?m:haxe.Constraints.IMap<String, Int>) {
		if (m != null)
			for (k in m.keys())
				count += m.get(k);
	}
}
EOF

cat > "$WORK/script.hx" <<'EOF'
class Kept extends Store {
	public function new(?m:Map<String, Int>) {
		super(m);
	}
}

class Script {
	public static function run() {
		return new Kept(["a" => 2, "b" => 3]).count + " " + new Kept().count;
	}
}
EOF

bridged "bridge to a base iterating an optional map argument" "5 0"
