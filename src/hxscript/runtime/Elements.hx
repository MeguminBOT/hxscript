package hxscript.runtime;

#if hl
import hl.Api;
import hl.NativeArray;
import hl.Type;
import hl.types.ArrayBase;
import hl.types.ArrayDyn;
import hl.types.ArrayObj;
import hxscript.macro.Closures;
import hxscript.types.AbstractTools;
import hxscript.types.TypeCollection;

/**
 * What a script puts into an array of the host on HashLink.
 *
 * The array keeps its elements by the type the host declared, the host's code reads them as that without looking, and
 * most ways of storing one do not look either.
 */
@:access(hl.types.ArrayBase)
@:access(hl.types.ArrayDyn)
@:access(hl.types.ArrayObj)
class Elements {
	/** The element types met so far whose text was needed. */
	static var types:Array<Type> = [];

	/** Their texts, as HashLink writes them. */
	static var texts:Array<String> = [];

	/** The names of the host's fields that hold an array of functions in some class, or null until one is asked for. */
	static var lists:Null<Map<String, Bool>> = null;

	/** The functions turned into another type last, and beside each what it was turned into. */
	static var turned:Array<Dynamic> = [];

	/** Where the next one goes. */
	static var turn:Int = 0;

	/** How many of them are kept. */
	static inline var KEPT:Int = 256;

	/**
	 * Gives an array read from a field of the host its element type back, when it is one of functions that lost it by
	 * growing.
	 *
	 * @param o The object or class the field was read from.
	 * @param f The field.
	 * @param v What it holds.
	 * @return The same.
	 */
	public static inline function read(o:Dynamic, f:String, v:Dynamic):Dynamic {
		if (v is ArrayBase || v is ArrayDyn)
			recall(o, f, v);
		return v;
	}

	/** The part of `read` for an array. */
	static function recall(o:Dynamic, f:String, v:Dynamic):Void {
		var own:Null<ArrayObj<Dynamic>> = objects(v);
		if (own == null || own.array.getType().kind != HDyn)
			return;

		var type:Null<Type> = declared(o, f);
		if (type != null)
			retype(own, type);
	}

	/**
	 * @param o An object or class of the host.
	 * @param f One of its fields.
	 * @return The element type when it was declared to hold an array of functions, or null.
	 */
	static function declared(o:Dynamic, f:String):Null<Type> {
		var signature:Null<String> = signatureFor(o, f);
		if (signature == null || signature == Closures.REFERRING)
			return null;
		return #if hxscript_hl hxscript.hl.Machine.functionType(signature) #else Closures.described(signature) #end;
	}

	/** @return What `TypeInfo.functionLists` has for a field of the host, or for an argument of a function, or null. */
	static function signatureFor(o:Dynamic, f:String):Null<String> {
		if (lists == null) {
			lists = new Map();
			for (info in TypeCollection.main.types.all)
				if (info.functionLists != null)
					for (name in info.functionLists.keys())
						lists.set(name, true);
		}

		if (!lists.exists(f))
			return null;

		var c:Class<Dynamic> = (o is Class) ? o : std.Type.getClass(o);
		while (c != null) {
			var infos:Array<TypeInfo> = TypeCollection.main.fromCompilePath(std.Type.getClassName(c));
			var known:Null<Map<String, String>> = infos == null ? null : infos[0].functionLists;
			if (known != null && known.exists(f))
				return known.get(f);
			c = std.Type.getSuperClass(c);
		}

		return null;
	}

	/** Moves an array's elements to a storage of a type, each fitted to it. */
	static function retype(own:ArrayObj<Dynamic>, type:Type):Void {
		var typed:NativeArray<Dynamic> = allocate(type, own.array.length);
		for (i in 0...own.length)
			typed[i] = fit(own.array[i], type);

		own.array = typed;
	}

	/** An index no array reaches. */
	static inline var OUTSIDE:Int = 0x7FFFFFFF;

	/**
	 * Reads an element. Below the first there is none, and HashLink reads whatever is in memory there when the type of the
	 * array is not known.
	 *
	 * @param held The array.
	 * @param at Its index.
	 * @return The element, or what an array of its type answers past its end.
	 */
	public static inline function take(held:Dynamic, at:Dynamic):Dynamic {
		var pos:Int = at;
		return held[pos < 0 ? OUTSIDE : pos];
	}

