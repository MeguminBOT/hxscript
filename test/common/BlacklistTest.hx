import hxscript.Config;
import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.error.Sink;
import hxscript.runtime.Interp;
import hxscript.types.ScriptedClass;

/** One way a script gets at a type of the host. */
private typedef Way = {
	/** What it is, as a check names it. */
	var name:String;

	/** What stands in front of the class: imports and declarations. */
	var before:String;

	/** What its function does. */
	var body:String;

	/** What that answers where nothing is in the way. */
	var want:String;

	/** The type it reaches. */
	var type:String;
}

/** What `Config.blacklist` names is out of reach for a script, whichever way it goes, interpreted and compiled. Everything else is not. */
class BlacklistTest {
	static final VAULT:String = 'locked.Vault';

	static final KEY:String = 'locked.Vault.VaultKey';

	static final DOOR:String = 'locked.Vault.VaultDoor';

	static final CELLAR:String = 'locked.deep.Cellar';

	static final SHED:String = 'lockedup.Shed';

	static final WAYS:Array<Way> = [
		way('a path', '', 'return locked.Vault.open();', 'open', VAULT),
		way('a path, a variable', '', 'return "" + locked.Vault.gold;', '5', VAULT),
		way('a path, a variable written', '', 'locked.Vault.gold = 5; return "" + locked.Vault.gold;', '5', VAULT),
		way('an import', 'import locked.Vault;', 'return Vault.open();', 'open', VAULT),
		way('an import under another name', 'import locked.Vault as Box;', 'return Box.open();', 'open', VAULT),
		way('an import of the package', 'import locked.*;', 'return Vault.open();', 'open', VAULT),
		way('an import of a function', 'import locked.Vault.open;', 'return open();', 'open', VAULT),
		way('an import of a function under another name', 'import locked.Vault.open as opened;', 'return opened();', 'open', VAULT),
		way('an import of every static', 'import locked.Vault.*;', 'return open();', 'open', VAULT),
		way('using', 'using locked.Vault;', 'return "" + 3.weigh();', '300', VAULT),
		way('a typedef', 'typedef Box = locked.Vault;', 'return Box.open();', 'open', VAULT),
		way('new', '', 'return "" + new locked.Vault().count();', '7', VAULT),
		way('new after an import', 'import locked.Vault;', 'return "" + new Vault().count();', '7', VAULT),
		way('new through a typedef', 'typedef Box = locked.Vault;', 'return "" + new Box().count();', '7', VAULT),
		way('a value', '', 'var c:Dynamic = locked.Vault; return c.open();', 'open', VAULT),
		way('a value after an import', 'import locked.Vault;', 'var c:Class<Dynamic> = Vault; return Reflect.callMethod(c, Reflect.field(c, "open"), []);', 'open', VAULT),
		way('a function as a value', '', 'var f = locked.Vault.open; return f();', 'open', VAULT),
		way('Type.resolveClass', '', 'return (Type.resolveClass("locked.Vault") : Dynamic).open();', 'open', VAULT),
		way('an object read by haxe.Unserializer', '', 'return "" + haxe.Unserializer.run("cy12:locked.Vaulty4:heldi7g").count();', '7', VAULT),
		way('an enum read by haxe.Unserializer', '', 'return "" + haxe.Unserializer.run("wy16:locked.VaultDoory4:Ajar:1i3");', 'Ajar(3)', DOOR),
		way('the resolver of haxe.Unserializer', '', 'return (haxe.Unserializer.DEFAULT_RESOLVER.resolveClass("locked.Vault") : Dynamic).open();', 'open', VAULT),
		way('the resolver of one haxe.Unserializer', '', 'return (new haxe.Unserializer("").getResolver().resolveClass("locked.Vault") : Dynamic).open();', 'open', VAULT),
		way('Type.typeof of what the host gave', 'import locked.deep.Cellar;', 'return "" + switch (Type.typeof(given)) { case TClass(c): (c : Dynamic).open(); case _: throw "unknown"; }', 'open', VAULT),
		way('Type.getClass of what the host gave', '', 'return (Type.getClass(given) : Dynamic).open();', 'open', VAULT),
		way('Type.createInstance', '', 'return "" + Type.createInstance(Type.resolveClass("locked.Vault"), []).count();', '7', VAULT),
		way('a base', 'class Own extends locked.Vault {}', 'return "" + new Own().count();', '7', VAULT),
		way('a base after an import', 'import locked.Vault;\nclass Own extends Vault { public function twice():Int return count() * 2; }', 'return "" + new Own().twice();', '14', VAULT),
		way('another class of the module', '', 'return locked.Vault.VaultKey.cut();', 'cut', KEY),
		way('another class of the module after an import', 'import locked.Vault;', 'return VaultKey.cut();', 'cut', KEY),
		way('another class of the module, imported alone', 'import locked.Vault.VaultKey;', 'return VaultKey.cut();', 'cut', KEY),
		way('another class of the module by its name at runtime', '', 'return (Type.resolveClass("locked.VaultKey") : Dynamic).cut();', 'cut', KEY),
		way('an enum', '', 'return "" + locked.Vault.VaultDoor.Ajar(3);', 'Ajar(3)', DOOR),
		way('an enum after an import', 'import locked.Vault.VaultDoor;', 'return "" + VaultDoor.Ajar(3);', 'Ajar(3)', DOOR),
		way('a bare constructor of an enum', 'import locked.Vault.VaultDoor;', 'return "" + Ajar(3);', 'Ajar(3)', DOOR),
		way('Type.resolveEnum', '', 'return "" + Type.createEnum(Type.resolveEnum("locked.VaultDoor"), "Ajar", [3]);', 'Ajar(3)', DOOR),
		way('a package below', '', 'return locked.deep.Cellar.down();', 'down', CELLAR),
		way('a package below after an import', 'import locked.deep.Cellar;', 'return Cellar.down();', 'down', CELLAR),
		way('a package that begins alike', '', 'return lockedup.Shed.peek();', 'peek', SHED),
		way('a package that begins alike after an import', 'import lockedup.Shed;', 'return Shed.peek();', 'peek', SHED)
	];

