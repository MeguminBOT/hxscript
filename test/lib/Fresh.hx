#if macro
import haxe.io.Path;
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Type;
import sys.FileSystem;

using haxe.macro.Tools;
#end

/**
 * Lets every question find the library the way a program has it that has run no script yet.
 *
 * The library keeps things for the whole process: what kinds of things scripts have declared so far, so that it can
 * leave out work none of them needs, and what it has looked up. A question whose answer needs that work would come out
 * right for what another one before it switched on, and wrong for a host with that one script.
 *
 * Every static variable of the library is put back, found by a macro, so one that is added later is put back as well.
 */
class Fresh {
	/** What puts everything back. */
	static var back:Null<Array<Void->Void>> = null;

	/** What throws each of the switches, by its name. */
	static final switches:Map<String, Void->Void> = [];

	/**
	 * Goes back to how everything was when this was called first, which has to be before the first script. The library has set
	 * itself up by then, as it does for that.
	 *
	 * @param on The switches some script before is to have thrown.
	 */
	public static function start(?on:Array<String>):Void {
		if (back == null) {
			#if !macro
			hxscript.setup.Boot.ensure();
			#end
			back = noted();
		} else {
			for (one in back)
				one();
		}

		if (on != null)
			for (name in on)
				if (switches.exists(name))
					switches[name]();
				else
					throw 'Fresh.hx: there is no switch $name, but ${[for (known in switches.keys()) known].join(', ')}';
	}

	/** Takes note of what everything is, and returns what makes it so again. */
	static function noted():Array<Void->Void> {
		var all:Array<Void->Void> = [];
		notes();
		return all;
	}

	/** Fails for what holds something at the start that is changed from within, which nothing here can put back. */
	static function empty(name:String, held:Bool):Void {
		if (held)
			throw 'Fresh.hx: $name holds an object before the first script, say in LEFT why that may stay';
	}

	#if macro
	/** The packages of the library that are part of every program. */
	static final PACKAGES:Array<String> = ['', 'runtime', 'types', 'proxy', 'syntax', 'error', 'debug', 'compile', 'lib/stdlib'];

	/** What stays as it is, by the start of its name, with the reason. */
	static final LEFT:Map<String, String> = [
		'hxscript.runtime.Interp.undeclared' => 'it holds nothing and is only compared with',
		'hxscript.runtime.Interp.plain' => 'it holds nothing and is only compared with',
		'hxscript.runtime.Interp.notCaught' => 'it holds nothing and is only compared with',
		'hxscript.types.AbstractTools.NOWHERE' => 'it holds nothing and is only compared with',
		'hxscript.types.TypeCollection.main' => 'it holds the types of the program, whatever its scripts are',
		'hxscript.runtime.NativeStack' => 'it holds where the stack of the program is',
		'hxscript.hl.Backend.retained' => 'what was loaded has to stay loaded',
		'hxscript.hl.Backend.hosts' => 'the program has the same classes for every script'
	];

	static var used:Array<String> = [];
	#end

	/** Writes what `noted` does. */
	static macro function notes():Expr {
		var home:String = Path.directory(Context.resolvePath('hxscript/Environment.hx'));
		var packages:Array<String> = PACKAGES.copy();
		if (Context.defined('hxscript_hl'))
			packages.push('hl');
		if (Context.defined('hxscript_cppia'))
			packages.push('cppia');

		var all:Array<Expr> = [];
		for (pack in packages) {
			var names:Array<String> = FileSystem.readDirectory(Path.join([home, pack]));
			names.sort(Reflect.compare);

			for (name in names)
				if (~/^[A-Z]\w*\.hx$/.match(name)) {
					var path:Array<String> = ['hxscript'].concat(pack == '' ? [] : pack.split('/')).concat([Path.withoutExtension(name)]);
					for (type in Context.getModule(path.join('.')))
						switch (type) {
							case TInst(_.get() => of, _) if (!of.isExtern && !of.isInterface && !of.kind.match(KAbstractImpl(_))):
								for (field in of.statics.get())
									note(of.module, of.name, field, all);
							case TAbstract(_.get() => of, _) if (of.impl != null):
								for (field in of.impl.get().statics.get())
									note(of.module, of.name, field, all);
							case _:
						}
				}
		}

		if (all.length < 100)
			Context.error('${all.length} variables of the library are found, which cannot be all', Context.currentPos());
		for (start => reason in LEFT)
			if (!used.contains(start) && (Context.defined('hxscript_hl') || !~/\.(hl|NativeStack)\b/.match(start)))
				Context.error('nothing is called $start any more, which stays because: $reason', Context.currentPos());
		return macro $b{all};
	}

