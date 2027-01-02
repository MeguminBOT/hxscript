#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
#end
#if (macro || eval)
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

/**
 * What Haxe answers to a twin on HashLink where it answers something else on hxcpp.
 *
 * Its platforms are not of one mind about every answer: a value out of `Dynamic` that goes where Haxe only found out the type
 * becomes one of that type on HashLink, and hxcpp often keeps it as it is. A script answers the same on both, the way the
 * types say. So `disputed.txt` holds what HashLink says there, as `<twin>.<function>|<number of the line>|<the line>`, and on
 * hxcpp a script is held against that. Each of these answers has to be Haxe's own on HashLink, and another one than Haxe's
 * own on hxcpp, or nothing in that function can be compared. HashLink's virtual machine is held against its own answers
 * alone, as a few of them are not what C makes of the same program.
 *
 *     haxe -cp test/lib --run Disputed <folder of hl-interp.haxe> <folder of hxcpp-interp.haxe>
 *
 * writes the list anew out of what both columns keep of Haxe's own answers on Linux. What a script answers in another way on
 * HashLink, as `limits.txt` has it, does not go into the list, nor does a function that Haxe itself does not finish on
 * hxcpp, where a whole line of `limits.txt` says so.
 */
class Disputed {
	/** What the answer to a twin begins with that is the one of the list in some lines. */
	public static inline final SETTLED:String = 'as Haxe on HashLink at ';

	static inline final LIST:String = 'test/lib/disputed.txt';

	static inline final LIMITS:String = 'test/lib/limits.txt';

	/** How far apart the same number may be as two platforms print it, as a part of it. */
	static inline final NEAR:Float = 1e-12;

	/** A number as some platform prints it. */
	static inline final NUMBER:String = '-?(?:[0-9]+(?:\\.[0-9]+)?(?:e[-+]?[0-9]+)?|\\binf(?:inity)?\\b|\\bnan\\b)';

	#if !macro
	/** The answers by the function they are of and the number of their line, once one was asked for. */
	static var known:Null<Map<String, Map<Int, String>>> = null;

	/**
	 * @param id A function of a twin, as `Twin.function`.
	 * @return What Haxe says there on HashLink, by the number of the line, or null when its platforms agree.
	 */
	public static function of(id:String):Null<Map<Int, String>> {
		if (known == null) {
			known = [];
			for (line in all().split('\n')) {
				var fields:Array<String> = line.rtrim().split('|');
				if (line == '' || line.charAt(0) == '#' || fields.length < 3)
					continue;
				if (!known.exists(fields[0]))
					known.set(fields[0], []);
				known.get(fields[0]).set(Std.parseInt(fields[1]), fields.slice(2).join('|'));
			}
		}

		return known.get(id);
	}
	#end

	/** @return The list as it was when the program was built. */
	static macro function all():ExprOf<String> {
		Context.addResource('disputed', File.getBytes(LIST));
		Context.registerModuleDependency('Disputed', LIST);
		return macro haxe.Resource.getString('disputed');
	}

	/** @return Whether two answers are the same but for how many digits of a number a platform prints, and how it spells an infinity. */
	public static function isSame(a:String, b:String):Bool {
		var one:EReg = new EReg(NUMBER, 'i');
		var other:EReg = new EReg(NUMBER, 'i');

		while (a != b) {
			if (!one.match(a) || !other.match(b) || one.matchedLeft() != other.matchedLeft() || !isNear(one.matched(0), other.matched(0)))
				return false;
			a = one.matchedRight();
			b = other.matchedRight();
		}

		return true;
	}

	static function isNear(a:String, b:String):Bool {
		var x:Float = valueOf(a.toLowerCase());
		var y:Float = valueOf(b.toLowerCase());
		if (Math.isNaN(x) || Math.isNaN(y))
			return Math.isNaN(x) && Math.isNaN(y);
		return x == y || Math.isFinite(x) && Math.isFinite(y) && Math.abs(x - y) <= NEAR * Math.max(Math.abs(x), Math.abs(y));
	}

	static function valueOf(text:String):Float {
		if (text.startsWith('inf'))
			return Math.POSITIVE_INFINITY;
		if (text.startsWith('-inf'))
			return Math.NEGATIVE_INFINITY;
		return text.endsWith('nan') ? Math.NaN : Std.parseFloat(text);
	}

	#if eval
	public static function main():Void {
		var folders:Array<String> = Sys.args();
		var there:Map<String, Array<String>> = said('${folders[0]}/hl-interp.haxe');
		var here:Map<String, Array<String>> = said('${folders[1]}/hxcpp-interp.haxe');
		var apart:Array<Array<String>> = limitsOf('hl-interp');
		var gone:Array<Array<String>> = limitsOf('hxcpp-interp').filter(fields -> Listing.places(fields[2]).length == 0);
		var out:Array<String> = [];
		var missing:Int = 0;
		var ids:Array<String> = [for (id in there.keys()) id];
		ids.sort(Reflect.compare);

		for (id in ids) {
			var own:Null<Array<String>> = here.get(id);
			if (own == null && Lambda.exists(gone, fields -> Listing.names(fields[1], 'twins/$id')))
				continue;
			if (own == null || own.length != there.get(id).length) {
				Sys.println('$id says ${there.get(id).length} lines on HashLink and ${own == null ? 0 : own.length} on hxcpp');
				missing++;
				continue;
			}

			var left:Array<Int> = [for (fields in apart) if (Listing.names(fields[1], 'twins/$id')) for (at in Listing.places(fields[2])) at];
			for (i => line in there.get(id))
				if (!isSame(line, own[i]) && !left.contains(i + 1))
					out.push('$id|${i + 1}|$line');
		}

		for (id in here.keys())
			if (!there.exists(id)) {
				Sys.println('$id says nothing on HashLink');
				missing++;
			}

		if (missing > 0 || ids.length == 0) {
			Sys.println('$missing functions cannot be compared, and $LIST is left as it is');
			Sys.exit(1);
		}

		var head:Array<String> = [for (line in File.getContent(LIST).split('\n')) if (line.charAt(0) == '#') line];
		File.saveContent(LIST, head.concat(['']).concat(out).join('\n') + '\n');
		Sys.println('${out.length} answers in ${ids.length} functions of twins are others on hxcpp');
	}

	/** @return The lines of `limits.txt` for a column on Linux. */
	static function limitsOf(column:String):Array<Array<String>> {
		return [for (fields in Listing.read(LIMITS)) if (Lambda.exists(fields[0].split(','), one -> one == column || one == '$column@Linux')) fields];
	}

	/** @return What Haxe says to each function of a twin, as `ConformanceProbe` prints it with `--haxe`. */
	static function said(path:String):Map<String, Array<String>> {
		if (!FileSystem.exists(path))
			throw '$path is not there: sh test/lib/conformance.sh makes it';

		var out:Map<String, Array<String>> = [];
		for (line in File.getContent(path).split('\n')) {
			var fields:Array<String> = line.rtrim().split('\t');
			if (fields.length < 3 || fields[0] != '#said')
				continue;
			if (!out.exists(fields[1]))
				out.set(fields[1], []);
			out.get(fields[1]).push(fields.slice(2).join('\t'));
		}
		return out;
	}
	#end
}