	/** Types of the standard library, some of which have a class of the library in their place. */
	static final STANDARD:Array<Way> = [
		way('Reflect', '', 'return Reflect.fields({a: 1}).join(",");', 'a', 'Reflect'),
		way('Reflect as a value', '', 'var r:Dynamic = Reflect; return r.fields({a: 1}).join(",");', 'a', 'Reflect'),
		way('Type', '', 'return Type.getClassName(String);', 'String', 'Type'),
		way('Std', '', 'return Std.string(1.5);', '1.5', 'Std'),
		way('Std.int', '', 'return "" + Std.int(1.5);', '1', 'Std'),
		way('Math', '', 'return "" + Math.max(1, 2);', '2', 'Math'),
		way('Math imported whole', 'import Math.*;', 'return "" + max(1, 2);', '2', 'Math'),
		way('StringTools', '', 'return StringTools.trim(" a ");', 'a', 'StringTools'),
		way('using StringTools', 'using StringTools;', 'return "a".lpad("b", 2);', 'ba', 'StringTools'),
		way('Lambda', '', 'return "" + Lambda.count([1, 2]);', '2', 'Lambda'),
		way('Date', '', 'return "" + new Date(2020, 0, 1, 0, 0, 0).getFullYear();', '2020', 'Date'),
		way('haxe.Serializer', '', 'return haxe.Serializer.run(1);', 'i1', 'haxe.Serializer'),
		way('haxe.Unserializer', '', 'return "" + haxe.Unserializer.run("i1");', '1', 'haxe.Unserializer'),
		way('haxe.Template', '', 'return new haxe.Template("a").execute({});', 'a', 'haxe.Template'),
		way('haxe.rtti.Meta', '', 'return "" + (haxe.rtti.Meta.getType(Raid) != null);', 'true', 'haxe.rtti.Meta'),
		way('haxe.EnumTools', '', 'return haxe.EnumTools.getName(haxe.ds.Option);', 'haxe.ds.Option', 'haxe.EnumTools'),
		way('haxe.Json', '', 'return haxe.Json.stringify([1]);', '[1]', 'haxe.Json')
	];

