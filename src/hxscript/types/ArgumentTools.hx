package hxscript.types;

import hxscript.runtime.Interp;
import hxscript.types.TypeCollection.TypeInfo;

/**
 * Hands a constructor or a method of the host what the call meant, which is not always the array the call built.
 *
 * **Haxe lets a call leave out an optional parameter in the middle, and decides which one by type.**
 * `new Mesh(prim, parent)` against `(primitive, ?material, ?parent)` is a two-argument call to a
 * three-parameter constructor: the compiler asks whether the second argument is a `Material`, finds
 * it is not, drops a `null` into that place and puts it in `parent` instead. Every 3D script writes
 * calls like that one, because a mesh with a default material is the ordinary case.
 *
 * A script's arguments arrive as an array with nothing said about them, so a runtime binding them in
 * order gives `parent` to `material` and the constructor throws a cast error naming two types the
 * script never mentioned. What is missing is the question the compiler asked, and its inputs: the
 * parameter types. `Index` records those for the constructors a call can be short in the middle of,
 * and this asks them.
 *
 * **It answers with the arguments unchanged whenever it is not certain**, which is the whole of its
 * safety. A parameter whose type nothing at runtime can test accepts what it is given; an argument
 * left over at the end, or one that fits nothing, abandons the attempt. So a call this cannot place
 * is passed exactly as it would have been before this existed, and a call it can place was a cast
 * error a moment ago.
 *
 * The other half is older and simpler: a boxed abstract is unwrapped on the way in. Every call the
 * interpreter makes has always done that, and construction was the one that did not, so a vector
 * built by a script reached a host constructor as this library's wrapper around one.
 */
class ArgumentTools {
	/** Parsed shapes, by class name, including the classes that turned out to have none. */
	static var shapes:Map<String, Null<Shape>> = new Map();

	/**
	 * The names of the host's methods that have a shape in some class, and whether one of them takes a rest argument, or
	 * null until one is asked for.
	 */
	static var named:Null<Map<String, Bool>> = null;

	/** Whether any method of the host takes a rest argument. */
	static var isGathering:Bool = false;

	/** The names of the host's functions that take functions in a way HashLink has to be told of, `new` being any constructor. */
	static var listing:Map<String, Bool> = new Map();

	/** The shapes of methods asked for so far, by the class they were asked of and their name. */
	static var methods:Map<String, Null<Shape>> = new Map();

	/** Resolved parameter types, by the path recorded for them. */
	static var tested:Map<String, Dynamic> = new Map();

	/** Paths nothing resolved, so the lookup is not repeated per call. */
	static var missing:Map<String, Bool> = new Map();

	/**
	 * Prepares a call's arguments for a constructor.
	 *
	 * Two things, both of which an ordinary method call has done for a long time and a constructor
	 * never had. A boxed abstract is unwrapped, so `new DirLight(new Vector(0, 0, -1), parent)` hands
	 * the constructor a vector rather than this library's wrapper around one. Then the arguments are
	 * placed in the parameters they were written for. A script's constructor does both itself.
	 *
	 * @param cl The class being constructed.
	 * @param args The arguments as the call wrote them.
	 * @param caller What makes the call, for a constructor that is told where.
	 * @param place Where the call is written, when nothing is given that makes it.
	 * @return The arguments to construct with: a longer array with a `null` where a parameter was
	 *         skipped, or the array given when nothing was skipped or nothing could be decided.
	 */
	public static function forConstructor(cl:Dynamic, args:Array<Dynamic>, ?caller:Interp, ?place:Dynamic):Array<Dynamic> {
		if (args == null || cl is ScriptedClass || (args.length == 0 && caller == null && place == null))
			return args;

		for (i => arg in args)
			args[i] = AbstractTools.opened(arg);

		if (!TypeTools.isClass(cl))
			return args;

		var name:Null<String> = Type.getClassName(cl);
		if (name == null)
			return args;

		var shape:Null<Shape> = shapeOf(name);
		if (shape != null && (args.length < shape.opt.length || shape.gathers))
			args = fit(shape, args, caller, place);
		#if hl
		if (isListing('new'))
			hxscript.runtime.Elements.fitLists(cl, 'new', args);
		#end
		return args;
	}

