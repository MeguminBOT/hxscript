package hxscript.types;

import hxscript.runtime.Interp;
import hxscript.runtime.Variable;
import hxscript.syntax.Expr;
import hxscript.Environment;
import hxscript.Module;

using StringTools;
using hxscript.types.TypeCollection;

/** Helpers for resolving the types a scripted class extends or implements. */
class ScriptedTools {
	/**
	 * Whether an instance should carry its slots by position as well as by name.
	 *
	 * Off unless a backend that reaches one without asking turns it on, since it costs an allocation
	 * per instance and nothing else reads it.
	 */
	public static var wantsSlots:Bool = false;

	/**
	 * Finds the `super(...)` call a scripted constructor opens with.
	 *
	 * Only at the top level of the body, and only before anything that could touch the instance.
	 * That is not a restriction this invents: Haxe forbids reaching `this` before `super`, so a
	 * constructor whose `super` is anywhere else is one Haxe would not have compiled either.
	 *
	 * @param body The constructor's body.
	 * @return The statements before it, the arguments it passes and the statements after it, or null when there is no
	 *         `super` call to be found and the base must be constructed with none.
	 */
	public static function opensWithSuper(body:Expr):Null<{before:Array<Expr>, args:Array<Expr>, after:Array<Expr>}> {
		var statements:Array<Expr> = switch (ExprTools.expr(body)) {
			case EBlock(list): list;
			case _: [body];
		}

		var before:Array<Expr> = [];

		for (at => statement in statements) {
			switch (ExprTools.expr(statement)) {
				case ECall(callee, args):
					switch (ExprTools.expr(callee)) {
						case EIdent('super'):
							return {before: before, args: args, after: statements.slice(at + 1)};
						case _:
					}

				case _:
			}

			before.push(statement);
		}

		return null;
	}

	/**
	 * @param base A class whose host class has no constructor.
	 * @return Whether it has one, which Haxe also gives it where a variable of its instances has a value to start with.
	 */
	public static function isConstructible(base:ScriptedClass):Bool {
		var above:Dynamic = base;

		while (above is ScriptedClass) {
			var one:ScriptedClass = cast above;
			if (one.constructorDeclared() != null)
				return true;
			for (field in @:privateAccess one.decl.fields)
				switch (field.kind) {
					case KVar({expr: value}) if (value != null && !field.access.contains(AStatic)): return true;
					case _:
				}
			above = one.extending;
		}

		return false;
	}

	/**
	 * Lays an instance's variables out in the order its class holds them.
	 *
	 * The first instance of a class decides the order, which is the order the bridge bound the
	 * fields in and is therefore the same for every instance of it. A name the class does not know
	 * has no slot, and a slot a later instance has no variable for stays empty; both are answered by
	 * whoever asks rather than being errors here.
	 *
	 * @param base The class.
	 * @param vars The instance's variables by name.
	 * @return The variables by position.
	 */
	public static function slotsFor(base:ScriptedClass, vars:Map<String, Variable>):haxe.ds.Vector<Variable> {
		if (base.slotNames == null) {
			var names:Array<String> = [];
			var index:Map<String, Int> = new Map();

			for (name in vars.keys()) {
				index.set(name, names.length);
				names.push(name);
			}

			base.slotNames = names;
			base.slotIndex = index;
		}

		var names:Array<String> = base.slotNames;
		var slots:haxe.ds.Vector<Variable> = new haxe.ds.Vector<Variable>(names.length);

		for (i in 0...names.length)
			slots[i] = vars.get(names[i]);

		return slots;
	}

	/** Every native class that has a generated scripting bridge, keyed by class name. */
	public static var scriptedClasses(get, never):Map<String, Class<IScriptedInstance>>;

	static var bridgesByBase:Map<String, Class<IScriptedInstance>> = null;

	/**
	 * Builds the bridge table on first use rather than in a static initializer.
	 *
	 * The table is read out of `haxe.rtti.Meta`, and on python a static initializer runs before
	 * `python.Boot` has its own statics, so building it eagerly returned null for every lookup and
	 * left the library installed and inert.
	 *
	 * @return Bridge classes keyed by the base class each one extends.
	 */
	static function get_scriptedClasses():Map<String, Class<IScriptedInstance>> {
		if (bridgesByBase == null) {
			bridgesByBase = hxscript.macro.Scripted.listScriptedClasses();

			#if (cpp || hl || eval || neko)
			if (!bridgesByBase.exists('haxe.Exception'))
				bridgesByBase.set('haxe.Exception', ScriptedException);
			if (!bridgesByBase.exists('haxe.ValueException'))
				bridgesByBase.set('haxe.ValueException', hxscript.types.ScriptedException.ScriptedValueException);
			#end
		}

		return bridgesByBase;
	}

