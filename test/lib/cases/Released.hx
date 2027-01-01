package cases;

import Corpus.Check;

/** A type, a value of it as it is written, and what a script puts there out of `Dynamic`. */
private typedef Asked = {
	var name:String;
	var type:String;
	var right:String;
	var other:String;
	var wrong:String;
}

/**
 * Values out of `Dynamic` where a type is declared, or told by what was there first. A number and a truth value become
 * what goes there, everywhere alike, and anything that is nothing of that kind is an error where it is put.
 */
class Released {
	/** The types, each with another value of it, which goes in everywhere, and with something else, which goes in nowhere. */
	static final KINDS:Array<Asked> = [
		{name: 'Int', type: 'Int', right: '1', other: '2', wrong: '"a"'},
		{name: 'Float', type: 'Float', right: '1.5', other: '2.5', wrong: '"a"'},
		{name: 'Bool', type: 'Bool', right: 'true', other: 'false', wrong: '"a"'},
		{name: 'a class', type: 'Other', right: 'new Other()', other: 'new Closer()', wrong: '{n: 1}'},
		{name: 'an interface', type: 'Named', right: 'new Closer()', other: 'new Closer()', wrong: 'new Other()'},
		{name: 'an enum', type: 'Tone', right: 'Ink', other: 'Fade(2)', wrong: '{n: 1}'},
		{name: 'a function', type: 'Int->Int', right: 'function(q:Int):Int return q', other: 'function(q:Int):Int return q + 1', wrong: '{n: 1}'},
		{name: 'a list', type: 'Array<Int>', right: '[1]', other: '[2]', wrong: '{n: 1}'},
		{name: 'a map', type: 'Map<String, Int>', right: '["a" => 1]', other: '["b" => 2]', wrong: '{n: 1}'},
		{name: 'a class of the host', type: 'StringBuf', right: 'new StringBuf()', other: 'new StringBuf()', wrong: '{n: 1}'},
		{name: 'an abstract', type: 'Cents', right: '(1 : Cents)', other: '2', wrong: '"a"'}
	];

	/** Where something is put. `T` is the type and `R` the value of it, both between `%`. */
	static final PLACES:Array<{name:String, body:String}> = [
		{name: 'variable', body: 'var p:%T% = d;'},
		{name: 'variable written again', body: 'var p:%T% = %R%; p = d;'},
		{name: 'variable without a type', body: 'var p = %R%; p = d;'},
		{name: 'variable told later', body: 'var p; p = %R%; p = d;'},
		{name: 'variable that may be null', body: 'var p:Null<%T%> = d;'},
		{name: 'variable of a function around', body: 'var p = %R%; var f = () -> { p = d; }; f();'},
		{name: 'field', body: 'new Has().typed = d;'},
		{name: 'field without a type', body: 'new Has().told = d;'},
		{name: 'field by its name', body: 'new Has().byName(d);'},
		{name: 'static', body: 'Has.all = d;'},
		{name: 'static without a type', body: 'Has.toldAll = d;'},
		{name: 'setter', body: 'new Has().heard = d;'},
		{name: 'structure', body: 'var p:{v:%T%} = {v: d};'},
		{name: 'field of a structure', body: 'var p:{v:%T%} = {v: %R%}; p.v = d;'},
		{name: 'field of a structure without a type', body: 'var p = {v: %R%}; p.v = d;'},
		{name: 'list', body: 'var p:Array<%T%> = [%R%, d];'},
		{name: 'element', body: 'var p:Array<%T%> = [%R%]; p[0] = d;'},
		{name: 'element without a type', body: 'var p = [%R%]; p[0] = d;'},
		{name: 'push', body: 'var p:Array<%T%> = []; p.push(d);'},
		{name: 'push without a type', body: 'var p = [%R%]; p.push(d);'},
		{name: 'insert', body: 'var p:Array<%T%> = [%R%]; p.insert(0, d); p.unshift(d);'},
		{name: 'List', body: 'var p:List<%T%> = new List(); p.add(d);'},
		{name: 'map', body: 'var p:Map<String, %T%> = ["k" => d];'},
		{name: 'element of a map', body: 'var p:Map<String, %T%> = new Map(); p["k"] = d;'},
		{name: 'set', body: 'var p:Map<String, %T%> = new Map(); p.set("k", d);'},
		{name: 'set without a type', body: 'var p = ["k" => %R%]; p.set("k", d);'},
		{name: 'argument', body: 'new Has().takes(d);'},
		{name: 'argument that may be left out', body: 'new Has().may(d);'},
		{name: 'arguments one after the other', body: 'new Has().many(%R%, d);'},
		{name: 'argument of an arrow', body: 'var f = (v:%T%) -> 1; f(d);'},
		{name: 'argument of a constructor', body: 'new Has(d);'},
		{name: 'argument of a value of an enum', body: 'var p = Holding(d);'},
		{name: 'result', body: 'new Has().gives(d);'},
		{name: 'result without a type', body: 'Has.either(false, d);'},
		{name: 'result of an arrow', body: 'var f = function():%T% return d; f();'},
		{name: 'choice', body: 'var p:%T% = d != null ? d : %R%;'},
		{name: 'switch', body: 'var p:%T% = switch (3) { case 3: d; case _: %R%; };'},
		{name: 'block', body: 'var p:%T% = { var z = 1; d; };'},
		{name: 'checked type', body: 'var p = (d : %T%);'},
		{name: 'bare cast', body: 'var p:%T% = cast d;'},
		{name: 'filled in', body: 'var p:Null<%T%> = null; if (d == null) p = %R%; p ??= d;'}
	];