	/**
	 * Prepares the arguments of a call that has to name every one of them.
	 *
	 * @param cl The host's class.
	 * @param f The method, or null for the constructor.
	 * @param args The arguments as the call wrote them.
	 * @param count How many there have to be.
	 * @param place Where the call is written.
	 * @return As many as that, with null for the ones left out.
	 */
	public static function complete(cl:Class<Dynamic>, f:Null<String>, args:Array<Dynamic>, count:Int, ?place:Dynamic):Array<Dynamic> {
		var shape:Null<Shape> = f == null ? shapeOf(Type.getClassName(cl)) : shapeOfMethod(cl, f);
		var made:Array<Dynamic> = (shape == null ? args : fit(shape, args, null, place)).copy();
		while (made.length < count)
			made.push(null);
		#if hl
		if (isListing(f ?? 'new'))
			hxscript.runtime.Elements.fitLists(cl, f ?? 'new', made);
		#end
		return made;
	}

	/**
	 * @param fun A function.
	 * @param args What it is to be called with.
	 * @return Whether it may take more than that, which is true where the target does not say.
	 */
	public static inline function isShort(fun:Dynamic, args:Array<Dynamic>):Bool {
		#if cpp
		return args.length < (untyped fun.__ArgCount() : Int);
		#elseif hl
		return args.length < hl.Type.getDynamic(fun).getArgsCount();
		#else
		return true;
		#end
	}

	/**
	 * @param fun A method of the host.
	 * @param f Its name.
	 * @param args What it is to be called with.
	 * @return Whether `forMethod` has to put them in their places.
	 */
	public static inline function isLoose(fun:Dynamic, f:String, args:Array<Dynamic>):Bool {
		return isShort(fun, args) || gathers(f) || lists(f);
	}

	/**
	 * Prepares the arguments of a call of a host's method that has more parameters than it was given.
	 *
	 * @param o The object, or the class for a static function.
	 * @param f The method.
	 * @param args The arguments as the call wrote them.
	 * @param caller What makes the call.
	 * @param place Where the call is written, when nothing is given that makes it.
	 * @return The arguments to call with, as for a constructor.
	 */
	public static function forMethod(o:Dynamic, f:String, args:Array<Dynamic>, caller:Null<Interp>, ?place:Dynamic):Array<Dynamic> {
		var shape:Null<Shape> = shapeFor(o, f);
		if (shape != null && (args.length < shape.opt.length || shape.gathers))
			args = fit(shape, args, caller, place);
		#if hl
		if (isListing(f))
			hxscript.runtime.Elements.fitLists(o, f, args);
		#end
		return args;
	}

	/** @return The shape of a method of an object, or of a static function of a class, or null. */
	static function shapeFor(o:Dynamic, f:String):Null<Shape> {
		if (named == null)
			collect();
		if (!named.exists(f))
			return null;

		var c:Class<Dynamic> = TypeTools.isClass(o) ? o : Type.getClass(o);
		if (c == null)
			return null;

		var key:String = Type.getClassName(c) + '.' + f;
		if (!methods.exists(key))
			methods.set(key, shapeOfMethod(c, f));
		return methods.get(key);
	}

	/**
	 * @param o An object or a class of the host.
	 * @param f One of its functions.
	 * @param fun That, read as a value.
	 * @return It as a script calls it, which for one with a rest argument puts the arguments in a list.
	 */
	public static function asValue(o:Dynamic, f:String, fun:Dynamic):Dynamic {
		var shape:Null<Shape> = shapeFor(o, f);
		if (shape == null || !shape.gathers)
			return fun;
		return Reflect.makeVarArgs((args:Array<Dynamic>) -> hxscript.proxy.ReflectProxy.callMethod(o, fun, fit(shape, args, null, null)));
	}

	/** Reads the names of the methods that have a shape. */
	static function collect():Void {
		named = new Map();
		for (info in TypeCollection.main.types.all)
			if (info.methodSkip != null)
				for (name => shape in info.methodSkip) {
					var gathers:Bool = shape.indexOf('...') >= 0;
					named.set(name, gathers || named.get(name) == true);
					isGathering = isGathering || gathers;
				}

		for (info in TypeCollection.main.types.all)
			if (info.functionLists != null)
				for (key in info.functionLists.keys())
					if (key.indexOf('(') > 0)
						listing.set(key.substr(0, key.indexOf('(')), true);
	}

