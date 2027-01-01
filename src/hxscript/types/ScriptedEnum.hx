package hxscript.types;

import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Border.Crossing;
import hxscript.runtime.Interp;
import hxscript.runtime.Shapes;
import hxscript.runtime.Wide;
import hxscript.syntax.Expr;
import hxscript.Environment;
import hxscript.Module;

using StringTools;
using hxscript.types.TypeCollection;

/**
 * The runtime representation of a script-declared `enum`. It knows its constructor names and, for
 * parameterized constructors, the builder functions that produce `ScriptedEnumValue`s, and
 * implements the reflection/type interfaces so `TypeProxy` treats it like a native enum.
 */
@:access(hxscript.Module)
class ScriptedEnum implements IScriptedType implements ICustomReflection implements ICustomEnumType {
	/** The enum's short name. */
	public var name:String;

	/** The module that declares this enum. */
	public var module:Module;

	/** The enum's package segments. */
	public var pack:Array<String>;

	/** The enum's fully-qualified path. */
	public var path:String;

	/** Constructor names in declaration order (populated by `init`). */
	public var values:Array<String>;

	/** Constructor declarations keyed by name (populated by `init`). */
	public var constructs:Map<String, EnumFieldDecl>;

	/** The values of the constructors without parameters made so far, by name. There is one of each, as in a compiled enum. */
	var constants:Map<String, ScriptedEnumValue> = new Map();

	/** Builder functions for parameterized constructors, keyed by name. */
	var constructFunctions:Map<String, Array<Dynamic>->Dynamic>;

	/** What `@:using` on the declaration names, once asked for. */
	var bound:Null<Array<Dynamic>> = null;

	/** Whether `bound` has been filled in. */
	var boundResolved:Bool = false;

	/** The parsed enum declaration. */
	var decl:EnumDecl;

	/** True if initialization failed. */
	public var failed:Bool = false;

	/** What initialization failed with, or null. */
	public var failure:Null<String> = null;

	/** True once initialized. */
	public var initialized:Bool = false;

	/** True while initializing (guards re-entrancy). */
	public var initializing:Bool = false;

	/**
	 * Creates the runtime enum from its declaration.
	 *
	 * @param decl The parsed enum declaration.
	 * @param module The declaring module, if any.
	 */
	public function new(decl:EnumDecl, ?module:Module) {
		this.name = decl.name;
		this.pack = TypeTools.packOf(module, decl.isPrivate);
		this.module = module;
		this.decl = decl;

		path = TypeTools.pathToString(name, pack);
		TypeParams.note(decl.params);
		describe();
	}

	/**
	 * Takes the declaration again. The constructors are known from the start, since a variable of another type may be
	 * given one before this type's turn comes.
	 *
	 * @param env Unused; present for interface-uniform signatures.
	 * @param baseInterp Unused; present for interface-uniform signatures.
	 * @param restore Unused; present for interface-uniform signatures.
	 */
	public function init(?env:Environment, ?baseInterp:Interp, restore:Bool = true):Void {
		boundResolved = false;
		argumentTypes = [];
		crossings = [];
		describe();
	}

	/** Lists the constructors and makes a function for each with parameters, which checks how many it is given. */
	function describe():Void {
		values = decl.names.copy();
		constructs = decl.constructs.copy();
		constructFunctions = new Map();

		for (name => construct in constructs) {
			var params = construct.arguments;
			if (params != null) {
				var minParams:Int = 0;
				for (i => p in params) {
					if (!p.opt)
						minParams = (i + 1);
				}

				constructFunctions.set(name, Reflect.makeVarArgs(function(args:Array<Dynamic>) {
					if (args.length < minParams) {
						var arg = params[args.length];
						var argType:String = arg.name;
						if (arg.t != null)
							argType += (':' + new Printer().typeToString(arg.t));

						throw 'Not enough arguments, expected $argType';
					}
					if (args.length > params.length && params.length > 0) {
						throw 'Too many arguments';
					}

					return make(name, args.length < params.length ? args.concat([for (_ in args.length...params.length) null]) : args);
				}));
			}
		}
	}