	/**
	 * Stores an element.
	 *
	 * @param held The array.
	 * @param at Its index.
	 * @param v The value.
	 */
	public static function put(held:Dynamic, at:Dynamic, v:Dynamic):Void {
		var pos:Int = at;
		if (pos < 0)
			throw 'Invalid array index $pos';

		var own:Null<ArrayObj<Dynamic>> = objects(held);
		if (own == null || own.array.getType().kind == HDyn) {
			held[pos] = own == null ? AbstractTools.underlying(v) : v;
			return;
		}

		var fitting:Dynamic = fit(AbstractTools.underlying(v), own.array.getType());
		if (pos >= own.length)
			own.__expand(pos);
		own.array[pos] = fitting;
	}

	/** Puts something in the places of null in an array that keeps anything, see `Gaps.close`. */
	public static function close(held:Dynamic, blank:Dynamic, isWhole:Bool):Void {
		var own:Null<ArrayObj<Dynamic>> = objects(held);
		if (own == null || own.array.getType().kind != HDyn)
			return;

		var isNumber:Bool = Numbers.kind(blank) != Numbers.NONE;
		for (i in 0...own.length) {
			var v:Dynamic = own.array[i];
			switch (hl.Type.getDynamic(v).kind) {
				case HVoid: own.array[i] = blank;
				case HF64 | HF32 | HBool if (isWhole): own.array[i] = Numbers.toInt(v);
				case HBool if (isNumber): own.array[i] = Numbers.toFloat(v);
				case _:
			}
		}
	}

	/**
	 * Counts where a search starts from the end where it is negative, which HashLink leaves out for some arrays.
	 *
	 * @param held The array.
	 * @param args What `indexOf` is called with, changed in place.
	 */
	static function startOf(held:Dynamic, args:Array<Dynamic>):Void {
		var from:Null<Int> = args.length > 1 ? args[1] : null;
		if (from != null && from < 0)
			args[1] = from + (held.length : Int) < 0 ? 0 : from + (held.length : Int);
	}

	/**
	 * Fits what a method of an array is about to store, or to look for.
	 *
	 * @param held The array.
	 * @param method The method.
	 * @param args What it is called with, changed in place.
	 */
	public static function fitArguments(held:Dynamic, method:String, args:Array<Dynamic>):Void {
		var at:Int = switch (method) {
			case 'push' | 'unshift' | 'remove' | 'contains' | 'indexOf' | 'lastIndexOf': 0;
			case 'insert': 1;
			case _: return;
		}

		if (method == 'indexOf')
			startOf(held, args);

		var own:Null<ArrayObj<Dynamic>> = at < args.length ? objects(held) : null;
		if (own == null || own.array.getType().kind == HDyn)
			return;

		if (at == 1 || method == 'push' || method == 'unshift')
			args[at] = fit(args[at], own.array.getType());
		else if (own.array.getType().kind == HFun)
			args[at] = lookedFor(args[at]);
	}

	/** Puts something behind what a list has, and answers how much that is. */
	public static function push(held:ArrayDyn, v:Dynamic):Int {
		var own:Null<ArrayObj<Dynamic>> = objects(held);
		var type:Null<Type> = own == null ? null : own.array.getType();
		return held.push(type == null || type.kind == HDyn ? v : fit(v, type));
	}

	/** @return The function a script's one was turned into when it was put in an array, or itself when it was not. */
	static function lookedFor(v:Dynamic):Dynamic {
		var i:Int = 0;
		while (i < turned.length) {
			if (turned[i] == v)
				return turned[i + 1];
			i += 2;
		}
		return v;
	}