	/**
	 * @param f The name of a method, or `new`.
	 * @return Whether some class of the host has one that takes functions in a way HashLink has to be told of.
	 */
	public static inline function lists(f:String):Bool {
		#if hl
		return isListing(f);
		#else
		return false;
		#end
	}

	/** See `lists`. */
	static function isListing(f:String):Bool {
		if (named == null)
			collect();
		return listing.exists(f);
	}

	/**
	 * @param cl A class of the host.
	 * @return Whether its constructor takes functions in a way HashLink has to be told of.
	 */
	public static function listsNew(cl:Dynamic):Bool {
		#if hl
		if (!isListing('new'))
			return false;
		var infos:Null<Array<TypeInfo>> = TypeCollection.main.fromCompilePath(Type.getClassName(cl));
		var held:Null<Map<String, String>> = infos == null || infos.length == 0 ? null : infos[0].functionLists;
		if (held != null)
			for (key in held.keys())
				if (key.substr(0, 4) == 'new(')
					return true;
		#end
		return false;
	}

	/**
	 * @param f The name of a method.
	 * @return Whether some class of the host has one of that name that takes a rest argument.
	 */
	public static function gathers(f:String):Bool {
		if (named == null)
			collect();
		return isGathering && named.get(f) == true;
	}

	/** @return The shape of a method where the class nearest to an object's own recorded one, or null. */
	static function shapeOfMethod(c:Class<Dynamic>, f:String):Null<Shape> {
		while (c != null) {
			var infos:Array<TypeInfo> = TypeCollection.main.fromCompilePath(Type.getClassName(c));
			var skips:Null<Map<String, String>> = infos == null ? null : infos[0].methodSkip;
			if (skips != null && skips.exists(f))
				return read(skips.get(f));

			c = Type.getSuperClass(c);
		}

		return null;
	}

	/**
	 * @param c A class of the host.
	 * @param f One of its static functions.
	 * @return What it takes first, as `TypeInfo.taken` has it, or null when no other class has a function of that name.
	 */
	public static function takenFirst(c:Class<Dynamic>, f:String):Null<String> {
		var infos:Null<Array<TypeInfo>> = TypeCollection.main.fromCompilePath(Type.getClassName(c));
		return infos == null || infos.length == 0 ? null : infos[0].taken?.get(f);
	}

	/**
	 * @param c A class of the host.
	 * @param f One of its static functions.
	 * @param v A value.
	 * @return Whether the function may be called with it first, as a `using` would.
	 */
	public static function takesFirst(c:Class<Dynamic>, f:String, v:Dynamic):Bool {
		var key:Null<String> = takenFirst(c, f);
		return key == null || accepts(key, AbstractTools.underlying(v));
	}

	/**
	 * Walks parameters and arguments together, the way the compiler does.
	 *
	 * @param shape The parameters.
	 * @param args The arguments as the call wrote them.
	 * @param caller What makes the call, or null.
	 * @param place Where the call is written, or null when nothing can say that.
	 * @return The placed arguments, or the ones given when the walk did not account for all of them.
	 */
	static function fit(shape:Shape, args:Array<Dynamic>, caller:Null<Interp>, place:Dynamic):Array<Dynamic> {
		var out:Array<Dynamic> = [];
		var at:Int = 0;
		var skipped:Bool = false;

		for (i in 0...shape.opt.length) {
			if (shape.gathers && i == shape.opt.length - 1) {
				out.push(args.slice(at));
				return out;
			}

			if (at >= args.length) {
				/** A required parameter with nothing left to give it: not a call this can place. */
				if (!shape.opt[i])
					return args;

				if (shape.key[i] == '@' && (caller != null || place != null)) {
					out.push(caller == null ? place : caller.posInfos());
					skipped = true;
				} else {
					out.push(null);
				}
				continue;
			}

			if (accepts(shape.key[i], AbstractTools.underlying(args[at]))) {
				out.push(args[at]);
				at++;
			} else if (shape.opt[i]) {
				out.push(shape.key[i] != '@' ? null : (caller == null ? place : caller.posInfos()));
				skipped = true;
			} else {
				return args;
			}
		}

		/**
		 * Arguments left over means the walk placed them somewhere they do not belong, whatever it
		 * did with the rest. Better the call the script wrote, and its own error.
		 */
		if (at < args.length)
			return args;

		return skipped ? out : args;
	}

