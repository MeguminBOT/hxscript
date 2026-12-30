package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.proxy.CoreType;
import hxscript.runtime.Interp;
import hxscript.runtime.Reference;
import hxscript.syntax.Expr;
import hxscript.types.IScriptedType;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedTypedef;
import hxscript.types.TypeCollection;
import hxscript.types.TypeTools;

/** What a name stands for outside of the function it is written in. */
enum Named {
	/** A member of the instance the function runs on. */
	NMember(holder:Shape, field:FieldDecl);

	/** A static of a script's class. */
	NStatic(holder:Shape, field:FieldDecl);

	/** A member of the class of the host underneath the script's class. */
	NHosted(name:String);

	/** A type. */
	NType(type:Dynamic);

	/** A static of a class of the host. */
	NField(type:Dynamic, name:String);

	/** A constructor of an enum. */
	NConstructor(type:Dynamic, name:String);

	/** Something the host has put into reach by its name. */
	NBound;
}

/** Finds what the names written in a class stand for, the way the interpreter finds them. */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.Construction)
class Names {
	/** The classes of the batch. */
	var world:World;

	/** The class the names are written in. */
	var shape:Shape;

	/** Whether they are written in a static. */
	var isStatic:Bool;

	/** The names in reach of the class. */
	var scope:Interp;

	/** What the names asked for so far stand for. */
	var known:Map<String, Null<Named>> = [];

	/**
	 * @param world The classes of the batch.
	 * @param shape The class the names are written in.
	 * @param isStatic Whether they are written in a static.
	 */
	public function new(world:World, shape:Shape, isStatic:Bool) {
		this.world = world;
		this.shape = shape;
		this.isStatic = isStatic;
		scope = shape.scope;
	}

	/**
	 * @param name A name that no local has.
	 * @return What it stands for, or null when nothing has it.
	 */
	public function find(name:String):Null<Named> {
		if (!known.exists(name))
			known.set(name, own(name) ?? (!isStatic && hosts(name) ? NHosted(name) : reached(name)));
		return known.get(name);
	}

	/**
	 * @param name A bare name that is used as a value, not in front of a dot.
	 * @return What it stands for: a constructor or a constant, when a type has the same name.
	 */
	public function value(name:String):Null<Named> {
		var found:Null<Named> = find(name);
		if (found == null || !found.match(NType(_)))
			return found;

		var beside:Dynamic = scope.imports.kept(name + Interp.BESIDE_TYPE);
		return beside == null ? found : named(beside);
	}

	/**
	 * @param name A name that no local has.
	 * @return The member of the own class it stands for, or of a base that is a script's too, or null.
	 */
	public function own(name:String):Null<Named> {
		if (!isStatic) {
			var holder:Null<Shape> = shape.holderOf(name);
			if (holder != null)
				return NMember(holder, holder.members.get(name));
		}

		if (name != 'new' && shape.statics.exists(name))
			return NStatic(shape, shape.statics.get(name));

		return null;
	}

	/** @return Whether the class of the host underneath has a member of that name. */
	public function hosts(name:String):Bool {
		if (shape.host == null)
			return false;

		var bridge:Dynamic = shape.type.hostBase;
		if (bridge == null)
			return Type.getInstanceFields(shape.host).contains(name);
		var members:Null<Map<String, Bool>> = hxscript.types.Construction.membersOf(bridge);
		return members != null && members.exists(name);
	}

	/**
	 * @param name A name.
	 * @return What it stands for when the class has nothing of that name, or null.
	 */
	public function reached(name:String):Null<Named> {
		var held:Dynamic = scope.imports.kept(name);
		if (held != null)
			return named(held);
		if (scope.imports.exists(name))
			throw new Unsupported('Module $name does not define type $name');

		held = world.statics.get(name);
		if (held != null)
			return named(held);

		if (scope.variables.exists(name))
			return bound(name, scope.variables.kept(name));
		if (scope.parent != null && scope.parentFields.exists(name))
			throw new Unsupported('$name is reached through the parent of the script');

		held = scope.packageType(name);
		if (held != null)
			return named(held);
		if (scope.outer != null && scope.outer.isResolvable(name))
			return bound(name, scope.outer.imports.kept(name) ?? scope.outer.variables.kept(name));

		held = scope.borrowed(name);
		if (held != null)
			return named(held);
		if (world.promised.exists(name))
			return NBound;
		return Type.getClass(scope) != Interp && scope.isResolvable(name) ? bound(name, scope.resolve(name)) : null;
	}

