package hxscript.types;

import haxe.Constraints.IMap;
import haxe.ds.ObjectMap;
import hxscript.Module;
import hxscript.lib.stdlib.Abstracts;
import hxscript.proxy.TypeProxy;

/**
 * What `@:snapshot` statics held in the world before, for the one that takes its place.
 *
 * Most of it goes over as it is. A type of a script, a value of an enum and one of an abstract are of the world they were
 * made in, so what the new world declares under the same name takes their place, also in a list, a map or a structure.
 */
@:access(hxscript.types.ScriptedEnum)
@:access(hxscript.types.ScriptedEnumValue)
class Snapshot {
	/** The world that takes it, or null. */
	var world:Null<Environment>;

	/**
	 * Whether something was met the new world has nothing for: an object of a script's class, which stays one of the class
	 * as it was, or what a script no longer declares.
	 */
	public var isForeign(default, null):Bool = false;

	/** Whether compiled code takes it, which has what lies underneath a value of an abstract. */
	var isOpening:Bool;

	/** What was looked into so far. */
	var met:ObjectMap<Dynamic, Bool> = new ObjectMap();

	/**
	 * @param world The world that takes what was kept, or null for a module that has none.
	 * @param isOpening Whether compiled code takes it.
	 */
	public function new(world:Null<Environment>, isOpening:Bool = false) {
		this.world = world;
		this.isOpening = isOpening;
	}

	/**
	 * @param path The path of a class.
	 * @param name One of its statics.
	 * @return Whether something was kept of it.
	 */
	public static function has(path:String, name:String):Bool {
		return Module.snapshots.get(path)?.exists(name) == true;
	}

	/**
	 * @param path The path of a class.
	 * @param name One of its statics.
	 * @param v What to keep of it, as a script reads it.
	 */
	public static function keep(path:String, name:String, v:Dynamic):Void {
		var fields:Map<String, Dynamic> = Module.snapshots.get(path) ?? [];
		fields.set(name, v);
		Module.snapshots.set(path, fields);
	}

	/**
	 * @param path The path of a class.
	 * @param name One of its statics, of which something was kept.
	 * @return That, for the new world.
	 */
	public function of(path:String, name:String):Dynamic {
		return taken(Module.snapshots.get(path).get(name));
	}

	/**
	 * @param type A class that is about to be compiled, or was just now.
	 * @param name One of its statics.
	 * @return What it goes on with: what it holds already, or else what one marked `@:snapshot` held in the world before.
	 */
	public function before(type:ScriptedClass, name:String):Dynamic {
		return type.lacks(name) ? of(type.path, name) : taken(@:privateAccess type.__vars.get(name).r);
	}

	/**
	 * @param v What was held.
	 * @return It for the new world. A list, a map or a structure stays the same one.
	 */
	function taken(v:Dynamic):Dynamic {
		if (isPlain(v))
			return v;
		if (v is ScriptedAbstractValue)
			return box(cast v);
		if (v is ScriptedEnumValue || Reflect.isEnumValue(v))
			return value(v);
		if (v is IScriptedType)
			return named((cast v : IScriptedType).path, v);
		if (TypeTools.isClass(v))
			return named(Type.getClassName(v), v);
		if (v is Enum)
			return named(Type.getEnumName(v), v);
		if (v is AbstractValue || Reflect.isFunction(v) || met.exists(v))
			return v;

		met.set(v, true);
		inside(v);
		return v;
	}

	/** @return What a script of the new world declares under a path, or else the library as a script, ready to be used, or null. */
	function declared(path:String):Null<IScriptedType> {
		var type:Null<IScriptedType> = world?.resolve(path) ?? Abstracts.resolve(path);
		if (type == null || type.module == null || type.initialized || type.initializing || type.failed)
			return type;

		if (!type.module.starting && !type.module.started)
			type.module.start(world);
		type.module.startType(world, type);
		return type;
	}

	/** @return Whether a value is the same in every world. */
	static inline function isPlain(v:Dynamic):Bool {
		return v == null || v is String || v is Float || v is Bool;
	}

	/** Goes through what something holds. */
	function inside(v:Dynamic):Void {
		if (v is IScriptedInstance) {
			var type:Null<ScriptedClass> = @:privateAccess (cast v : IScriptedInstance).__base;
			isForeign = isForeign || type == null || world?.resolve(type.path) != type;
		} else if (v is Array) {
			var list:Array<Dynamic> = cast v;
			for (i in 0...list.length)
				if (!isPlain(list[i]))
					list[i] = taken(list[i]);
		} else if (v is IMap) {
			var map:IMap<Dynamic, Dynamic> = cast v;
			for (pair in [for (key => held in map) {key: key, held: held}]) {
				if (isPlain(pair.key) && isPlain(pair.held))
					continue;
				if (!isPlain(pair.key))
					map.remove(pair.key);
				map.set(taken(pair.key), taken(pair.held));
			}
		} else if (v is List) {
			var list:List<Dynamic> = cast v;
			var all:Array<Dynamic> = [for (one in list) one];
			list.clear();
			for (one in all)
				list.add(taken(one));
		} else {
			var type:Null<Class<Dynamic>> = Type.getClass(v);
			if (type == null) {
				for (name in Reflect.fields(v)) {
					var held:Dynamic = Reflect.field(v, name);
					if (!isPlain(held))
						Reflect.setField(v, name, taken(held));
				}
				return;
			}

			while (type != null && !isForeign) {
				isForeign = world?.resolve(Type.getClassName(type)) is ScriptedClass;
				type = Type.getSuperClass(type);
			}
		}
	}

	/** @return The type of the new world with the path of one, or that one when a script has none there. */
	function named(path:String, v:Dynamic):Dynamic {
		var type:Null<IScriptedType> = declared(path);
		if (type != null)
			return TypeProxy.inForce(type, world);
		isForeign = isForeign || v is IScriptedType;
		return v;
	}

	/** @return A value of an abstract, of that of the new world. */
	function box(v:ScriptedAbstractValue):Dynamic {
		var held:Dynamic = taken(v.boxed);
		if (isOpening)
			return held;
		var type:Null<IScriptedType> = v.owner == null ? null : declared(v.owner.path);
		if (type is ScriptedAbstract)
			return (cast type : ScriptedAbstract).boxOf(held).give(v.given);
		isForeign = true;
		return v;
	}

	/** @return A value of an enum, of that of the new world. */
	function value(v:Dynamic):Dynamic {
		var own:Null<ScriptedEnumValue> = v is ScriptedEnumValue ? cast v : null;
		var made:Null<Enum<Dynamic>> = own == null ? Type.getEnum(v) : null;
		var path:Null<String> = own == null ? Type.getEnumName(made) : own.base?.path;
		var name:String = own == null ? Type.enumConstructor(v) : own.constructor;
		var args:Array<Dynamic> = own == null ? Type.enumParameters(v) : own.arguments ?? [];

		var type:Null<IScriptedType> = path == null ? null : declared(path);
		if (type is ScriptedEnum) {
			var of:ScriptedEnum = cast type;
			if (of.constructs.exists(name) && (of.constructs.get(name).arguments ?? []).length == args.length)
				return args.length == 0 ? of.constant(name) : of.make(name, [for (arg in args) taken(arg)]);
		}

		if (own != null || type != null) {
			isForeign = true;
			return v;
		}
		return Lambda.foreach(args, isPlain) ? v : Type.createEnum(made, name, [for (arg in args) taken(arg)]);
	}
}
