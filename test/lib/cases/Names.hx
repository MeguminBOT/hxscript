package cases;

import Conformance.World;

using StringTools;

/** One way for a name to mean something in a module. */
private typedef Way = {
	/** What it is called, which is also what the name answers when it is this one. */
	var name:String;

	/** How it stands to the others: the higher one has the name, and of two alike the later one. One of 0 Haxe does not see. */
	var rank:Int;

	/** The statement of the module for it. */
	var ?statement:String;

	/** What stands in the module beside its class. */
	var ?beside:String;

	/** What stands in the class. */
	var ?within:String;

	/** What the class extends. */
	var ?base:String;

	/** What stands in the function in front of the name. */
	var ?before:String;

	/** The modules it takes, each with its path in front. */
	var ?others:Array<String>;

	/** The modules in the package of the module or in the one around it, whose name it is given, each with its path in front. */
	var ?near:String->Array<String>;

	/** Ways that Haxe does not take beside it. */
	var ?apart:Array<String>;
}

/**
 * Names: what one stands for when several things have it. Every way for a name to get a meaning is put beside every
 * other one, in both orders where there are two.
 */
class Names {
	/** How many modules at most ask in one world. */
	static inline final MANY:Int = 220;

	/**
	 * Offers every case to a runner.
	 *
	 * @param world What to do with one.
	 * @param whole What to do with one of so many modules that not every mix of compiled and interpreted ones is asked.
	 */
	public static function run(world:World, whole:World):Void {
		pairs(whole, 'a type', types('N', 'world'), 'world.Told.once([N.who(), new N().made, (new N() is N) ? N.who() : "not one", Type.getClassName(Type.getClass(new N())) == Type.getClassName(N) ? N.who() : "another"])');
		pairs(whole, 'a type outside of any package', [
			for (way in types('Rooted', 'world.root'))
				if (way.name != 'pack' && way.name != 'parent') way
		].concat([{name: 'root', rank: 1, others: [type('Rooted', 'root', 'Rooted')]}]), 'Rooted.who()', 'root');
		pairs(whole, 'a value', values(), 'world.Told.of(V)');
		pairs(whole, 'a name in front of a dot', owners(), 'N.who()');
		written(world);
	}

	/** @return A module with a class of a name that answers what it is called. */
	static function type(path:String, answer:String, name:String, ?before:String, head:String = 'class'):String {
		var pack:String = path.indexOf('.') < 0 ? '' : path.substr(0, path.lastIndexOf('.'));
		return '//! $path\npackage $pack;\n\n${before ?? ''}\n${told(answer, name, head)}';
	}

	/** @return A class of a name that answers what it is called. */
	static function told(answer:String, name:String, head:String = 'class'):String {
		return '$head $name { public static function who():String return "$answer"; public var made:String = "$answer"; public function new() {} }\n';
	}