	/** What the host has put into reach. A type is known now, everything else is asked for when it is used, if it may be. */
	function bound(name:String, held:Dynamic):Null<Named> {
		if (held is Reference || isType(held))
			return named(held);
		return world.isAsked || name == 'trace' || held is CoreType ? NBound : null;
	}

	/** @return Whether a value is a type. */
	public static function isType(held:Dynamic):Bool {
		return held is IScriptedType || TypeTools.isClass(held) || TypeTools.isEnumType(held);
	}

	/**
	 * @param held What a name leads to.
	 * @return What that is.
	 */
	function named(held:Dynamic):Named {
		if (!(held is Reference))
			return isType(held) ? NType(held) : NBound;

		return switch (cast(held, Reference)) {
			case RProperty(type, field): staticOf(type, field) ?? throw new Unsupported('$field is no field of ${TypeTools.pathOf(type)}');
			case REnumValue(type, at): NConstructor(type, type is ScriptedEnum ? (cast type : ScriptedEnum).constructNames()[at] : Type.getEnumConstructs(type)[at]);
			case _: throw new Unsupported('a name that stands for what a base class has');
		}
	}

	/**
	 * @param type A type.
	 * @param name A name written behind it.
	 * @return The static of it, or the variable or function of the module that is called like it, or null when there is
	 *         neither.
	 */
	public function staticOf(type:Dynamic, name:String):Null<Named> {
		return ownStatic(type, name) ?? ofModule(type, name);
	}

	/** @return A variable or function of the module a type is the main one of, or null. */
	function ofModule(type:Dynamic, name:String):Null<Named> {
		var fields:Dynamic = null;

		if (type is IScriptedType) {
			var main:IScriptedType = cast type;
			if (main.module != null && main.module.path == main.path)
				fields = main.module.moduleFields;
		} else if (TypeTools.isClass(type) || TypeTools.isEnumType(type))
			fields = scope.getFieldsClass(TypeTools.pathOf(type));

		return fields == null || fields == type ? null : ownStatic(fields, name);
	}

	/** @return The static of a type, or null when it has none of that name. */
	function ownStatic(type:Dynamic, name:String):Null<Named> {
		if (type is ScriptedTypedef)
			type = (cast type : ScriptedTypedef).alias;
		if (type == null)
			return null;

		if (type is ScriptedClass || type is ScriptedAbstract) {
			var holder:Shape = type is ScriptedClass ? world.shapeOf(cast type) : world.shapeOfAbstract(cast type);
			var field:Null<FieldDecl> = name == 'new' ? null : holder.statics.get(name);
			if (field != null)
				return NStatic(holder, field);
			return holder.of == null ? null : ownStatic(holder.of.staticOwner(name), name);
		}

		if (type is ScriptedEnum)
			return (cast type : ScriptedEnum).constructs.exists(name) ? NConstructor(type, name) : null;
		if (type is IScriptedType)
			return null;
		if (TypeTools.isEnumType(type))
			return Type.getEnumConstructs(type).indexOf(name) >= 0 ? NConstructor(type, name) : null;
		if (!TypeTools.isClass(type))
			return null;

		return hasStatic(type, name) ? NField(type, name) : null;
	}

	/** Whether a class of the host has a static, stored or behind accessors. hxcpp has some in `Math` that it does not list. */
	static function hasStatic(type:Class<Dynamic>, name:String):Bool {
		var fields:Array<String> = Type.getClassFields(type);
		return fields.indexOf(name) >= 0 || fields.indexOf('get_$name') >= 0 || fields.indexOf('set_$name') >= 0
			|| TypeCollection.constant(type, name) != null #if cpp || type == Math && Reflect.field(type, name) != null #end;
	}

	/**
	 * @param path The names of a path from its head on.
	 * @return The type that is, or null.
	 */
	public function typeOf(path:Array<String>):Dynamic {
		var type:Dynamic = scope.typeNamed((path[0] == 'std' && path.length > 1 ? path.slice(1) : path).join('.'));
		return type is ScriptedTypedef ? (cast type : ScriptedTypedef).alias ?? type : type;
	}
}
#end
