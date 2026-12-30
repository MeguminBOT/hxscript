package hxscript.hl;

#if (hl && hxscript_hl)
import hxscript.error.ErrorKind;
import hxscript.error.InterpException;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.StdProxy;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Compiled;
import hxscript.runtime.Elements;

/**
 * What compiled code on HashLink asks for what its instructions cannot say.
 *
 * What takes values one by one is there for each number of them up to four, so that no list has to be made for those.
 */
@:keep
class Support {
	/** @return A regular expression. */
	public static function regex(pattern:String, flags:String):Dynamic {
		return new EReg(pattern, flags);
	}

	/** @return A new list. */
	public static function list0():Dynamic {
		var made:Array<Dynamic> = [];
		return made;
	}

	/** @return A new list. */
	public static function list1(a:Dynamic):Dynamic {
		var made:Array<Dynamic> = [a];
		return made;
	}

	/** @return A new list. */
	public static function list2(a:Dynamic, b:Dynamic):Dynamic {
		var made:Array<Dynamic> = [a, b];
		return made;
	}

	/** @return A new list. */
	public static function list3(a:Dynamic, b:Dynamic, c:Dynamic):Dynamic {
		var made:Array<Dynamic> = [a, b, c];
		return made;
	}

	/** @return A new list. */
	public static function list4(a:Dynamic, b:Dynamic, c:Dynamic, d:Dynamic):Dynamic {
		var made:Array<Dynamic> = [a, b, c, d];
		return made;
	}

	/** Puts something behind what a list made here has. */
	public static function add(list:Array<Dynamic>, v:Dynamic):Void {
		list.push(v);
	}

	/** @return An element of a list. */
	public static function element(list:Dynamic, at:Int):Dynamic {
		if (list == null)
			throw new InterpException(null, 'Null access to element $at');
		return Elements.take(list, at);
	}

	/** Puts something into a list. */
	public static function put(list:Dynamic, at:Int, v:Dynamic):Void {
		if (list == null)
			throw new InterpException(null, 'Null access to element $at');
		Elements.put(list, at, v);
	}

	/**
	 * Gives a structure a field that is of the type of what is in it, which the host may read or call it by.
	 *
	 * @param o The structure.
	 * @param hash The name of the field as HashLink has it.
	 * @param v What it holds.
	 */
	public static function hold(o:Dynamic, hash:Int, v:Dynamic):Void {
		hl.Api.setField(o, hash, v);
	}

	/** @return The texts of two values, one behind the other. */
	public static function joined(a:Dynamic, b:Dynamic):Dynamic {
		return StdProxy.string(a) + StdProxy.string(b);
	}

	/** @return A text the way HashLink asks an object for one. */
	public static function text(v:Dynamic):hl.Bytes {
		return @:privateAccess (v is String ? (v : String) : StdProxy.string(v)).bytes;
	}

	/** Raises the error of a field that is asked of nothing. */
	public static function missing(name:String):Void {
		throw new InterpException(null, 'Null access to field ' + name, null, ENullAccess(name));
	}

	/** @return Whether a value is a function that takes a number of arguments and can be called without its type. */
	static inline function takes(f:Dynamic, count:Int):Bool {
		var type:hl.Type = hl.Type.getDynamic(f);
		return type.kind == HFun && type.getArgsCount() == count && !Machine.isTurned(f);
	}

	/** @return What a function gives. */
	public static function call0(f:Dynamic):Dynamic {
		return takes(f, 0) ? f() : callAll(f, []);
	}

	/** @return What a function gives. */
	public static function call1(f:Dynamic, a:Dynamic):Dynamic {
		return takes(f, 1) ? f(a) : callAll(f, [a]);
	}

	/** @return What a function gives. */
	public static function call2(f:Dynamic, a:Dynamic, b:Dynamic):Dynamic {
		return takes(f, 2) ? f(a, b) : callAll(f, [a, b]);
	}

	/** @return What a function gives. */
	public static function call3(f:Dynamic, a:Dynamic, b:Dynamic, c:Dynamic):Dynamic {
		return takes(f, 3) ? f(a, b, c) : callAll(f, [a, b, c]);
	}

	/** @return What a function gives. */
	public static function call4(f:Dynamic, a:Dynamic, b:Dynamic, c:Dynamic, d:Dynamic):Dynamic {
		return takes(f, 4) ? f(a, b, c, d) : callAll(f, [a, b, c, d]);
	}