	/**
	 * Resolves an `extends`/`implements` type reference against the declaring module's
	 * imports first, then the interpreter's, then the compiled type collection.
	 *
	 * @param t The type reference to resolve.
	 * @param module The declaring module whose imports take priority, if any.
	 * @param interp The interpreter whose imports/environment are consulted next, if any.
	 * @return The resolved type.
	 * @throws String If the type cannot be found or the reference is not a path.
	 */
	public static function resolveType(t:CType, ?module:Module, ?interp:Interp):Dynamic {
		return switch (t) {
			case CTPath(path, _):
				var p:String = path.join('.');

				var type:Dynamic = (module?.interp.typeNamed(p) ?? interp?.typeNamed(p) ?? TypeTools.resolve(p,
					interp?.environment ?? module?.interp.environment) ?? module?.interp.borrowed(p));
				if (type is ScriptedTypedef)
					type = (cast type : ScriptedTypedef).alias ?? type;
				if (type == null)
					throw 'Type not found: $p';

				type;
			case null:
				null;
			default:
				throw 'Invalid type $t';
				null;
		}
	}

	/**
	 * Like `resolveType`, but for `implements` entries. A native interface the runtime cannot hand
	 * back as a value still names a valid contract, and the generated bridge is what satisfies it, so
	 * a known-but-unresolvable interface returns null instead of throwing, and so does `ArrayAccess`,
	 * which only the compiler knows. An outright unknown name still throws.
	 *
	 * @param t The interface reference to resolve.
	 * @param module The declaring module whose imports take priority, if any.
	 * @param interp The interpreter whose imports/environment are consulted next, if any.
	 * @return The resolved interface, or null for a known-but-unresolvable native interface.
	 * @throws String If the name is outright unknown or the reference is not a path.
	 */
	public static function resolveInterface(t:CType, ?module:Module, ?interp:Interp):Dynamic {
		var p:String = switch (t) {
			case CTPath(path, _): path.join('.');
			default: throw 'Invalid interface $t';
		}

		var type:Dynamic = (module?.interp.typeNamed(p) ?? interp?.typeNamed(p) ?? TypeTools.resolve(p,
			interp?.environment ?? module?.interp.environment) ?? module?.interp.borrowed(p));
		if (type != null)
			return type;

		if (p != 'ArrayAccess' && TypeCollection.main.fromPath(p) == null && interp?.environment?.types.fromPath(p) == null)
			throw 'Type not found: $p';

		return null;
	}

	/**
	 * The types a declaration brings along for its own values with `@:using`.
	 *
	 * @param meta The declaration's metadata.
	 * @param module The module declaring it, if any.
	 * @param env The world it belongs to, if any.
	 * @return The types that could be found, or null for none.
	 */
	public static function boundTypes(meta:Metadata, ?module:Module, ?env:Environment):Null<Array<Dynamic>> {
		var found:Null<Array<Dynamic>> = null;

		for (entry in meta) {
			if (entry.name != ':using' || entry.params == null)
				continue;

			for (param in entry.params) {
				var path:Null<String> = ScriptedClass.dotted(param);
				if (path == null)
					continue;

				var types:Null<Array<TypeInfo>> = TypeTools.listTypesEx(path, false, true, [TypeCollection.main, env?.types]);
				var named:Array<Dynamic> = types == null ? [] : [for (type in types) type.resolve(env)];
				if (named.length == 0)
					named = [module?.interp.typeNamed(path) ?? TypeTools.resolve(path, env)];

				for (type in named)
					if (type != null)
						(found ??= []).push(type is ScriptedAbstract ? (cast type : ScriptedAbstract).impl : type);
			}
		}

		return found;
	}

	/** @return Whether there is a bridge for a class of the host. */
	public static function isBridged(t:Dynamic):Bool {
		return scriptedClasses.exists(Type.getClassName(t));
	}

	/**
	 * Resolves a base type to something a scripted class can extend: either an already-scripted
	 * class, or a native class that has a generated bridge.
	 *
	 * @param t The base type (a scripted class or a native class).
	 * @return The scripted class, or the bridge class for a native base.
	 * @throws String If the native class has no scripting bridge.
	 */
	public static function resolve(t:Dynamic):Dynamic {
		if (t is ScriptedClass)
			return cast t;

		var cls:String = Type.getClassName(t);
		if (scriptedClasses.exists(cls))
			return scriptedClasses.get(cls);

		throw 'Class $cls can\'t be extended for scripting';
		return null;
	}
}