	/** What only looks for a value takes any object. */
	static final SOUGHT:Array<{name:String, body:String}> = [
		{name: 'contains', body: 'var p:Array<%T%> = [%R%]; if (p.contains(d)) throw "found";'},
		{name: 'indexOf', body: 'var p:Array<%T%> = [%R%]; if (p.indexOf(d) != -1) throw "found";'},
		{name: 'lastIndexOf', body: 'var p = [%R%]; if (p.lastIndexOf(d) != -1) throw "found";'},
		{name: 'remove', body: 'var p = [%R%]; if (p.remove(d) || p.length != 1) throw "found";'}
	];

	/** @param check Runs one case. */
	public static function run(check:Check):Void {
		for (kind in KINDS) {
			putting(check, 'right for ${kind.name}', kind, kind.other, '${PLACES.length} places, none refuses it', false);
			putting(check, 'wrong for ${kind.name}', kind, kind.wrong, '${PLACES.length} places, none takes it', true);
		}
		for (kind in KINDS.filter(kind -> kind.type == 'Other' || kind.type == 'Tone' || kind.type == 'Array<Int>' || kind.type == 'StringBuf'))
			asking(check, 'looked for among ${kind.name}', kind, SOUGHT, kind.wrong, '${SOUGHT.length} places, none refuses it', false);

		var values:String = 'static var wholes:Array<Dynamic> = [2.5, true, false, -3.9, 7]; static var truths:Array<Dynamic> = [3, 0, 0.5, true];';
		check('numbers where null may go', 'var r = []; for (d in wholes) { var p:Null<Int> = d; r.push("" + p); } return r.join(" ");', '2 1 0 -3 7', values);
		check('numbers in a map', 'var r = []; for (d in wholes) { var p:Map<String, Int> = ["a" => d]; p["b"] = d; p.set("c", d); var q = ["a" => 9]; q["b"] = d; q.set("c", d); r.push("" + p["a"] + p["b"] + p["c"] + q["b"] + q["c"]); } return r.join(" ");',
			'22222 11111 00000 -3-3-3-3-3 77777', values);
		check('numbers in a structure', 'var r = []; for (d in wholes) { var p:{v:Int} = {v: d}; var q = {v: 9}; q.v = d; r.push("" + p.v + q.v); p.v = d; r.push("" + p.v); } return r.join(" ");',
			'22 2 11 1 00 0 -3-3 -3 77 7', values);
		check('numbers in a List', 'var p:List<Int> = new List(); for (d in wholes) { p.add(d); p.push(d); } return p.join(" ");', '7 -3 0 1 2 2 1 0 -3 7', values);
		check('truth values in lists', 'var p:Array<Bool> = [for (d in truths) d]; var q = [true]; for (d in truths) { p.push(d); q.push(d); } return p.join(" ") + " | " + q.join(" ");',
			'true false false true true false false true | true true false false true', values);
		check('truth values in maps and structures', 'var r = []; for (d in truths) { var p:Map<String, Bool> = ["a" => d]; p["b"] = d; var q = {v: true}; q.v = d; r.push("" + p["a"] + p["b"] + q.v); } return r.join(" ");',
			'truetruetrue falsefalsefalse falsefalsefalse truetruetrue', values);
		check('a whole number of 64 bits', 'var d:Dynamic = haxe.Int64.make(1, 5); var n:Int = d; var f:Float = d; var i:haxe.Int64 = d; return n + " " + f + " " + haxe.Int64.toStr(i);', '5 4294967301 4294967301');
		check('a number beside a truth value', 'var p = 1; var d:Dynamic = true; return "" + (p == d) + (d == p);', 'falsefalse');
		check('a truth value added to a number', 'var p = 7; var d:Dynamic = true; p += d; return "" + p + (7 + d);', '88');
		check('a text where a text goes', 'var r = []; for (d in ([2.5, true, [1, 2]] : Array<Dynamic>)) { var p:String = d; r.push(p + p.length); } return r.join(" ");', '2.53 true4 [1,2]5');
		check('what is said of it', 'var r = []; var d:Dynamic = "a"; try { var p:Int = d; } catch (e:Dynamic) { r.push(Std.string(e)); } d = {n: 1}; try { var p:Other = d; } catch (e:Dynamic) { r.push(Std.string(e)); } '
			+ 'try { var p:Array<Int> = d; } catch (e:Dynamic) { r.push(Std.string(e)); } try { var p:Int->Int = d; } catch (e:Dynamic) { r.push(Std.string(e)); } d = new Other(); try { var p:Tone = d; } catch (e:Dynamic) { r.push(Std.string(e)); } '
			+ 'try { var p:haxe.ds.StringMap<Int> = d; } catch (e:Dynamic) { r.push(Std.string(e)); } return r.join(" | ");',
			'String should be Int | an anonymous object should be world.Other | an anonymous object should be Array | an anonymous object should be a function | world.Other should be world.Tone | world.Other should be haxe.ds.StringMap',
			'', 'class Other { public function new() {} } enum Tone { Ink; }');
	}

