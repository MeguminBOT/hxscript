import haxe.Constraints.IMap;
import hxscript.syntax.Expr;
import hxscript.syntax.Parser;
import hxscript.syntax.Printer;
import TestCase.eq;
import TestCase.ok;

/**
 * That `Printer` prints module declarations, and prints them faithfully enough to reparse.
 *
 * The bar is ROUND-TRIP rather than "produces plausible text": what is printed has to read as the same
 * declarations it was printed from, all of them but where they stand, and to print the same again.
 */
class PrinterTest {
	/**
	 * Parses a module and prints every declaration back to source.
	 *
	 * @param src The module source.
	 * @param pack The package the source declares, which the parser checks against.
	 * @return The printed source.
	 */
	static function printModule(src:String, ?pack:Array<String>):String {
		var printer = new Printer();
		var out = new StringBuf();
		for (d in declared(src, pack)) {
			out.add(printer.exprToString({e: EDecl(d), pos: d.pos}));
			out.add('\n');
		}
		return out.toString();
	}

	static function declared(src:String, ?pack:Array<String>):Array<ModuleDecl> {
		var parser = new Parser();
		parser.allowTypes = parser.allowJSON = parser.allowMetadata = true;
		return parser.parseModule(src, 'PrinterTest.hxs', 0, pack ?? []);
	}

	/** @return Everything a piece of a parsed script holds but where it stands, as text. */
	static function told(v:Dynamic):String {
		if (v is Array)
			return '[' + [for (one in (v : Array<Dynamic>)) told(one)].join(', ') + ']';
		if (v is IMap) {
			var map:IMap<Dynamic, Dynamic> = v;
			var keys:Array<Dynamic> = [for (key in map.keys()) key];
			keys.sort(Reflect.compare);
			return '[' + [for (key in keys) told(key) + ' => ' + told(map.get(key))].join(', ') + ']';
		}
		if (Reflect.isEnumValue(v))
			return Type.enumConstructor(v) + told(Type.enumParameters(v));
		if (v is String || !Reflect.isObject(v))
			return Std.string(v);

		var names:Array<String> = [for (name in Reflect.fields(v)) if (!PLACES.contains(name) && Reflect.field(v, name) != null) name];
		names.sort(Reflect.compare);
		return '{' + [for (name in names) name + ': ' + told(Reflect.field(v, name))].join(', ') + '}';
	}

	/** The fields that say where a piece stands. */
	static final PLACES:Array<String> = ['pos', 'site', 'line', 'origin', 'pmin', 'pmax'];

	/**
	 * Asserts that what is printed reads as what it was printed from, and prints the same again.
	 *
	 * @param name What is being checked.
	 * @param src The module source.
	 * @param pack The declared package, if any.
	 */
	static function roundTrips(name:String, src:String, ?pack:Array<String>):Void {
		var once:String = printModule(src, pack);
		eq('$name: reads the same', told(declared(once, pack)), told(declared(src, pack)));
		eq('$name: prints the same', printModule(once, pack), once);
	}

	public static function run():Void {
		trace('-- declarations round-trip --');
		roundTrips('package and imports', "
package pkg.sub;
import haxe.io.Bytes;
import haxe.ds.Vector as Vec;
import sys.io.*;
using StringTools;
", ['pkg', 'sub']);

		roundTrips('typedef', '@:keep private typedef Point = {x:Int, y:Int};\n');

		roundTrips('enum with parameterised constructors', "
enum Shape {
    Circle(r:Float);
    Square(w:Float, h:Float);
    Dot;
}
");

		roundTrips('abstract with underlying, from and to', "
@:forward abstract Meters(Float) from Float to Float {
    public function new(v:Float) this = v;
    public function describe():String return this + 'm';
}
");

		roundTrips('interface', "
interface Named {
    public function label():String;
}
");

		roundTrips('class with statics, properties and override', "
@:keep class Thing extends Base implements Named {
    public static var count:Int = 0;
    public var name(default, set):String = 'x';
    final id:Int = 1;
    public function new() {}
    override public function toString():String return 'Thing';
}
");

		roundTrips('module-level fields', "
var moduleVar:Int = 7;
function moduleFn(a:Int, ?b:String = 'z', ...rest:Int):Void trace(a);
");

		trace('-- the output is source, not a placeholder --');
		var printed:String = printModule('class Thing { public var n:Int = 1; }\n');
		ok('names the declaration', printed.indexOf('class Thing') >= 0);
		ok('keeps the field', printed.indexOf('n : Int = 1') >= 0);
		ok('no leftover stub', printed.indexOf('decl') < 0);

	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