	/**
	 * Whether a parameter of this type takes this value.
	 *
	 * Certain of a no, or it says yes: `null` fits anything and an untestable parameter takes
	 * anything.
	 *
	 * @param key The parameter's recorded type, empty for one that takes anything.
	 * @param v The argument.
	 * @return Whether the argument may be placed here.
	 */
	static function accepts(key:String, v:Dynamic):Bool {
		if (key.length == 0 || v == null)
			return true;

		switch (key) {
			case 'Int':
				return (v is Int);
			case 'Float' | 'Single':
				return (v is Float);
			case 'Bool':
				return (v is Bool);
			case 'String':
				return (v is String);
			case 'Array':
				return (v is Array);
			case '@':
				return Type.typeof(v).match(TObject) && Reflect.hasField(v, 'lineNumber');
			case '()':
				return Reflect.isFunction(v);
			case 'Class':
				return TypeTools.isClass(v) || v is ScriptedClass || v is ScriptedInterface;
			case 'Enum':
				return TypeTools.isEnumType(v) || v is ScriptedEnum;
			case 'EnumValue':
				return Reflect.isEnumValue(v);
			case 'Map':
				return (v is haxe.Constraints.IMap);
			case _ if (key.indexOf('/') > 0):
				return Lambda.exists(key.split('/'), one -> accepts(one, v));
			case _ if (key.charAt(0) == '{'):
				return hasAll(v, key.substring(1, key.length - 1));
			case _:
		}

		if (missing.exists(key))
			return true;

		var t:Dynamic = tested.get(key);

		if (t == null) {
			t = Type.resolveClass(key);

			if (t == null)
				t = Type.resolveEnum(key);

			if (t == null) {
				missing.set(key, true);
				return true;
			}

			tested.set(key, t);
		}

		return Std.isOfType(v, t);
	}

	/**
	 * @param v A value.
	 * @param names The fields of a structure, with `?` in front of those it may lack.
	 * @return Whether the value can be given for the structure. One that is none itself has to have every field.
	 */
	static function hasAll(v:Dynamic, names:String):Bool {
		if (v is Float || v is Bool || Reflect.isFunction(v) || Reflect.isEnumValue(v))
			return false;
		if (names.length == 0)
			return true;

		var isStructure:Bool = AbstractTools.isStructure(v);
		for (name in names.split(',')) {
			var isLeft:Bool = name.charAt(0) == '?';
			if (!(isLeft && isStructure) && TypeTools.lacks(v, isLeft ? name.substr(1) : name))
				return false;
		}
		return true;
	}

	/**
	 * @param name A class's compile path.
	 * @return Its constructor's parameters, or null when a call of it cannot be short in the middle.
	 */
	static function shapeOf(name:String):Null<Shape> {
		if (shapes.exists(name))
			return shapes.get(name);

		var shape:Null<Shape> = parse(name);
		shapes.set(name, shape);
		return shape;
	}

	/**
	 * @param name A class's compile path.
	 * @return What the build's type table recorded for its constructor, parsed, or null.
	 */
	static function parse(name:String):Null<Shape> {
		var infos:Array<TypeInfo> = TypeCollection.main.fromCompilePath(name);

		if (infos == null || infos.length == 0)
			return null;

		var written:Null<String> = infos[0].ctorSkip;
		return (written == null || written.length == 0) ? null : read(written);
	}

	/** @return A shape as the build's type table writes it, parsed. */
	static function read(written:String):Shape {
		var parts:Array<String> = written.split('|');
		var shape:Shape = new Shape();

		for (part in parts) {
			if (part.substr(0, 3) == '...') {
				shape.gathers = true;
				shape.opt.push(false);
				shape.key.push(part.substr(3));
				continue;
			}

			var optional:Bool = part.charAt(0) == '?';
			shape.opt.push(optional);
			shape.key.push(optional ? part.substr(1) : part);
		}

		return shape;
	}
}

/** The parameters of a constructor or a method: which are optional, and what each takes. */
private class Shape {
	/** Whether each parameter may be skipped. */
	public var opt:Array<Bool> = [];

	/** What each parameter takes, empty for one that takes anything. */
	public var key:Array<String> = [];

	/** Whether the last parameter takes all that is left, in a list. */
	public var gathers:Bool = false;

	public function new() {}
}