	/**
	 * @param env The world the enum belongs to.
	 * @return The types `@:using` names on it, or null for none.
	 */
	public function extensions(?env:Environment):Null<Array<Dynamic>> {
		if (!boundResolved) {
			boundResolved = true;
			bound = ScriptedTools.boundTypes(decl.meta, module, env);
		}

		return bound;
	}

	/**
	 * Constructor names, readable before `init` has run (falls back to the declaration).
	 *
	 * @return The constructor names, or null if unavailable.
	 */
	public function constructNames():Array<String> {
		return (values ?? (decl != null ? decl.names : null));
	}

	/**
	 * Whether the constructor at index `i` takes parameters.
	 *
	 * @param i The constructor index.
	 * @return True if that constructor is parameterized.
	 */
	public function constructorHasArgs(i:Int):Bool {
		if (constructFunctions == null && decl != null)
			init();

		var names:Array<String> = constructNames();
		if (names == null || i < 0 || i >= names.length)
			return false;

		var name:String = names[i];
		var c:EnumFieldDecl = (constructs != null ? constructs.get(name) : (decl != null
			&& decl.constructs != null ? decl.constructs.get(name) : null));
		return c != null && c.arguments != null;
	}

	/**
	 * @param constructor The name of a constructor.
	 * @param at Which of its arguments.
	 * @return The type that is declared with, with the full path of every type in it, or null.
	 */
	public function argumentType(constructor:String, at:Int):Null<CType> {
		var named:Null<EnumFieldDecl> = decl.constructs.get(constructor);
		if (named == null || named.arguments == null || at >= named.arguments.length)
			return null;

		var key:String = '$constructor $at';
		if (!argumentTypes.exists(key)) {
			var t:Null<CType> = named.arguments[at].t;
			argumentTypes.set(key, t == null || module == null ? t : @:privateAccess module.interp.absolute(t));
		}
		return argumentTypes.get(key);
	}

	/** How each constructor takes what it is given, by its name, as far as that was asked for. */
	var crossings:Map<String, Null<Crossing>> = [];

	/**
	 * @param index Which constructor.
	 * @param args What it is given.
	 * @param isCalled Whether a script gives it that, whose values are converted. The library hands over what lies
	 *        underneath a value of an abstract.
	 * @return That, with what is declared as an abstract converted to it.
	 */
	public function taken(index:Int, args:Array<Dynamic>, isCalled:Bool):Array<Dynamic> {
		var name:String = values[index];
		if (!crossings.exists(name))
			crossings.set(name, module == null ? null : @:privateAccess Crossing.ofConstructor(module.interp, constructs.get(name).arguments ?? []));

		var crossing:Null<Crossing> = crossings.get(name);
		return crossing == null || crossing.isPlain && !crossing.isMeeting(args) ? args : crossing.into(args, isCalled);
	}

	/** What `argumentType` answered so far. */
	var argumentTypes:Map<String, Null<CType>> = [];

	/** @return A debug string identifying this enum. */
	@:keep public function toString():String {
		return TypeTools.textOf(path);
	}

	/** @return The enum's fully-qualified path. */
	public function typeGetEnumName():String {
		return path;
	}

	/**
	 * Constructs a value by constructor name (calling its builder for a parameterized constructor).
	 *
	 * @param constr The constructor name.
	 * @param arguments Constructor arguments, if any.
	 * @return The enum value, or null if the constructor is unknown.
	 */
	public function typeCreateEnum(constr:String, ?arguments:Array<Dynamic>):Dynamic {
		var construct:EnumFieldDecl = constructs.get(constr);
		if (construct != null) {
			if (constructFunctions.exists(constr)) {
				return Wide.run(this, constructFunctions.get(constr), arguments ?? []);
			}

			return constant(constr);
		}
		return null;
	}