	/** @return What a function gives, which gets null for what it takes beyond the arguments. */
	public static function callAll(f:Dynamic, args:Array<Dynamic>):Dynamic {
		if (f == null)
			throw new InterpException(null, 'Null Function Pointer');
		return ReflectProxy.callMethod(null, Compiled.callee(f), args);
	}

	/** @return Whether a value is a list, whose methods have to be given what its elements are kept as. */
	static inline function isList(o:Dynamic):Bool {
		return o is hl.types.ArrayBase || o is hl.types.ArrayDyn;
	}

	/**
	 * @param o What a method is called on.
	 * @param name The method.
	 * @param at Its name as HashLink has it.
	 * @param reader The name of the function that reads a property of that name, as HashLink has it.
	 * @return It, or what stands in for it.
	 */
	static function method(o:Dynamic, name:String, at:Int, reader:Int):Dynamic {
		if (o == null || o is ICustomReflection)
			return Compiled.method(o, name);

		var read:Dynamic = hl.Api.getField(o, reader);
		var f:Dynamic = read == null ? hl.Api.getField(o, at) : read();
		return Reflect.isFunction(f) ? f : @:privateAccess Compiled.standIn(o, name);
	}

	/** @return What a method gives that is called by its name. See `method`. */
	public static function invoke0(o:Dynamic, name:String, at:Int, reader:Int):Dynamic {
		return call0(method(o, name, at, reader));
	}

	/** @return What a method gives that is called by its name. See `method`. */
	public static function invoke1(o:Dynamic, name:String, at:Int, reader:Int, a:Dynamic):Dynamic {
		return isList(o) ? invokeAll(o, name, at, reader, [a]) : call1(method(o, name, at, reader), a);
	}

	/** @return What a method gives that is called by its name. See `method`. */
	public static function invoke2(o:Dynamic, name:String, at:Int, reader:Int, a:Dynamic, b:Dynamic):Dynamic {
		return isList(o) ? invokeAll(o, name, at, reader, [a, b]) : call2(method(o, name, at, reader), a, b);
	}

	/** @return What a method gives that is called by its name. See `method`. */
	public static function invoke3(o:Dynamic, name:String, at:Int, reader:Int, a:Dynamic, b:Dynamic, c:Dynamic):Dynamic {
		return isList(o) ? invokeAll(o, name, at, reader, [a, b, c]) : call3(method(o, name, at, reader), a, b, c);
	}

	/** @return What a method gives that is called by its name. See `method`. */
	public static function invoke4(o:Dynamic, name:String, at:Int, reader:Int, a:Dynamic, b:Dynamic, c:Dynamic, d:Dynamic):Dynamic {
		return isList(o) ? invokeAll(o, name, at, reader, [a, b, c, d]) : call4(method(o, name, at, reader), a, b, c, d);
	}

	/** @return What the method `push` gives, which most often is the one of a list. See `method`. */
	public static function push(o:Dynamic, v:Dynamic, at:Int, reader:Int):Dynamic {
		return o is hl.types.ArrayDyn ? Elements.push(o, v) : invoke1(o, 'push', at, reader, v);
	}

	/** @return What a method gives that is called by its name. See `method`. */
	public static function invokeAll(o:Dynamic, name:String, at:Int, reader:Int, args:Array<Dynamic>):Dynamic {
		var f:Dynamic = method(o, name, at, reader);
		if (isList(o))
			Elements.fitArguments(o, name, args);
		return callAll(f, args);
	}

	/** @return A new object of a class of the host. */
	public static function make(type:Dynamic, args:Array<Dynamic>):Dynamic {
		return TypeProxy.createInstance(type, args);
	}

	/** @return What a class of the host answers for a method that a script's class has overridden. */
	public static function inherited(self:Dynamic, type:hl.BaseType.Class, name:String, args:Array<Dynamic>):Dynamic {
		return callAll(Loader.superMethod(type.__type__, self, name), args);
	}

	/** Runs the constructor of a class of the host on an object of a script's class that extends it. */
	public static function begin(self:Dynamic, type:hl.BaseType.Class, args:Array<Dynamic>):Void {
		if (type.__constructor__ != null)
			ReflectProxy.callMethod(null, hl.Api.noClosure(type.__constructor__), [self].concat(args));
	}

	/** @return A value as what the host takes it for, which declares it as a type of its own. */
	public static function own(v:Dynamic, type:Own):Dynamic {
		return v == null ? null : Machine.castTo(v, type.type);
	}
}

/** A type of the host in a form that compiled code can hold. */
class Own {
	/** The type. */
	public var type(default, null):hl.Type;

	/** @param type The type. */
	public function new(type:hl.Type) {
		this.type = type;
	}
}
#end