	/** @return The ways for a name to be a type. */
	static function types(name:String, root:String):Array<Way> {
		var many:String = 'class Many {}\n';
		return [
			{name: 'own', rank: 6, beside: told('own', name)},
			{name: 'ownPrivate', rank: 6, beside: told('ownPrivate', name, 'private class')},
			{name: 'ownTypedef', rank: 6, beside: 'typedef $name = $root.t1.Real;', others: [type('$root.t1.Real', 'ownTypedef', 'Real')]},
			{name: 'explicit', rank: 5, statement: 'import $root.t2.$name;', others: [type('$root.t2.$name', 'explicit', name)]},
			{name: 'explicitSub', rank: 5, statement: 'import $root.t3.Many.$name;', others: [type('$root.t3.Many', 'explicitSub', name, many)]},
			{name: 'module', rank: 5, statement: 'import $root.t4.Many;', others: [type('$root.t4.Many', 'module', name, many)]},
			{name: 'alias', rank: 5, statement: 'import $root.t5.Other as $name;', others: [type('$root.t5.Other', 'alias', 'Other')]},
			{name: 'aliasIn', rank: 5, statement: 'import $root.t6.Other in $name;', others: [type('$root.t6.Other', 'aliasIn', 'Other')]},
			{name: 'typedef', rank: 5, statement: 'import $root.t7.Many;', others: ['//! $root.t7.Many\npackage $root.t7;\n\ntypedef $name = $root.t7.Real;\n$many', type('$root.t7.Real', 'typedef', 'Real')]},
			{name: 'typedefMain', rank: 5, statement: 'import $root.t8.$name;', others: ['//! $root.t8.$name\npackage $root.t8;\n\ntypedef $name = $root.t8.Real;\n', type('$root.t8.Real', 'typedefMain', 'Real')]},
			{name: 'using', rank: 5, statement: 'using $root.t9.$name;', others: [type('$root.t9.$name', 'using', name)]},
			{name: 'usingModule', rank: 5, statement: 'using $root.t10.Many;', others: [type('$root.t10.Many', 'usingModule', name, many)]},
			{name: 'wild', rank: 4, statement: 'import $root.t11.*;', others: [type('$root.t11.$name', 'wild', name)]},
			{name: 'pack', rank: 3, near: pack -> [type('$pack.inner.$name', 'pack', name)], apart: ['own', 'ownTypedef']},
			{name: 'parent', rank: 2, near: pack -> [type('$pack.$name', 'parent', name)]},
			{name: 'secret', rank: 0, statement: 'import $root.t12.Many;', others: [type('$root.t12.Many', 'secret', name, many, 'private class')]},
			{name: 'usingSecret', rank: 0, statement: 'using $root.t13.Many;', others: [type('$root.t13.Many', 'usingSecret', name, many, 'private class')]},
			{name: 'wildSub', rank: 0, statement: 'import $root.t14.*;', others: [type('$root.t14.Many', 'wildSub', name, many)]},
			{name: 'side', rank: 0, near: pack -> [type('$pack.inner.Many', 'side', name, many)], apart: ['own', 'ownTypedef', 'pack']},
			{name: 'sideSecret', rank: 0, near: pack -> [type('$pack.inner.Few', 'sideSecret', name, 'class Few {}\n', 'private class')]}
		];
	}

	/** @return A module with something in it. */
	static function module(path:String, inside:String):String {
		return '//! $path\npackage ${path.substr(0, path.lastIndexOf('.'))};\n\n$inside\n';
	}

