#!/bin/sh
# Checks that a bridged base whose constructor switches with an extractor naming a type still compiles.
#
#   sh test/bridge-extractor.sh
#
# Why this exists. The rebuilt constructor lives in another module than its base, so the names the
# body uses are qualified, but a switch's patterns were left as written, extractors included:
# `case (_ == Kinds.BIG => true)` named `Kinds`, imported by the base's module only ("Type not
# found : Kinds"). An extractor's expression is not a pattern. (A constant `Kinds.BIG` declared
# `inline` is still not found: the typed body holds its value, not the type.)
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
. "$HERE/lib/bridged.sh"
WORK="$ROOT/bin_test/bridge-extractor"

rm -rf "$WORK"
mkdir -p "$WORK"
mkdir -p "$WORK/kinds"

cat > "$WORK/kinds/Kinds.hx" <<'EOF'
package kinds;

class Kinds {
	public static var BIG = "big";
}
EOF

cat > "$WORK/Store.hx" <<'EOF'
import kinds.Kinds;

class Store {
	public var label = "";

	public function new(kind:String) {
		switch (kind) {
			case (_ == Kinds.BIG => true):
				label = "B";
			default:
				label = "other";
		}
	}
}
EOF

cat > "$WORK/script.hx" <<'EOF'
class Kept extends Store {
	public function new(start:String) {
		var whole = start + "g";
		super(whole);
	}
}

class Script {
	public static function run() {
		return new Kept("bi").label + " " + new Kept("x").label;
	}
}
EOF

bridged "bridge to a base switching with an extractor" "B other"
