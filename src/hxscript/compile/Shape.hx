package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.types.IScriptedType;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;

/** What a class of a script declares, ordered the way a compiler asks for it. */
@:access(hxscript.types.ScriptedClass)
class Shape {
	/** The class. For an abstract, the one that holds its functions. */
	public var type(default, null):ScriptedClass;

	/** What the compiled class is called. */
	public var path(default, null):String;

	/** Whose names its declarations are written with. */
	public var scope(default, null):Interp;

	/** The abstract whose functions it holds, or null. */
	public var of(default, null):Null<ScriptedAbstract>;

	/** The type the script declares: the abstract, or the class. */
	public var declared(get, never):IScriptedType;

	/** The members of an instance, by name. */
	public var members(default, null):Map<String, FieldDecl> = [];

	/** The statics, by name. The functions of an abstract that work on a value are among them. */
	public var statics(default, null):Map<String, FieldDecl> = [];

	/** The base, when it is a script's class too. */
	public var above(default, null):Null<Shape>;

	/** The class of the host at the end of the line of bases, or null. */
	public var host(default, null):Null<Class<Dynamic>>;

	/**
	 * @param type The class.
	 * @param path What the compiled class is called.
	 * @param of The abstract whose functions it holds, or null.
	 * @param above The base, when it is a script's class too.
	 */
	public function new(type:ScriptedClass, path:String, of:Null<ScriptedAbstract>, above:Null<Shape>) {
		this.type = type;
		this.path = path;
		this.of = of;
		this.above = above;
		scope = type.interp;

		var base:Dynamic = type.hostBase;
		host = base == null ? null : Type.getSuperClass(base);

		for (field in type.decl.fields)
			(field.access.contains(AStatic) ? statics : members).set(field.name, field);
	}

	/** @return Whether a function or a property of an abstract is asked of one of its values. */
	public function isReceiver(name:String):Bool {
		var receivers:Null<Map<String, Bool>> = type.receivers;
		return receivers != null && (receivers.exists(name) || receivers.exists('get_$name') || receivers.exists('set_$name'));
	}

	function get_declared():IScriptedType {
		return of != null ? of : type;
	}

	/** @return The class declaration it was made from. */
	public inline function declaration():ClassDecl {
		return type.decl;
	}

	/**
	 * @param name A member of an instance.
	 * @return The class that declares it, this one or one of its bases, or null.
	 */
	public function holderOf(name:String):Null<Shape> {
		var at:Null<Shape> = this;
		while (at != null && !at.members.exists(name))
			at = at.above;
		return at;
	}

	/** @return Whether instances of this class are instances of `other` too. */
	public inline function extendsFrom(other:Shape):Bool {
		return type.isOrExtends(other.type);
	}
}
#end