	/** @return The ways for a name to be a value. */
	static function values():Array<Way> {
		var many:String = 'class Many {}\n';
		var util:String->String = name -> 'class Util { public static var V:String = "$name"; }';
		var constants:(String, String) -> String = (called, name) -> 'enum abstract $called(String) { var V = "$name"; }';
		var hiddenApart:Array<String> = ['constructor', 'constructors', 'staticOf', 'statics', 'fields', 'fieldOf', 'classType', 'aliasStatic', 'abstractAll', 'abstractOf',
			'aliasConstructor', 'aliasConstant', 'typedefOf', 'typedefClass', 'typedefAll', 'abstractStatic', 'abstractAllStatic', 'subOf', 'subAll', 'subConstant'];

		return [
			{name: 'local', rank: 7, before: 'var V:String = "local";'},
			{name: 'ownStatic', rank: 6, within: 'static var V:String = "ownStatic";'},
			{name: 'ownField', rank: 6, within: 'var V:String = "ownField";', apart: ['ownStatic']},
			{name: 'baseField', rank: 6, base: 'world.v1.Base', others: [module('world.v1.Base', 'class Base { var V:String = "baseField"; public function new() {} }')], apart: ['ownField', 'ownStatic']},
			{name: 'moduleField', rank: 5, beside: 'var V:String = "moduleField";'},
			{name: 'ownEnum', rank: 4, beside: 'enum OwnEnum { V; Other; }'},
			{name: 'ownSecret', rank: 4, beside: 'private enum OwnSecret { V; Another; }'},
			{name: 'ownConstant', rank: 4, beside: constants('OwnConstant', 'ownConstant')},
			{name: 'ownTypedef', rank: 4, beside: 'typedef Owned = world.v2.OwnTypedef;', others: [module('world.v2.OwnTypedef', 'enum OwnTypedef { V; Other; }')]},
			{name: 'enumType', rank: 3, statement: 'import world.v3.EnumType;', others: [module('world.v3.EnumType', 'enum EnumType { V; Other; }')]},
			{name: 'enumModule', rank: 3, statement: 'import world.v4.Many;', others: [module('world.v4.Many', '${many}enum EnumModule { V; Other; }')]},
			{name: 'enumAlias', rank: 3, statement: 'import world.v5.EnumAlias as Renamed;', others: [module('world.v5.EnumAlias', 'enum EnumAlias { V; Other; }')]},
			{name: 'enumUsing', rank: 3, statement: 'using world.v6.Many;', others: [module('world.v6.Many', '${many}enum EnumUsing { V; Other; }')]},
			{name: 'enumSub', rank: 3, statement: 'import world.v7.Many.EnumSub;', others: [module('world.v7.Many', '${many}enum EnumSub { V; Other; }')]},
			{name: 'typedefEnum', rank: 3, statement: 'import world.v8.Many;', others: [module('world.v8.Many', '${many}typedef Named = world.v8.TypedefEnum;'), module('world.v8.TypedefEnum', 'enum TypedefEnum { V; Other; }')]},
			{name: 'constants', rank: 3, statement: 'import world.v9.Constants;', others: [module('world.v9.Constants', constants('Constants', 'constants'))]},
			{name: 'constructor', rank: 2, statement: 'import world.v10.Constructor.V;', others: [module('world.v10.Constructor', 'enum Constructor { V; Other; }')]},
			{name: 'constructors', rank: 2, statement: 'import world.v11.Constructors.*;', others: [module('world.v11.Constructors', 'enum Constructors { V; Other; }')]},
			{name: 'staticOf', rank: 2, statement: 'import world.v12.Util.V;', others: [module('world.v12.Util', util('staticOf'))]},
			{name: 'statics', rank: 2, statement: 'import world.v13.Util.*;', others: [module('world.v13.Util', util('statics'))]},
			{name: 'fields', rank: 2, statement: 'import world.v14.Many;', others: [module('world.v14.Many', '${many}var V:String = "fields";')]},
			{name: 'fieldOf', rank: 2, statement: 'import world.v15.Many.V;', others: [module('world.v15.Many', '${many}var V:String = "fieldOf";')]},
			{name: 'aliasStatic', rank: 2, statement: 'import world.v16.Util.other as V;', others: [module('world.v16.Util', 'class Util { public static var other:String = "aliasStatic"; }')]},
			{name: 'aliasConstructor', rank: 2, statement: 'import world.v17.AliasConstructor.Else as V;', others: [module('world.v17.AliasConstructor', 'enum AliasConstructor { Else; Other; }')]},
			{name: 'aliasConstant', rank: 2, statement: 'import world.v18.Kind.Else as V;', others: [module('world.v18.Kind', 'enum abstract Kind(String) { var Else = "aliasConstant"; }')]},
			{name: 'abstractOf', rank: 2, statement: 'import world.v19.Kind.V;', others: [module('world.v19.Kind', constants('Kind', 'abstractOf'))]},
			{name: 'abstractAll', rank: 2, statement: 'import world.v20.Kind.*;', others: [module('world.v20.Kind', constants('Kind', 'abstractAll'))]},
			{name: 'abstractStatic', rank: 2, statement: 'import world.v21.Kind.V;', others: [module('world.v21.Kind', 'abstract Kind(Int) { public static var V:String = "abstractStatic"; }')]},
			{name: 'abstractAllStatic', rank: 2, statement: 'import world.v22.Kind.*;', others: [module('world.v22.Kind', 'abstract Kind(Int) { public static var V:String = "abstractAllStatic"; }')]},
			{name: 'typedefOf', rank: 2, statement: 'import world.v23.Named.V;', others: [module('world.v23.Named', 'typedef Named = world.v23.TypedefOf;'), module('world.v23.TypedefOf', 'enum TypedefOf { V; Other; }')]},
			{name: 'typedefClass', rank: 2, statement: 'import world.v24.Named.V;', others: [module('world.v24.Named', 'typedef Named = world.v24.Util;'), module('world.v24.Util', util('typedefClass'))]},
			{name: 'typedefAll', rank: 2, statement: 'import world.v25.Named.*;', others: [module('world.v25.Named', 'typedef Named = world.v25.Util;'), module('world.v25.Util', util('typedefAll'))]},
			{name: 'subOf', rank: 2, statement: 'import world.v26.Many.Util.V;', others: [module('world.v26.Many', many + util('subOf'))]},
			{name: 'subAll', rank: 2, statement: 'import world.v27.Many.Util.*;', others: [module('world.v27.Many', many + util('subAll'))]},
			{name: 'subConstant', rank: 2, statement: 'import world.v28.Many.Kind.V;', others: [module('world.v28.Many', many + constants('Kind', 'subConstant'))]},
			{name: 'classType', rank: 1, statement: 'import world.v29.V;', others: [module('world.v29.V', 'class V {}')]},
			{name: 'baseStatic', rank: 0, base: 'world.v30.Base', others: [module('world.v30.Base', 'class Base { public static var V:String = "baseStatic"; public function new() {} }')], apart: ['baseField']},
			{name: 'enumSecret', rank: 0, statement: 'import world.v31.Many;', others: [module('world.v31.Many', '${many}private enum EnumSecret { V; Other; }')]},
			{name: 'wildEnum', rank: 0, statement: 'import world.v32.*;', others: [module('world.v32.WildEnum', 'enum WildEnum { V; Other; }')]},
			{name: 'wildFields', rank: 0, statement: 'import world.v33.Many.*;', others: [module('world.v33.Many', '${many}var V:String = "wildFields";')]},
			{name: 'fieldSecret', rank: 0, statement: 'import world.v34.Many;', others: [module('world.v34.Many', '${many}private var V:String = "fieldSecret";')]},
			{name: 'staticsSecret', rank: 0, statement: 'import world.v35.Util.*;', others: [module('world.v35.Util', 'class Util { static var V:String = "staticsSecret"; }')], apart: hiddenApart},
			{name: 'packEnum', rank: 0, near: pack -> [module('$pack.inner.PackEnum', 'enum PackEnum { V; Other; }')]}
		];
	}