	/** A module of the scripts that brings a class and an enum under the names of two of the host. */
	static final OWN:String = 'package locked;
class Vault {
	var held:Int = 70;
	public function new() {}
	public static function open():String return "mine";
	public function count():Int return held;
}
enum VaultDoor {
	Ajar(n:Int);
	Taken;
}
';

	/** Ways to these. */
	static final OWN_WAYS:Array<Way> = [
		way('a path', '', 'return locked.Vault.open();', 'mine', VAULT),
		way('an import', 'import locked.Vault;', 'return Vault.open() + new Vault().count();', 'mine70', VAULT),
		way('a base', 'class Own extends locked.Vault {}', 'return new Own().count() + (Type.getSuperClass(Own) : Dynamic).open();', '70mine', VAULT),
		way('Type.resolveClass', '', 'return (Type.resolveClass("locked.Vault") : Dynamic).open();', 'mine', VAULT),
		way('Type.getClass', '', 'return (Type.getClass(new locked.Vault()) : Dynamic).open();', 'mine', VAULT),
		way('Type.typeof', '', 'return "" + switch (Type.typeof(new locked.Vault())) { case TClass(c): (c : Dynamic).open(); case _: throw "unknown"; }', 'mine', VAULT),
		way('an object written and read again', '', 'return "" + haxe.Unserializer.run(haxe.Serializer.run(new locked.Vault())).count();', '70', VAULT),
		way('the resolver of haxe.Unserializer', '', 'return (haxe.Unserializer.DEFAULT_RESOLVER.resolveClass("locked.Vault") : Dynamic).open();', 'mine', VAULT),
		way('an enum', '', 'return "" + locked.Vault.VaultDoor.Taken;', 'Taken', DOOR),
		way('an enum written and read again', '', 'return "" + haxe.Unserializer.run(haxe.Serializer.run([locked.Vault.VaultDoor.Ajar(3), locked.Vault.VaultDoor.Taken]));', '[Ajar(3),Taken]', DOOR),
		way('Type.resolveEnum', '', 'return "" + Type.createEnum(Type.resolveEnum("locked.VaultDoor"), "Taken");', 'Taken', DOOR),
		way('Type.getEnum', '', 'return Type.getEnumConstructs(Type.getEnum(locked.Vault.VaultDoor.Taken)).join(",");', 'Ajar,Taken', DOOR),
		way('Type.typeof of a value of an enum', '', 'return "" + switch (Type.typeof(locked.Vault.VaultDoor.Taken)) { case TEnum(e): Type.getEnumConstructs(e).length; case _: throw "unknown"; }', '2', DOOR)
	];

	static function way(name:String, before:String, body:String, want:String, type:String):Way {
		return {name: name, before: before, body: body, want: want, type: type};
	}

	/** Which types an entry names, by what it is given. */
	static final RULES:Array<{name:String, kind:ConfigBlacklistKind, entry:String, types:Array<String>}> = [
		{name: 'nothing', kind: ByType, entry: null, types: []},
		{name: 'a class', kind: ByType, entry: 'locked.Vault', types: [VAULT]},
		{name: 'an enum', kind: ByType, entry: 'locked.VaultDoor', types: [DOOR]},
		{name: 'a module', kind: ByModule, entry: 'locked.Vault', types: [VAULT, KEY, DOOR]},
		{name: 'a package', kind: ByPackage(false), entry: 'locked', types: [VAULT, KEY, DOOR]},
		{name: 'a package and what is below', kind: ByPackage(true), entry: 'locked', types: [VAULT, KEY, DOOR, CELLAR]}
	];

