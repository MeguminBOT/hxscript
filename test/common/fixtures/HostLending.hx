/** Makes objects by the classes it is handed and tells what it learns of them, as libraries do. */
class HostLending {
	/** The class handed over last. */
	public static var last:Class<HostBase>;

	/** The classes it knows. */
	public static var known:Array<Class<HostBase>> = [];

	/** The classes it knows by a name. */
	public static var named:Map<String, Class<HostBase>> = [];

	/** What `make` goes by. */
	public var type:Class<HostBase>;

	public function new(?type:Class<HostBase>) {
		this.type = type;
	}

	/** @return An object of the class it was given. */
	public function make():HostBase {
		return type == null ? null : Type.createInstance(type, []);
	}

	/** @return What `makeChosen` goes by, which a script may say. */
	public function chosen():Class<HostBase> {
		return HostBase;
	}

	/** @return An object of the class chosen. */
	public function makeChosen():HostBase {
		return Type.createInstance(chosen(), []);
	}

	/** @return An object made with some arguments. */
	public static function made(type:Class<HostBase>, args:Array<Dynamic>):HostBase {
		return Type.createInstance(last = type, args);
	}

	/** @return An object no constructor has run for. */
	public static function blank(type:Class<HostBase>):HostBase {
		return Type.createEmptyInstance(type);
	}

	/** @return An object of the same class as another. */
	public static function again<T:HostBase>(o:T):T {
		return Type.createInstance(Type.getClass(o), []);
	}

	/** @return Whether something is of a class. */
	public static function isOf(v:Dynamic, type:Class<Dynamic>):Bool {
		return Std.isOfType(v, type);
	}

	/** @return Whether something is of that very class. */
	public static function isExactly(o:Dynamic, type:Class<Dynamic>):Bool {
		return Type.getClass(o) == type;
	}

	/** @return What it is given. */
	public static function same<T>(type:Class<T>):Class<T> {
		return type;
	}

	/** @return The class of an object. */
	public static function ofObject<T>(o:T):Class<T> {
		return Type.getClass(o);
	}

	/** @return The name of a class and those of all it extends. */
	public static function line(type:Class<Dynamic>):String {
		var names:Array<String> = [];
		while (type != null) {
			names.push(Type.getClassName(type));
			type = Type.getSuperClass(type);
		}
		return names.join(" ");
	}

	/** @return The name of the class a value is said to be of. */
	public static function kindOf(v:Dynamic):String {
		return switch (Type.typeof(v)) {
			case TClass(type): Type.getClassName(type);
			case _: "no class";
		}
	}

	/** @return Whether the objects of a class have a member. */
	public static function hasMember(type:Class<Dynamic>, name:String):Bool {
		return Type.getInstanceFields(type).contains(name);
	}

	/** @return Whether a class has a static, and what that holds. */
	public static function held(type:Class<Dynamic>, name:String):String {
		return Type.getClassFields(type).contains(name) + ":" + Std.string(Reflect.field(type, name));
	}

	/** @return What a class is tagged with under a name. */
	public static function tag(type:Class<Dynamic>, name:String):String {
		var all:Dynamic = haxe.rtti.Meta.getType(type);
		return Reflect.hasField(all, name) ? Std.string(Reflect.field(all, name)) : "none";
	}

	/** @return How many objects it made of a list of classes. */
	public static function all(types:Array<Class<HostBase>>):Int {
		return [for (type in types) made(type, []).kept].length;
	}

	/** @return The sum of what the objects of some classes have. */
	public static function many(...types:Class<HostBase>):Int {
		var sum:Int = 0;
		for (type in types.toArray())
			sum += Type.createInstance(type, []).kept;
		return sum;
	}

	/** @return An object made the way that is said. */
	public static function by(way:HostLendingWay):HostBase {
		return switch (way) {
			case Straight(type): Type.createInstance(type, []);
			case Named(name, type): made(type, [name]);
		}
	}

	/** @return An object that is made by a class or by a function. */
	public static function through(maker:HostMaker):HostBase {
		return maker.make();
	}

	/** @return An object of the class that has a name. */
	public static function byName(name:String):HostBase {
		return made(named.get(name), []);
	}

	/** @return An object made by a plan. */
	public static function planned(plan:HostLendingPlan):HostBase {
		return made(plan.type ?? plan.other, plan.args);
	}

	/** @return An object of the class a function picks. */
	public static function picked(pick:(last:Class<HostBase>) -> Class<HostBase>):HostBase {
		return made(pick(last), []);
	}

	/** Hands each class it knows to a function. */
	public static function each(f:(type:Class<HostBase>, at:Int) -> Void):Void {
		for (i => type in known)
			f(type, i);
	}
}

/** What is made, and of what. */
typedef HostLendingPlan = {
	var args:Array<Dynamic>;
	var ?type:Class<HostBase>;
	var ?other:Class<HostBase>;
}

/** How an object is made. */
enum HostLendingWay {
	Straight(type:Class<HostBase>);
	Named(name:String, ?type:Class<HostBase>);
}

/** What makes an object, which may be said by its class. */
@:build(hxscript.macro.Abstract.build())
abstract HostMaker(() -> HostBase) from () -> HostBase {
	/** @return An object. */
	public inline function make():HostBase {
		return this();
	}

	@:from static function ofClass(type:Class<HostBase>):HostMaker {
		return () -> Type.createInstance(type, []);
	}
}

/** Keeps objects and gives those back that are not in use, as a group of a game library does. */
class HostPool<T:HostBase> {
	public var members:Array<T> = [];

	public function new() {}

	/** @return One of a class that is not in use, which it makes when there is none. */
	public function take(?type:Class<T>, isExact:Bool = false):T {
		for (one in members)
			if (one.kept < 0 && (type == null || Std.isOfType(one, type))) {
				if (isExact && Type.getClassName(Type.getClass(one)) != Type.getClassName(type))
					continue;
				one.kept = 0;
				return one;
			}

		var one:T = Type.createInstance(type, []);
		members.push(one);
		return one;
	}
}