	/** @return The ways for a name in front of a dot to be something that has a `who`. */
	static function owners():Array<Way> {
		var held:String->String = name -> '{who: () -> "$name"}';
		var kind:(String, String) -> String = (called, name) -> 'enum abstract $called(String) { var N = "$name"; public function who():String return this; }';

		return [
			{name: 'local', rank: 8, before: 'var N = ${held('local')};'},
			{name: 'ownStatic', rank: 7, within: 'static var N = ${held('ownStatic')};'},
			{name: 'ownField', rank: 7, within: 'var N = ${held('ownField')};', apart: ['ownStatic']},
			{name: 'moduleField', rank: 6, beside: 'var N = ${held('moduleField')};', apart: ['ownType']},
			{name: 'ownConstant', rank: 5, beside: kind('OwnConstant', 'ownConstant')},
			{name: 'constants', rank: 4, statement: 'import world.d1.Constants;', others: [module('world.d1.Constants', kind('Constants', 'constants'))]},
			{name: 'extended', rank: 4, statement: 'import world.d2.State;\nusing world.d2.Tools;', others: [module('world.d2.State', 'enum State { N; Other; }'), module('world.d2.Tools', 'class Tools { public static function who(state:world.d2.State):String return "extended"; }')]},
			{name: 'staticOf', rank: 3, statement: 'import world.d3.Util.N;', others: [module('world.d3.Util', 'class Util { public static var N = ${held('staticOf')}; }')]},
			{name: 'statics', rank: 3, statement: 'import world.d4.Util.*;', others: [module('world.d4.Util', 'class Util { public static var N = ${held('statics')}; }')]},
			{name: 'fields', rank: 3, statement: 'import world.d5.Many;', others: [module('world.d5.Many', 'class Many {}\nvar N = ${held('fields')};')]},
			{name: 'ownType', rank: 2, beside: told('ownType', 'N')},
			{name: 'type', rank: 1, statement: 'import world.d6.N;', others: [type('world.d6.N', 'type', 'N')]}
		];
	}

