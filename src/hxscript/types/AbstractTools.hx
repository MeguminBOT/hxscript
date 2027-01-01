package hxscript.types;

import haxe.Constraints.IMap;
import hxscript.error.Hint;
import hxscript.lib.stdlib.Abstracts;
import hxscript.runtime.Interp;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr.CType;

/** Helpers for the values of abstracts, which scripts hold in a box that says what they are of. */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedAbstract)
class AbstractTools {
	/**
	 * @param path The path of an abstract of the host.
	 * @return What scripts have for it, or null when it is none they can use.
	 */
	public static function resolve(path:String):Null<ScriptedAbstract> {
		var found:Null<IScriptedType> = Abstracts.resolve(path);
		return found is ScriptedAbstract ? cast found : null;
	}

	/** What `leave` answers where nothing an abstract declares leads to a type. */
	public static final NOWHERE:Dynamic = {isNowhere: true};

	/**
	 * Takes a value of an abstract for one of another type, by the way Haxe finds, see `Ways`: what the abstract is declared
	 * `to`, which hands over what lies underneath, or a method that gives the type. Then come a method that does not say what
	 * it gives, and another abstract it is declared `to`.
	 *
	 * @param box The value.
	 * @param t The type, which is no abstract, with full paths.
	 * @param reader Who knows the names in it.
	 * @return The value there, or `NOWHERE`.
	 */
	public static function leave(box:ScriptedAbstractValue, t:CType, reader:Interp):Dynamic {
		var owner:Null<ScriptedAbstract> = box.owner;
		if (owner == null || owner.to.length + owner.givers.length == 0)
			return NOWHERE;

		var way:Null<Way> = Ways.between(box.given == null ? owner.ways.self : Shapes.ofBox(box), t, owner, box.given, null, null, reader);
		if (way != null)
			return way.by == null ? box.boxed : owner.callField(box.boxed, way.by, []);

		for (giver in owner.givers)
			if (giver.gives == null) {
				var made:Dynamic = owner.callField(box.boxed, giver.name, []);
				if (made != null && reader.isOf(made, t))
					return made;
			}

		for (target in owner.to) {
			var on:Null<CType> = owner.leadsTo(target, box.given);
			var under:Null<ScriptedAbstractValue> = on == null || owner.isNamedBy(on) ? null : owner.impl.interp.madeOf(box.boxed, on);
			var made:Dynamic = under == null ? NOWHERE : leave(under, t, reader);
			if (made != NOWHERE)
				return made;
		}
		return NOWHERE;
	}

	/**
	 * Opens a value of an abstract toward a type it declares itself convertible to.
	 *
	 * @param e The boxed value.
	 * @param path The full path of the type.
	 * @return The opened value, or null when the abstract declares no route to that type.
	 */
	public static function openTo(e:AbstractValue, path:String):Dynamic {
		if (!(e is ScriptedAbstractValue))
			return e.resolveTo(path);

		var box:ScriptedAbstractValue = cast e;
		var made:Dynamic = box.owner == null ? NOWHERE : leave(box, CTPath(path.split('.'), null), box.owner.impl.interp);
		return made == NOWHERE ? null : made;
	}

	/**
	 * Names the type of a value.
	 *
	 * @param v The value to name.
	 * @return The type name, or `'unknown'` if it can't be determined.
	 */
	public static function resolveName(v:Dynamic):String {
		if (v is ScriptedAbstractValue) {
			var owner:ScriptedAbstract = (cast v : ScriptedAbstractValue).owner;
			if (owner != null)
				return owner.path;
		}

		var vv:Dynamic = v;
		switch (Type.typeof(v)) {
			case TInt:
				return 'Int';
			case TFloat:
				return 'Float';
			case TBool:
				return 'Bool';
			case TObject:
				if (v is Enum)
					return Type.getEnumName(v);
			case TClass(c):
				vv = c;
			case TEnum(e):
				return Type.getEnumName(e);
			default:
				return 'unknown';
		}

		if (vv != null) {
			var name:String = Type.getClassName(vv);
			if (name != null)
				return name;
		}

		return 'unknown';
	}

	/**
	 * Lists an enum abstract's constructor names.
	 *
	 * @param a The enum abstract.
	 * @return The constructor names.
	 * @throws String If `a` is not an enum abstract.
	 */
	public static function getEnumConstructs(a:ScriptedAbstract):Array<String> {
		if (a == null || !a.isEnum)
			throw '$a is not an enum abstract';
		return a.constants.copy();
	}

	/**
	 * Constructs an enum-abstract value by constructor name.
	 *
	 * @param a The enum abstract.
	 * @param n The constructor name.
	 * @return The wrapped value, or null when it has no such constructor.
	 * @throws String If `a` is not an enum abstract.
	 */
	public static function createEnum(a:ScriptedAbstract, n:String):AbstractValue {
		return getEnumConstructs(a).contains(n) ? a.boxOf(a.reflectGetField(n)) : null;
	}