	/**
	 * Turns a function into one the host can call as a type. The same function comes out the same, so that it is found
	 * again in an array.
	 *
	 * @param v The function.
	 * @param type The type.
	 * @return It as that type, or null when there is no cast for it.
	 */
	static function turnInto(v:Dynamic, type:Type):Dynamic {
		var signature:String = signatureOf(textOf(type));
		var given:Type = Type.getDynamic(v);
		if (signature.indexOf('?') < 0 && given.getArgsCount() >= 0 && signatureOf(textOf(given)) == signature)
			return v;

		var before:Dynamic = lookedFor(v);
		if (before != v && Type.getDynamic(before).safeCast(type))
			return before;

		var made:Dynamic = #if hxscript_hl hxscript.hl.Machine.castTo(v, type) #else Closures.typed(signature, v) #end;
		if (made != null)
			keep(v, made);
		return made;
	}

	/** Remembers what a function was turned into. */
	static function keep(v:Dynamic, made:Dynamic):Void {
		turned[turn] = v;
		turned[turn + 1] = made;
		turn = (turn + 2) % (KEPT * 2);
	}

	/**
	 * Gives an array a script made the element type of the field of the host it is put in: the declared one for functions,
	 * else that of the array it replaces.
	 *
	 * @param made The script's array.
	 * @param o The object or class with the field.
	 * @param f The field.
	 */
	public static function fitArray(made:ArrayDyn, o:Dynamic, f:String):Void {
		var own:Null<ArrayObj<Dynamic>> = made.allowReinterpret ? objects(made) : null;
		if (own == null || own.array.getType().kind != HDyn)
			return;

		var type:Null<Type> = declared(o, f);
		if (type == null) {
			var before:Null<ArrayObj<Dynamic>> = objects(Reflect.field(o, f));
			type = before == null ? null : before.array.getType();
		}

		if (type != null && type.kind != HDyn)
			retype(own, type);
	}

	/**
	 * Gives the arrays of functions a script hands to a function of the host the element type that one declares, and lets
	 * functions take the references that one hands them.
	 *
	 * @param o The object, or the class for a static function and the constructor.
	 * @param f The function, `new` for the constructor.
	 * @param args What it is called with.
	 */
	public static function fitLists(o:Dynamic, f:String, args:Array<Dynamic>):Void {
		for (i => arg in args) {
			if (Reflect.isFunction(arg)) {
				args[i] = fitFunction(arg, o, '$f($i');
				continue;
			}

			var own:Null<ArrayObj<Dynamic>> = (arg is ArrayDyn) ? objects(arg) : null;
			if (own == null || own.array.getType().kind != HDyn || !isOfFunctions(own))
				continue;

			var type:Null<Type> = declared(o, '$f($i');
			if (type != null)
				retype(own, type);
		}
	}

