#!/bin/sh
# Checks that a bridged base whose constructor holds a class as a value still compiles.
#
#   sh test/bridge-class-value.sh
#
# Why this exists. `var cls = Store; cls.created++` types `cls` with the statics of `Store`, which
# `getTypedExpr` names with a path that is the printed type, `Class<Store>`. The rebuilt constructor
# declared it with that path, which nothing declares ("Type not found : Class<Store>"), and
# `Class<Store>` itself has none of the statics.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
. "$HERE/lib/bridged.sh"
WORK="$ROOT/bin_test/bridge-class-value"

rm -rf "$WORK"
mkdir -p "$WORK"

cat > "$WORK/Store.hx" <<'EOF'
class Store {
	public static var created = 0;

	public var id = 0;

	public function new() {
		var cls = Store;
		id = cls.created++;
	}
}
EOF

cat > "$WORK/script.hx" <<'EOF'
class Kept extends Store {
	public function new() {
		super();
	}
}

class Script {
	public static function run() {
		new Kept();
		return new Kept().id + " " + Store.created;
	}
}
EOF

bridged "bridge to a base reading a static through its class as a value" "1 2"