	public static function run():Void {
		var wasPrinting:Bool = Sink.printing;
		var wasTracing:Dynamic = haxe.Log.trace;
		Sink.printing = false;

		for (isCompiled in (Compiler.available ? [false, true] : [false]))
			for (rule in RULES) {
				var held:Array<String> = Config.blacklist.get(rule.kind).copy();
				if (rule.entry != null)
					Config.blacklist.get(rule.kind).push(rule.entry);
				Interp.clearImportCache();

				for (way in WAYS)
					asked(way, rule.types.contains(way.type), '${rule.name}${isCompiled ? ', compiled' : ''}: ${way.name}', isCompiled);
				for (way in OWN_WAYS)
					asked(way, false, '${rule.name}${isCompiled ? ', compiled' : ''}, a script has its own: ${way.name}', isCompiled, OWN);

				Config.blacklist.set(rule.kind, held);
				Interp.clearImportCache();
			}

		for (isCompiled in (Compiler.available ? [false, true] : [false]))
			for (way in STANDARD) {
				var name:String = 'of the standard library${isCompiled ? ', compiled' : ''}: ${way.name}';
				var held:Array<String> = Config.blacklist.get(ByType).copy();
				asked(way, false, name, isCompiled);

				Config.blacklist.get(ByType).push(way.type);
				Interp.clearImportCache();
				asked(way, true, '$name, kept away', isCompiled);

				Config.blacklist.set(ByType, held);
				Interp.clearImportCache();
			}

		Sink.printing = wasPrinting;
		haxe.Log.trace = wasTracing;
	}

	/** Why nothing is compiled of the last script, or null when it was. */
	static var left:Null<String> = null;

	/**
	 * Goes one way.
	 *
	 * @param way The way.
	 * @param isShut Whether the type at its end is kept away.
	 * @param name What the checks are called.
	 * @param isCompiled Whether the script is compiled first.
	 * @param own A module beside it, `locked.Vault`.
	 */
	static function asked(way:Way, isShut:Bool, name:String, isCompiled:Bool, ?own:String):Void {
		haxe.Log.trace = (v:Dynamic, ?pos:haxe.PosInfos) -> {};
		if (own == null)
			meanwhile(isCompiled);
		var got:String = answer(source(way), isCompiled, own);

		if (isShut)
			TestCase.ok('$name: $got', got != way.want && StringTools.startsWith(got, 'threw '));
		else {
			TestCase.eq(name, got, way.want);
			if (isCompiled)
				TestCase.eq('$name, and it is compiled', left, null);
		}
	}

	/** Has a script run that brings its own types under the names of two of the host, in a world of its own. */
	static function meanwhile(isCompiled:Bool):Void {
		if (answer(source(OWN_WAYS[0]), isCompiled, OWN) != OWN_WAYS[0].want)
			TestCase.bad('another script has its own', 'it does not');
	}

	static function source(way:Way):String {
		return 'package s;\n${way.before}\nclass Raid {\n\tpublic static function go():String {\n\t\t${way.body}\n\t}\n}\n';
	}

	/** @return What the script answers, or `threw` and the error. */
	static function answer(code:String, isCompiled:Bool, ?own:String):String {
		try {
			var env:Environment = new Environment();
			env.variables.set('given', new locked.Vault());
			if (own != null)
				env.addModule(new Module(own, 'Vault', ['locked'], 'Vault.hx'));
			env.addModule(new Module(code, 'Raid', ['s'], 'Raid.hx'));
			env.start();

			if (isCompiled) {
				Compiler.reset();
				var report:Report = Compiler.compile(env);
				left = [for (skip in report.skipped.concat(report.failed)) skip.reason].join(', ');
				if (left == '' && report.compiled.contains('s.Raid'))
					left = null;
			}

			return Std.string(Reflect.callMethod(null, (cast env.resolve('s.Raid') : ScriptedClass).reflectGetField('go'), []));
		} catch (e:Dynamic) {
			return 'threw ' + Std.string(e);
		}
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