	/**
	 * Puts every way beside every other one, each pair in a module of its own.
	 *
	 * @param world What to do with a world.
	 * @param label What the worlds are called.
	 * @param ways The ways.
	 * @param asked What each module is asked.
	 * @param only The way that one of each pair has to be, if any.
	 */
	static function pairs(world:World, label:String, ways:Array<Way>, asked:String, ?only:String):Void {
		var modules:Map<String, Bool> = [];
		var sources:Array<String> = [];
		var calls:Array<String> = [];
		var number:Int = 0;

		function add(source:String):Void {
			if (modules.exists(source))
				return;
			modules.set(source, true);
			sources.push(source);
		}

		function finish():Void {
			if (calls.length == 0)
				return;
			add(module('world.Told', TOLD));
			add(module('world.Main', 'class Main {\n\tpublic static function answer():Dynamic {\n\t\tvar wrong:Array<String> = [];\n${calls.join('')}\t\treturn wrong.length == 0 ? "right" : wrong.join(", ");\n\t}\n}'));
			world('$label ${++number}', sources, 'right');
			modules = [];
			sources = [];
			calls = [];
		}

		function pair(first:Way, second:Way):Void {
			var pack:String = 'world.p${calls.length}';
			for (way in [first, second])
				for (source in (way.others ?? []).concat(way.near == null ? [] : way.near(pack)))
					add(source);

			var parts:(Way->Null<String>) -> String = of -> [for (way in [first, second]) of(way) ?? ''].join('\n');
			var base:Null<String> = first.base ?? second.base;
			add(module('$pack.inner.Asked', '${parts(way -> way.statement)}\n\n${parts(way -> way.beside)}\n\nclass Asked ${base == null ? '' : 'extends $base'} {\n'
				+ '${parts(way -> way.within)}\n${base == null ? 'public function new() {}' : ''}\n'
				+ '\tpublic function ask():String {\n${parts(way -> way.before)}\n\t\treturn $asked;\n\t}\n}'));

			var want:String = (first.rank > second.rank ? first : second).name;
			calls.push('\t\tworld.Told.compare(wrong, new $pack.inner.Asked().ask(), "$want", "${first.name} then ${second.name}");\n');
			if (calls.length == MANY)
				finish();
		}

		for (i => first in ways)
			for (second in ways.slice(i + 1)) {
				if (only != null && first.name != only && second.name != only || first.rank == 0 && second.rank == 0 || first.rank == second.rank && isDeclared(first) && isDeclared(second))
					continue;
				if ((first.apart ?? []).contains(second.name) || (second.apart ?? []).contains(first.name))
					continue;

				pair(first, second);
				if (first.statement != null && second.statement != null || first.beside != null && second.beside != null)
					pair(second, first);
			}
		finish();
	}

	/** @return Whether a way declares a type of the name in the module itself, which can be done once. */
	static function isDeclared(way:Way):Bool {
		return way.rank == 6 && way.beside != null;
	}

	/** What the modules use to tell what a name stands for. */
	static final TOLD:String = 'class Told {
	public static function of(value:Dynamic):String {
		if (value is String)
			return value;
		if (!Reflect.isEnumValue(value))
			return "classType";
		var name:String = Type.getEnumName(Type.getEnum(value)).split(".").pop();
		return name.charAt(0).toLowerCase() + name.substr(1);
	}

	public static function once(answers:Array<String>):String {
		for (answer in answers)
			if (answer != answers[0])
				return answers.join(" and ");
		return answers[0];
	}