	/**
	 * @param v A function of a script.
	 * @param o The object or class it is given to.
	 * @param f The field it is put in, or the argument, see `TypeInfo.functionLists`.
	 * @return What to give: one that opens references where the host hands over some. The same function comes out the same.
	 */
	public static function fitFunction(v:Dynamic, o:Dynamic, f:String):Dynamic {
		if (signatureFor(o, f) != Closures.REFERRING)
			return v;

		var before:Dynamic = lookedFor(v);
		if (before != v && Type.getDynamic(before).getArgsCount() < 0)
			return before;

		var made:Dynamic = Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic {
			for (i => arg in args)
				args[i] = opened(arg);
			return Wide.run(null, v, args);
		});
		keep(v, made);
		return made;
	}

	/** @return What a reference to a number leads to, and any other value as it is. */
	static function opened(v:Dynamic):Dynamic {
		var type:Type = Type.getDynamic(v);
		if (v == null || type.kind != HRef)
			return v;
		if (type == Type.get((null : hl.Ref<Int>))) {
			var whole:hl.Ref<Int> = v;
			return whole.get();
		}
		if (type == Type.get((null : hl.Ref<Bool>))) {
			var truth:hl.Ref<Bool> = v;
			return truth.get();
		}
		if (type == Type.get((null : hl.Ref<Single>))) {
			var short:hl.Ref<Single> = v;
			return short.get();
		}
		var number:hl.Ref<Float> = v;
		return number.get();
	}

	/** @return Whether nothing but functions is in an array. */
	static function isOfFunctions(own:ArrayObj<Dynamic>):Bool {
		for (i in 0...own.length)
			if (own.array[i] != null && !Reflect.isFunction(own.array[i]))
				return false;
		return true;
	}

	@:hlNative("std", "alloc_array") static function allocate(type:Type, length:Int):NativeArray<Dynamic> {
		return null;
	}

	/** @return The storage of an array that keeps its elements as objects, or null for a value that is not one. */
	static function objects(held:Dynamic):Null<ArrayObj<Dynamic>> {
		var inner:Dynamic = (held is ArrayDyn) ? (held : ArrayDyn).array : held;
		return (inner is ArrayBase && (inner : ArrayBase).isArrayObj()) ? inner : null;
	}

	/**
	 * @param v A value.
	 * @param type The type of the elements.
	 * @return It as such an element.
	 * @throws String When it is not one, as HashLink says it.
	 */
	static function fit(v:Dynamic, type:Type):Dynamic {
		if (v == null)
			return null;

		var kind:hl.Type.TypeKind = Type.getDynamic(v).kind;

		switch (type.kind) {
			case HVirtual if (kind == HObj || kind == HDynObj || kind == HVirtual):
				return v;

			case HNull:
				switch (textOf(type)) {
					case 'null<i32>' if (v is Float):
						var whole:Int = Std.int(v);
						return whole;
					case 'null<f64>' if (v is Float):
						var number:Float = v;
						return number;
					case 'null<bool>' if (v is Bool):
						return v;
					case _:
				}

			case HFun if (kind == HFun && !Type.getDynamic(v).safeCast(type)):
				var made:Dynamic = turnInto(v, type);
				if (made != null)
					return made;

			case HObj if (v is ArrayDyn):
				var made:Dynamic = (v : ArrayDyn).__cast(type);
				if (made != null)
					return made;

			case _:
		}

		return Api.safeCast(v, type);
	}

	/** @return The text HashLink writes for a type, which it only tells when a value is not of it. */
	static function textOf(type:Type):String {
		for (i => known in types)
			if (known == type)
				return texts[i];

		var text:String = '';
		try {
			Api.safeCast(new Unfit(), type);
		} catch (e:haxe.Exception) {
			text = e.message.substr(e.message.indexOf(' to ') + 4);
		}

		types.push(type);
		texts.push(text);
		return text;
	}

	/**
	 * @param text The text of a function type, as in `(void (i32,String))`.
	 * @return The letters `Closures` knows its arguments and its result by, and `?` for a kind it has none for.
	 */
	static function signatureOf(text:String):String {
		var parts:Array<String> = [];
		var depth:Int = 0;
		var from:Int = 1;

		for (i in 1...text.length) {
			switch (StringTools.fastCodeAt(text, i)) {
				case '<'.code:
					depth++;
				case '>'.code | ')'.code if (depth > 0):
					depth--;
				case '('.code if (parts.length == 0 && depth == 0 && i > from):
					from = i + 1;
					parts.push(text.substring(1, i - 1));
				case '('.code:
					depth++;
				case ','.code | ')'.code if (depth == 0 && parts.length > 0):
					if (i > from)
						parts.push(text.substring(from, i));
					from = i + 1;
				case _:
			}
		}

		var returned:String = parts.shift() ?? '';
		var signature:StringBuf = new StringBuf();
		for (part in parts)
			signature.add(letterOf(part));

		signature.add(':');
		if (returned == 'String')
			signature.add('t');
		else if (returned.indexOf('hl.types.Array') == 0 || returned.indexOf('virtual<') == 0 || returned.indexOf('(') == 0)
			signature.add('?');
		else
			signature.add(letterOf(returned));

		return signature.toString();
	}

	/** @return The letter of a type a function takes or returns, an object of any kind being one and the same. */
	static function letterOf(text:String):String {
		return switch (text) {
			case 'void': 'v';
			case 'i32': 'i';
			case 'f64': 'f';
			case 'f32': 's';
			case 'bool': 'b';
			case 'i8' | 'i16' | 'i64' | 'bytes' | 'array' | 'type' | 'guid': '?';
			case _ if (text.indexOf('ref<') == 0 || text.indexOf('packed<') == 0): '?';
			case _: 'd';
		}
	}
}

/** What no host array holds. */
private class Unfit {
	public function new() {}
}
#end