	/**
	 * @param constr The name of a constructor.
	 * @param args What it is given, one for each parameter.
	 * @return A value made with it, which is one of the enum compiled from this one where the world has that.
	 */
	function make(constr:String, args:Array<Dynamic>):Dynamic {
		var type:Dynamic = TypeProxy.inForce(this, module?.interp?.environment);
		if (type != this && type is ScriptedEnum)
			return (cast type : ScriptedEnum).make(constr, args);

		var given:Null<Array<CType>> = decl.params == null || decl.params.length == 0 ? null : TypeParams.toldBy(decl.params, [for (i in 0...args.length) argumentType(constr, i)], args);
		var made:Dynamic = type == this ? new ScriptedEnumValue(this, values.indexOf(constr), isCompiled() ? opened(args) : args) : Type.createEnum(type, constr, args.map(AbstractTools.opened));
		if (given != null)
			Shapes.note(made, CTPath(path.split('.'), [for (one in given) one ?? CTPath(['Dynamic'], null)]));
		return made;
	}

	/** @return Whether compiled scripts use this enum as it is, whose values hold what lies underneath those of abstracts. */
	function isCompiled():Bool {
		#if hxscript_hl
		var world:Null<Environment> = module?.interp?.environment ?? TypeProxy.environment;
		return world != null && world.substituting && world.shared.get(path) == this;
		#else
		return false;
		#end
	}

	/** @return What lies underneath the arguments. */
	static function opened(args:Array<Dynamic>):Array<Dynamic> {
		for (arg in args)
			if (arg is AbstractValue)
				return args.map(AbstractTools.opened);
		return args;
	}

	/** @return The value of a constructor without parameters. */
	function constant(constr:String):Dynamic {
		var type:Dynamic = TypeProxy.inForce(this, module?.interp?.environment);
		if (type != this)
			return type is ScriptedEnum ? (cast type : ScriptedEnum).constant(constr) : Type.createEnum(type, constr);

		var made:Null<ScriptedEnumValue> = constants.get(constr);
		if (made == null) {
			made = new ScriptedEnumValue(this, values.indexOf(constr));
			constants.set(constr, made);
		}
		return made;
	}

	/**
	 * Constructs a value by constructor index.
	 *
	 * @param index The constructor index.
	 * @param arguments Constructor arguments, if any.
	 * @return The enum value, or null if the index is out of range.
	 */
	public function typeCreateEnumIndex(index:Int, ?arguments:Array<Dynamic>):Dynamic {
		return typeCreateEnum(values[index], arguments);
	}

	/** @return A copy of the constructor names. */
	public function typeGetEnumConstructs():Array<String> {
		return (values?.copy() ?? []);
	}

	/** @return A value for every parameterless constructor. */
	public function typeAllEnums():Array<Dynamic> {
		var enums:Array<Dynamic> = [];

		for (constr in values) {
			if (constructs.get(constr).arguments == null)
				enums.push(constant(constr));
		}

		return enums;
	}

	/**
	 * An enum has no reflectable fields.
	 *
	 * @param field Unused.
	 * @return Always false.
	 */
	public function reflectHasField(field:String):Bool {
		return false;
	}

	/**
	 * Resolves a constructor name to its value or builder (this is how `Enum.Ctor` reads).
	 *
	 * @param field The constructor name.
	 * @return The value (or builder for a parameterized constructor), or null if unknown.
	 */
	public function reflectGetField(field:String):Dynamic {
		var construct:EnumFieldDecl = constructs.get(field);
		if (construct != null) {
			if (constructFunctions.exists(field)) {
				return constructFunctions.get(field);
			} else {
				return constant(field);
			}
		}
		return null;
	}

	/**
	 * An enum's constructors are read-only.
	 *
	 * @param field Unused.
	 * @param value Unused.
	 * @return Always null.
	 */
	public function reflectSetField(field:String, value:Dynamic):Dynamic {
		return null;
	}

	/**
	 * Alias of `reflectGetField`.
	 *
	 * @param property The constructor name.
	 * @return The value or builder.
	 */
	public function reflectGetProperty(property:String):Dynamic {
		return reflectGetField(property);
	}

	/**
	 * An enum's constructors are read-only.
	 *
	 * @param property Unused.
	 * @param value Unused.
	 * @return Always null.
	 */
	public function reflectSetProperty(property:String, value:Dynamic):Dynamic {
		return null;
	}

	/** @return Null; an enum exposes constructors, not fields. */
	public function reflectListFields():Array<String> {
		return null;
	}

	/** No-op: an enum has no state to snapshot. */
	public function snapshot():Void {}
}