	/** Puts something everywhere. */
	static function putting(check:Check, label:String, kind:Asked, given:String, want:String, isWrong:Bool):Void {
		asking(check, label, kind, PLACES, given, want, isWrong);
	}

	/** Asks which of some places do with a value what they must not. */
	static function asking(check:Check, label:String, kind:Asked, places:Array<{name:String, body:String}>, given:String, want:String, isWrong:Bool):Void {
		var members:Array<String> = [
			for (i => place in places) 'static function at$i(d:Dynamic):Void { ${filled(place.body, kind)} }'
		];
		var asks:String = [for (i => place in places) '{name: "${place.name}", put: at$i}'].join(', ');
		var others:String = isWrong ? 'takes' : 'refuses';
		check(label,
			'var d:Dynamic = $given; var places:Array<{name:String, put:Dynamic->Void}> = [$asks]; var told = []; for (place in places) { var isTaken = try { place.put(d); true; } catch (e:Dynamic) false; if (isTaken == $isWrong) told.push(place.name); } return places.length + " places, " + (told.length == 0 ? "none $others it" : told.join(", "));',
			want, members.join('\n'), filled(HELD, kind));
	}

	static function filled(code:String, kind:Asked):String {
		return StringTools.replace(StringTools.replace(code, '%T%', kind.type), '%R%', kind.right);
	}

	/** The types a case is about. */
	static final HELD:String = '
		interface Named { function name():String; }
		class Other { public var n:Int = 1; public function new() {} }
		class Closer extends Other implements Named { public function new() { super(); } public function name():String return "closer"; }
		enum Tone { Ink; Fade(by:Int); }
		abstract Cents(Int) from Int to Int {}
		enum Holds { Holding(v:%T%); }
		class Has {
			public var typed:%T%;
			public var told = %R%;
			public static var all:%T%;
			public static var toldAll = %R%;
			public var heard(default, set):%T%;
			function set_heard(v:%T%):%T% return heard = v;
			public function new(?v:%T%) {}
			public function byName(d:Dynamic):Void { typed = d; told = d; }
			public function takes(v:%T%):Void {}
			public function may(?v:%T%):Void {}
			public function many(...v:%T%):Void {}
			public function gives(d:Dynamic):%T% return d;
			public static function either(isFirst:Bool, d:Dynamic) { if (isFirst) return %R%; return d; }
		}
	';
}