	/**
	 * Constructs an enum-abstract value by constructor index.
	 *
	 * @param a The enum abstract.
	 * @param i The constructor index.
	 * @return The wrapped value, or null when it has no such constructor.
	 * @throws String If `a` is not an enum abstract.
	 */
	public static function createEnumIndex(a:ScriptedAbstract, i:Int):AbstractValue {
		return createEnum(a, getEnumConstructs(a)[i]);
	}

	/**
	 * The method implementing `op` for a wrapped abstract, as recorded from its `@:op` metadata.
	 *
	 * @param v The value, which may or may not be an abstract.
	 * @param op The operator symbol, for example `+`.
	 * @return The method name to call on `v`, or null if `v` is not an abstract or declares no such operator.
	 */
	public static function opMethod(v:Dynamic, op:String):Null<String> {
		return v is ScriptedAbstractValue ? (cast v : ScriptedAbstractValue).owner.ops.get(op) : null;
	}

	/**
	 * Whether an abstract forwards a field to the value it boxes, per its `@:forward` metadata.
	 *
	 * @param v The value, which may or may not be an abstract.
	 * @param field The field name.
	 * @return True if reading `field` should fall through to the boxed value.
	 */
	public static function forwards(v:Dynamic, field:String):Bool {
		return v is ScriptedAbstractValue && (cast v : ScriptedAbstractValue).owner.forwards(field);
	}

	/**
	 * Unwraps a wrapped abstract to the value it boxes; anything else passes through.
	 *
	 * @param v The value.
	 * @return The underlying value.
	 */
	public static inline function underlying(v:Dynamic):Dynamic {
		return (v is AbstractValue) ? v.__a : v;
	}

	/** Whether an array or a map made by a script has held a value in its box so far. */
	public static var nested:Bool = false;

	/**
	 * Whether the field that is read next is read for a script, which gets a value of an abstract in its box. Everybody else
	 * gets what is underneath, as from Haxe's own `Reflect`.
	 */
	public static var keepsBox:Bool = false;

	/** @return What `keepsBox` says, which no longer holds for the read after this one. */
	public static inline function takesBox():Bool {
		var was:Bool = keepsBox;
		keepsBox = false;
		return was;
	}

	/**
	 * @param v What a script gives to the host.
	 * @return It without a box, around it or inside.
	 */
	public static function opened(v:Dynamic):Dynamic {
		if (v is AbstractValue)
			return v.__a;
		if (nested && v != null)
			openInside(v);
		return v;
	}

	/**
	 * Takes the boxes off what an array, a map or a structure holds, on its way to compiled code.
	 *
	 * @param v The value.
	 * @param depth How many more values inside each other are looked into.
	 */
	public static function openInside(v:Dynamic, depth:Int = 3):Void {
		if (#if hl v is hl.types.ArrayDyn #else v is Array #end) {
			var list:Array<Dynamic> = v;
			for (i in 0...list.length) {
				var held:Dynamic = list[i];
				if (held is AbstractValue)
					list[i] = held.__a;
				else if (depth > 0 && held != null)
					openInside(held, depth - 1);
			}
		} else if (v is IMap) {
			var map:IMap<Dynamic, Dynamic> = v;
			for (key in [for (key in map.keys()) key]) {
				var held:Dynamic = map.get(key);
				if (held is AbstractValue)
					map.set(key, held.__a);
				else if (depth > 0 && held != null)
					openInside(held, depth - 1);
			}
		} else if (isStructure(v)) {
			for (name in Reflect.fields(v)) {
				var held:Dynamic = Reflect.field(v, name);
				if (held is AbstractValue)
					Reflect.setField(v, name, held.__a);
				else if (depth > 0 && held != null)
					openInside(held, depth - 1);
			}
		}
	}

	/** @return Whether a value is a structure rather than an object of a class. */
	public static function isStructure(v:Dynamic):Bool {
		return Type.typeof(v) == TObject && !(v is Class) && !(v is Enum);
	}

	/**
	 * @param held A value of an abstract.
	 * @param v A value that is of none.
	 * @return The second as one of the same abstract when it becomes one by itself, else as it is.
	 */
	public static function alike(held:AbstractValue, v:Dynamic):Dynamic {
		if (!(held is ScriptedAbstractValue))
			return v;

		var owner:ScriptedAbstract = (cast held : ScriptedAbstractValue).owner;
		if (owner.accepts(v))
			return owner.fromValue(v);

		var kind:Dynamic = Type.getClass(v);
		var under:Dynamic = underlying(held);
		var isAlike:Bool = kind == null ? isKept(v) && Type.enumEq(Type.typeof(v), Type.typeof(under)) : !(v is String || v is Array)
			&& kind == Type.getClass(under);
		return isAlike ? owner.boxOf(v) : v;
	}

	/** @return Whether a value is of a type the platform keeps values of without a class, as `haxe.Int64` can be. */
	public static function isKept(v:Dynamic):Bool {
		return switch (Type.typeof(v)) {
			case TUnknown | TClass(_): true;
			case _: false;
		}
	}

	/**
	 * Tests whether a value is a wrapped abstract.
	 *
	 * @param o The value.
	 * @return True if `o` is an `AbstractValue`.
	 */
	public static function isAbstract(o:Dynamic):Bool {
		return (o is AbstractValue);
	}
}