	#if macro
	/**
	 * Adds what puts one static variable back.
	 *
	 * @param module The module of its type.
	 * @param type The name of that.
	 * @param field The variable, or another static.
	 * @param all What is added to.
	 */
	static function note(module:String, type:String, field:ClassField, all:Array<Expr>):Void {
		var canWrite:Bool = switch (field.kind) {
			case FVar(AccNormal | AccNo, AccNormal | AccNo): !field.isFinal;
			case FVar(AccNormal | AccNo, _): false;
			case _: return;
		}

		var path:Array<String> = module.split('.');
		if (path[path.length - 1] != type)
			path.push(type);
		path.push(field.name);
		var name:String = path.join('.');
		for (start in LEFT.keys())
			if (StringTools.startsWith(name, start)) {
				used.push(start);
				return;
			}

		var place:Expr = macro @:privateAccess $p{path};
		switch (kind(field.type)) {
			case 'list' if (canWrite):
				all.push(macro {
					var was = $place;
					var kept = was == null ? null : was.copy();
					all.push(() -> $place = kept == null ? null : kept.copy());
				});
			case 'list':
				all.push(macro {
					var held = $place;
					var kept = held.copy();
					all.push(() -> {
						held.resize(0);
						for (one in kept)
							held.push(one);
					});
				});
			case 'map' if (canWrite):
				all.push(macro {
					var was = $place;
					var kept = was == null ? null : was.copy();
					all.push(() -> $place = kept == null ? null : kept.copy());
				});
			case 'map':
				all.push(macro {
					var held = $place;
					var kept = held.copy();
					all.push(() -> {
						held.clear();
						for (key => one in kept)
							held.set(key, one);
					});
				});
			case 'value' if (canWrite):
				all.push(macro {
					var was = $place;
					all.push(() -> $place = was);
				});
				if (isTruth(field.type) && type != 'GlobalSlots')
					all.push(macro switches.set($v{name.substr('hxscript.'.length)}, () -> $place = true));
			case 'value':
			case _ if (canWrite):
				all.push(macro {
					Fresh.empty($v{name}, $place != null);
					all.push(() -> $place = null);
				});
			case _:
				all.push(macro Fresh.empty($v{name}, $place != null));
		}
	}

	/** @return Whether a type is `Bool`. */
	static function isTruth(t:Type):Bool {
		return switch (t) {
			case TAbstract(_.get() => {name: 'Bool', pack: []}, _): true;
			case _: false;
		}
	}

	/** @return What a variable of a type holds: a `value` nothing can change from within, a `list`, a `map` or an `object`. */
	static function kind(t:Type):String {
		return switch (t) {
			case TAbstract(_.get() => {name: 'Null', pack: []}, [inner]): kind(inner);
			case TAbstract(_.get() => {name: 'Map', pack: ['haxe', 'ds']}, _): 'map';
			case TAbstract(_.get() => {name: 'Bool' | 'Int' | 'Float' | 'Class' | 'Enum', pack: []}, _): 'value';
			case TInst(_.get() => {name: 'String', pack: []}, _) | TEnum(_, _) | TFun(_, _): 'value';
			case TInst(_.get() => {name: 'Array', pack: []}, _): 'list';
			case TInst(_.get() => {name: 'StringMap' | 'IntMap' | 'ObjectMap' | 'EnumValueMap', pack: ['haxe', 'ds']}, _): 'map';
			case TAbstract(_.get() => of, _) if (!of.meta.has(':coreType')): kind(of.type);
			case TType(_, _) | TLazy(_): kind(Context.follow(t, true));
			case _: 'object';
		}
	}
	#end
}
