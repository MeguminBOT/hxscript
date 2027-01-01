# Sourced by the checks of a single bridge, each of which is about one thing the constructor of a base does.
#
# A bridge holds that constructor a second time, rebuilt from what Haxe had typed, for a class of a script that calls
# `super` in its own. So a class of a script extends the base here and is made, on HashLink, and Haxe writes the C++ of
# the same program, which hxcpp would compile.
. "$HERE/lib/hashlink.sh"

# Runs one check in $WORK, which holds the base in Store.hx and the script in script.hx.
#
#   $1  what it is about    $2  what `Script.run` has to answer
bridged() {
	cat > "$WORK/Subject.hx" <<'SUBJECT'
import hxscript.Environment;
import hxscript.Module;
import hxscript.types.ScriptedClass;

class Subject {
	static function main() {
		var said:Array<String> = [];
		hxscript.error.Sink.listen(d -> said.push(d.message));

		var world:Environment = new Environment();
		world.addModule(new Module(sys.io.File.getContent("script.hx"), "Script", [], "script.hx"));
		world.start();

		var script:ScriptedClass = cast world.resolve("Script");
		var answer:String = try Std.string(Reflect.callMethod(null, script.reflectGetField("run"), [])) catch (e:Dynamic) 'threw $e';
		Sys.println('RESULT $answer');
		for (line in said)
			Sys.println('REPORT $line');
	}
}
SUBJECT

	echo "$1"
	out=$(cd "$WORK" && on_hashlink Subject -D hxscript_bridge_types=Store -lib hxscript 2>&1) || out="$out
ended with an error"
	said=$(printf '%s\n' "$out" | tr -d '\r' | grep '^RESULT\|^REPORT\|^ended with' || true)

	if [ "$said" != "RESULT $2" ]; then
		echo "  FAIL  a class of a script extends it: ${said:-says nothing}, wanted RESULT $2"
		printf '%s\n' "$out" | grep -v '^ ' | sed 's/^/        /' | head -12
		echo "== FAILED =="
		return 1
	fi
	echo "  ok    a class of a script extends it: $said"

	if ! (cd "$WORK" && haxe -cp . -D hxscript_no_banner -D no-compilation -D hxscript_bridge_types=Store -lib hxscript -main Subject -cpp cpp) > "$WORK/cpp.log" 2>&1; then
		echo "  FAIL  Haxe does not write it for hxcpp"
		grep -v '^ ' "$WORK/cpp.log" | sed 's/^/        /' | head -12
		echo "== FAILED =="
		return 1
	fi
	if ! grep -rqs '__constructSuper' "$WORK/cpp/src"; then
		echo "  FAIL  what Haxe writes for hxcpp holds no rebuilt constructor"
		echo "== FAILED =="
		return 1
	fi
	echo "  ok    Haxe writes it for hxcpp"
	echo "== ok =="
}
