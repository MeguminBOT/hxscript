package hxscript.types;

#if hl
/**
 * A class of the host that stands for one of an interpreted script. `Type` and `Std` hand on to it what they are asked about one,
 * which `macro.Lending` sees to.
 */
@:keep
class LentClass extends hl.BaseType.Class {
	/** What knows the classes of scripts, once there are any. */
	public static var lender:Null<Lender> = null;

	/** The class of the script. */
	public var of(default, null):Dynamic;

	/**
	 * @param of The class of the script.
	 * @param path Its path.
	 * @param bridge The class its objects are of.
	 * @param tags What it is tagged with, or null.
	 */
	public function new(of:Dynamic, path:String, bridge:hl.BaseType.Class, tags:Dynamic) {
		this.of = of;
		__name__ = path;
		__meta__ = tags;
		__type__ = bridge.__type__;
		__constructor__ = bridge.__constructor__;
		__implementedBy__ = new hl.NativeArray(0);
	}

	/**
	 * @param type The class an object is of.
	 * @param o The object.
	 * @return The class the host is told of, which is another one for what the interpreter made.
	 */
	public static function told(type:Dynamic, o:Dynamic):Dynamic {
		return type == null || lender == null ? type : lender.told(type, o);
	}

	/**
	 * @param type A type that is not simply a class of the host.
	 * @param v A value.
	 * @return Whether the type stands for a class of a script and the value is of that.
	 */
	public static function isOf(type:hl.BaseType, v:Dynamic):Bool {
		return lender != null && Std.isOfType(type, LentClass) && lender.isOf((cast type : LentClass).of, v);
	}

	public function getSuperClass():Dynamic {
		return lender.above(of);
	}

	public function createInstance(args:Array<Dynamic>):Dynamic {
		return lender.make(of, args);
	}

	public function createEmptyInstance():Dynamic {
		return lender.makeEmpty(of);
	}

	public function getInstanceFields():Array<String> {
		return lender.members(of);
	}

	public function getClassFields():Array<String> {
		return lender.statics(of);
	}

	/** @return What a static holds. HashLink asks this for a field by its hash that the object has not got. */
	function __get_field(hash:Int):Dynamic {
		return lender.read(of, @:privateAccess String.fromUCS2(nameOf(hash)), false);
	}

	public function toString():String {
		return TypeTools.textOf(__name__);
	}

	@:hlNative("std", "field_name") static function nameOf(hash:Int):hl.Bytes {
		return null;
	}
}

/** What the host learns of the classes of scripts. */
interface Lender {
	/** See `LentClass.told`. */
	function told(type:Dynamic, o:Dynamic):Dynamic;

	/** @return Whether a value is an object of a class or of one that extends it. */
	function isOf(type:Dynamic, v:Dynamic):Bool;

	/** @return What a class extends, or null. */
	function above(type:Dynamic):Dynamic;

	/** @return An object its constructor has run for. */
	function make(type:Dynamic, args:Dynamic):Dynamic;

	/** @return An object no constructor has run for. */
	function makeEmpty(type:Dynamic):Dynamic;

	/** @return The names of what its objects have. */
	function members(type:Dynamic):Array<String>;

	/** @return The names of its statics. */
	function statics(type:Dynamic):Array<String>;

	/** @return What a static holds, by its getter where that is asked. */
	function read(type:Dynamic, name:String, isAsked:Bool):Dynamic;
}
#end
