#!/bin/sh
# What scripts are kept from: `hxscript.Config` in every host, and with `-D hxscript_sandbox` also what reaches the
# system. The same program is built twice, so that each of those types is seen to be in reach without it.
#
#   sh test/blocked-types.sh
#
# `BlacklistTest` asks for the ways a script may take to a type, this is about which types there are. As it is a host of
# nothing but the library, Haxe may not warn about anything in it either.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
WORK="$ROOT/bin_test/blocked"
. "$HERE/lib/hashlink.sh"

rm -rf "$WORK"
mkdir -p "$WORK"
cat > "$WORK/Guarded.hx" <<'HX'
import hxscript.Environment;
import hxscript.Module;
import hxscript.types.ScriptedClass;

class Guarded {
	/** Something true that a script finds out through each type. */
	static final USES:Array<{type:String, code:String}> = [
		{type: 'hxscript.Config', code: 'hxscript.Config.typeProxy != null'},
		{type: 'Sys', code: 'Sys.getCwd().length > 0'},
		{type: 'sys.io.File', code: 'sys.io.File.getContent("Guarded.hx").length > 0'},
		{type: 'sys.FileSystem', code: 'sys.FileSystem.exists("Guarded.hx")'},
		{type: 'sys.io.Process', code: 'new sys.io.Process("haxe", ["--version"]).exitCode() == 0'},
		{type: 'sys.net.Socket', code: 'new sys.net.Socket().custom == null'}
	];

	static function main() {
		hxscript.error.Sink.printing = false;

		for (use in USES) {
			var world:Environment = new Environment();
			world.addModule(new Module('class Script {\n\tpublic static function run():Bool return ${use.code};\n}\n', 'Script', [], 'script.hx'));
			world.start();

			var script:ScriptedClass = cast world.resolve('Script');
			var answer:String = try Std.string(Reflect.callMethod(null, script.reflectGetField('run'), [])) catch (e:Dynamic) 'kept away';
			Sys.println('RESULT ${use.type} $answer');
		}
	}
}
HX

failed=0

# Builds and runs the program and compares what it says.
#
#   $1  what it is about    $2  what is wanted for the types of the system    $3...  what haxe is told besides
guarded() {
	what=$1
	other=$2
	shift 2
	wanted="RESULT hxscript.Config kept away"
	for type in Sys sys.io.File sys.FileSystem sys.io.Process sys.net.Socket; do
		wanted="$wanted
RESULT $type $other"
	done

	out=$(cd "$WORK" && on_hashlink Guarded -D hxscript_keep=sys.io.File,sys.FileSystem,sys.io.Process,sys.net.Socket -lib hxscript "$@" 2>&1) || out="$out
ended with an error"
	said=$(printf '%s\n' "$out" | tr -d '\r' | grep '^RESULT\|^ended with' || true)

	if [ "$said" = "$wanted" ]; then
		echo "  ok    $what"
	else
		echo "  FAIL  $what:"
		printf '%s\n' "$out" | tr -d '\r' | grep -v '^ ' | sed 's/^/        /' | head -20
		failed=1
	fi

	if printf '%s\n' "$out" | grep -q 'Warning'; then
		echo "  FAIL  $what gets warnings about the library:"
		printf '%s\n' "$out" | tr -d '\r' | grep 'Warning' | sort -u | sed 's/^/        /' | head -10
		failed=1
	fi
}

guarded 'a host as it is' true
guarded 'a host with -D hxscript_sandbox' 'kept away' -D hxscript_sandbox

if [ "$failed" -eq 0 ]; then echo "== ok =="; else echo "== FAILED =="; exit 1; fi