	public static function compare(wrong:Array<String>, answer:String, want:String, what:String):Void {
		if (answer != want)
			wrong.push(what + " is " + answer);
	}
}';

	/** Offers the cases that are written out. */
	static function written(world:World):Void {
		world('a constant in front of a dot with a type of its name', [
			'package world.d1;
				class N { public static function who():String return "type"; }',
			'package world.d2;
				enum abstract Kind(String) { var N = "constant"; public function who():String return this + "!"; }',
			'package world.p.inner;
				import world.d1.N;
				import world.d2.Kind;
				class Main {
					public static function answer():Dynamic {
						return N.who();
					}
				}'
		], 'constant!');
		world('a constructor with an extension in front of a dot', [
			'package world.d1;
				class N { public static function who():String return "type"; }',
			'package world.d2;
				enum State { N; Other(n:Int); }',
			'package world.d3;
				class Tools { public static function who(s:world.d2.State):String return "constructor " + Std.string(s); }',
			'package world.p.inner;
				import world.d1.N;
				import world.d2.State;
				using world.d3.Tools;
				class Main {
					public static function answer():Dynamic {
						return N.who();
					}
				}'
		], 'constructor N');
		world('a constant of the module in front of a dot', [
			'package world.d1;
				class N { public static function who():String return "type"; }',
			'//! world.p.inner.Main
				package world.p.inner;
				import world.d1.N;
				enum abstract Kind(String) { var N = "own"; public function who():String return this + "!"; }
				class Main {
					public static function answer():Dynamic {
						return N.who();
					}
				}'
		], 'own!');
		world('a property of a constant with a static of the type', [
			'package world.d1;
				class N { public static var length:Int = 77; }',
			'//! world.p.inner.Main
				package world.p.inner;
				import world.d1.N;
				enum abstract Kind(String) to String { var N = "own"; public var length(get, never):Int; function get_length():Int return this.length; }
				class Main {
					public static function answer():Dynamic {
						return \'$${N.length} $${(N : String).length}\';
					}
				}'
		], '3 3');
		world('a static called like the type of the module', [
			'package world.p.inner;
				class Main {
					static var Config:Config = new Config();
					public static function answer():Dynamic {
						return Config.name + Main.Config.name;
					}
				}
				class Config { public var name:String = "conf"; public static var other:String = "static"; public function new() {} }'
		], 'confconf');
		world('a static called like an imported type', [
			'package world.d1;
				class Config { public var name:String = "conf"; public static var other:String = "static"; public function new() {} }',
			'package world.p.inner;
				import world.d1.Config;
				class Main {
					static var Config:Config = new Config();
					var Other:Config = new Config();
					public function new() {}
					public function ask() return Other.name;
					public static function answer():Dynamic {
						var made = new Config();
						made.name = "made";
						return Config.name + Main.Config.name + made.name + new Main().ask() + (made is Config);
					}
				}'
		], 'confconfmadeconftrue');
		world('a method of a constant as a value', [
			'package world.d1;
				class N { public static function who():String return "type"; }',
			'package world.d2;
				enum abstract Kind(String) { var N = "constant"; public function who():String return this + "!"; }',
			'package world.p.inner;
				import world.d1.N;
				import world.d2.Kind;
				class Main {
					public static function answer():Dynamic {
						var f = N.who;
						return f() + world.d1.N.who() + (N == Kind.N);
					}
				}'
		], 'constant!typetrue');
		world('a constructor in front of what only the type has', [
			'package world.d1;
				class N { public static function who():String return "type"; public static var at:Int = 3; }',
			'package world.d2;
				enum State { N; Other(n:Int); }',
			'package world.p.inner;
				import world.d1.N;
				import world.d2.State;
				class Main {
					public static function answer():Dynamic {
						var s:State = N;
						return \'$$s $${N.who()} $${N.at}\';
					}
				}'
		], 'N type 3');
		world('using a module with a private class', [
			'package world.d1;
				class Tools { public static function plain(s:String):String return "plain " + s; }
				private class Hidden { public static function secret(s:String):String return "secret " + s; public static function plain(s:String):String return "hidden " + s; }',
			'package world.p.inner;
				using world.d1.Tools;
				class Main {
					public static function answer():Dynamic {
						return "a".plain();
					}
				}'
		], 'plain a');
		world('a static called like a type of the package', [
			'package world.p.inner;
				class Config { public var name:String = "conf"; public static var other:String = "static"; public function new() {} }',
			'package world.p.inner;
				class Main {
					static var Config:Config = new Config();
					static function make():Config return new Config();
					public static function answer():Dynamic {
						return Config.name + make().name + (make() is Config) + Std.isOfType(make(), world.p.inner.Config) + world.p.inner.Config.other;
					}
				}'
		], 'confconftruetruestatic');
		world('a local called like its type', [
			'package world.p.inner;
				class Config { public var name:String = "conf"; public static var other:String = "static"; public function new() {} }',
			'package world.p.inner;
				class Main {
					public static function answer():Dynamic {
						var Config = new Config();
						Config.name += "!";
						var again:Config = new Config();
						return Config.name + again.name + (again is Config) + (Config is Config);
					}
				}'
		], 'conf!conftruetrue');
		world('a constructor called like a class', [
			'package world.d1;
				enum State { Idle; Busy(n:Int); }',
			'package world.d2;
				class Idle { public static var x:Int = 5; public function new() {} }',
			'package world.p.inner;
				import world.d1.State;
				import world.d2.Idle;
				class Main {
					static function name(s:State):String return switch (s) { case Idle: "idle"; case Busy(n): "busy" + n; }
					static function name2(s:State):String return switch (s) { case State.Idle: "idle"; case State.Busy(n): "busy" + n; }
					public static function answer():Dynamic {
						var made:Idle = new Idle();
						return name(Idle) + name(Busy(2)) + name2(Idle) + name2(State.Busy(3)) + (made is Idle) + world.d2.Idle.x + Type.getClassName(Type.getClass(made)).split(".").pop();
					}
				}'
		], 'idlebusy2idlebusy3true5Idle');
		world('a constant called like a class beside it', [
			'//! world.d1.Colors
				package world.d1;
				enum abstract Color(Int) to Int { var Red = 1; var Green = 2; }
				class Red { public static var x:Int = 5; public function new() {} }',
			'package world.p.inner;
				import world.d1.Colors;
				class Main {
					static function name(c:Color):String return switch (c) { case Red: "red"; case Green: "green"; }
					public static function answer():Dynamic {
						var c:Color = Red;
						var made = new Red();
						return name(c) + name(Green) + (c : Int) + (made is Red) + (Red : Int);
					}
				}'
		], 'redgreen1true1');
		world('a private class its module is named after', [
			'package world.d1;
				private class Kept { public static function who():String return "kept"; }
				class Open { public static function who():String return Kept.who() + " by open"; }',
			'package world.p.inner;
				import world.d1.Kept;
				class Main {
					public static function answer():Dynamic {
						return Open.who();
					}
				}'
		], 'kept by open');
		world('access to a class with a private one of its name around', [
			'package world.d1;
				class Box { private static var secret:String = "s"; private var own:Int = 4; public function new() {} }',
			'package world.d2;
				class Other {}
				private class Box { public static var secret:String = "t"; }',
			'package world.p.inner;
				import world.d2.Other;
				import world.d1.Box;
				@:access(world.d1.Box)
				class Main {
					public static function answer():Dynamic {
						return Box.secret + new Box().own;
					}
				}'
		], 's4');
		world('private classes behind an interface', [
			'//! world.d1.Shapes
				package world.d1;
				interface Shape { function area():Float; }
				private class Square implements Shape { var side:Float; public function new(side:Float) this.side = side; public function area():Float return side * side; }
				private class Circle implements Shape { public function new() {} public function area():Float return 3; }
				class Shapes { public static function square(n:Float):Shape return new Square(n); public static function circle():Shape return new Circle(); }',
			'//! world.p.inner.Main
				package world.p.inner;
				import world.d1.Shapes;
				class Square { public static function who():String return "mine"; }
				class Main {
					public static function answer():Dynamic {
						return Shapes.square(3).area() + Square.who() + Shapes.circle().area() + Type.getClassName(Type.getClass(Shapes.square(1))).split(".").slice(2).join(".");
					}
				}'
		], '9mine3_Shapes.Square');
		world('a private class called like another one that extends the same', [
			'package world.d1;
				class Base { public static var made:Int = 1; public var kind:String; public function new() kind = "base"; public function who():String return kind; }
				private class Extra extends Base { public function new() { super(); kind = "extra"; } }
				class Maker { public static function make():Base return new Extra(); }',
			'package world.d2;
				import world.d1.Base;
				class Extra extends Base { public function new() { super(); kind = "outer"; } }',
			'package world.p.inner;
				import world.d1.Base;
				import world.d2.Extra;
				class Main {
					public static function answer():Dynamic {
						return Maker.make().who() + new Extra().who() + (Maker.make() is Extra) + (new Extra() is Extra);
					}
				}'
		], 'extraouterfalsetrue');
		world('statics of two classes at once', [
			'package world.d1;
				class Vars { public static var list:Array<Int> = [1, 2]; public static function add(n:Float):String return "vars" + n; public static var count(default, set):Int = 0; static function set_count(n:Int):Int return count = n * 2; }',
			'package world.d2;
				class Util { public static var list:Array<Int> = [5]; public static var count:Int = 7; public static function add(n:Int):String return "util" + n; }',
			'package world.p.inner;
				import world.d2.Util.*;
				import world.d1.Vars.*;
				class Main {
					public static function answer():Dynamic {
						count = 4;
						list.push(9);
						count += 1;
						return \'$$count $${list.length} $${add(2)} $${world.d2.Util.count} $${world.d1.Vars.count}\';
					}
				}'
		], '18 3 vars2 7 18');
		world('a static imported by name with a class of its name', [
			'package world.d1;
				class Count { public static var n:Int = 70; public static function up(by:Int):Int return by; }',
			'package world.d2;
				class Holder { public static var Count:Tally = new Tally(); }
				class Tally { public var n:Int = 1; public function new() {} public function up(by:Float):Float { n += Std.int(by * 2); return by * 2; } }',
			'package world.p.inner;
				import world.d2.Holder.Count;
				import world.d1.Count;
				class Main {
					public static function answer():Dynamic {
						Count.n = 3;
						Count.n += 2;
						Count.n++;
						var up = Count.up;
						return \'$${Count.up(1.5)} $${Count.n} $${up(2)} $${Count.n} $${world.d1.Count.n}\';
					}
				}'
		], '3 9 4 13 70');
		world('private types called like public ones', [
			'//! world.p.Many
				package world.p;
				interface I1 {}
				interface I2 extends I1 {}
				class Many implements I2 { public function new() {} public function name():String return "many"; }',
			'//! world.p.Other
				package world.p;
				private interface I1 { function foo():String; }
				private interface I2 extends I1 { function bar():String; }
				private class Many implements I2 { public function new() {} public function foo():String return "foo"; public function bar():String return "bar"; }
				class Other {
					public static function ask():String {
						var c = new Many();
						var a:I1 = c;
						var b:I2 = c;
						return a.foo() + b.bar() + (a == b) + " " + Type.getClassName(Type.getClass(c));
					}
				}',
			'package world;
				import world.p.Many;
				import world.p.Other;
				class Main {
					public static function answer():Dynamic {
						var m = new Many();
						return Other.ask() + " " + m.name() + " " + Type.getClassName(Type.getClass(m));
					}
				}'
		], 'foobartrue world.p._Other.Many many world.p.Many');
		world('private classes of two modules called alike', [
			'//! world.p.One
				package world.p;
				private class Kept { public function new() {} public function n():Int return 1; public static var s:Int = 10; }
				class One { public static function ask():Int return new Kept().n() + Kept.s++; }',
			'//! world.p.Two
				package world.p;
				private class Kept { public function new() {} public function n():Int return 2; public static var s:Int = 20; }
				class Two { public static function ask():Int return new Kept().n() + Kept.s++; }',
			'package world;
				import world.p.One;
				import world.p.Two;
				class Main {
					public static function answer():Dynamic return One.ask() + "," + Two.ask() + "," + One.ask() + "," + Two.ask();
				}'
		], '11,22,12,23');
		world('private types of every kind called alike', [
			'//! world.p.One
				package world.p;
				private enum Kept { A; B(n:Int); }
				private typedef T = { a:Int };
				private abstract Cents(Int) { public function new(n) this = n; public function show():String return \'c$$this\'; }
				class One { public static function ask():String { var t:T = {a: 1}; return (switch (B(3)) { case A: "a"; case B(n): "b" + n; }) + t.a + new Cents(4).show(); } }',
			'//! world.p.Two
				package world.p;
				private enum Kept { A; C; B(s:String); }
				private typedef T = { b:String };
				private abstract Cents(String) { public function new(n) this = n; public function show():String return \'d$$this\'; }
				class Two { public static function ask():String { var t:T = {b: "x"}; return (switch (B("q")) { case A: "a"; case C: "c"; case B(n): "B" + n; }) + t.b + new Cents("4").show(); } }',
			'package world;
				import world.p.One;
				import world.p.Two;
				class Main {
					public static function answer():Dynamic return One.ask() + "," + Two.ask();
				}'
		], 'b31c4,Bqxd4');
		world('public types of two modules called alike', [
			'package world.p;
				class One { public static function ask():String return new Shared().who() + Shared.at + Kind.A; }
				class Shared { public static var at:Int = 1; public function new() {} public function who():String return "one"; }
				enum Kind { A; B(n:Int); }',
			'package world.p;
				class Two { public static function ask():String return new Shared("x").who() + Shared.at + Kind.C("t"); }
				class Shared { public static var at:String = "2"; var held:String; public function new(held:String) this.held = held; public function who():String return "two" + held; }
				enum Kind { C(s:String); D; }',
			'package world.p.inner;
				import world.p.One;
				import world.p.Two;
				class Main {
					public static function answer():Dynamic {
						return One.ask() + Two.ask() + One.ask();
					}
				}'
		], 'one1Atwox2C(t)one1A');
	}
}
