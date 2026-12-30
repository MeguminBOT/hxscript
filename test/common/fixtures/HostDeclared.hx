/** A host class whose constructor and first values a bridge has to write down again as they are declared. */
class HostDeclared {
	public var made:String;
	public var ease:Float;
	public var pen:HostDeclaredPen = {width: 3, cap: null};
	public var notes:HostDeclaredNotes = new HostDeclaredNotes();

	public function new(name:String, ?x:Float, ?size:Int, ?loud:Bool, ease:Float = 0, count:Int = 2, ?mark:HostItem) {
		made = '$name:$x:$size:$loud:$ease:$count:' + (mark == null ? "none" : mark.tag + mark.n);
		this.ease = within(ease, 0, 60);
	}

	public static inline function within(value:Float, ?least:Float, ?most:Float):Float {
		var lower:Float = (least != null && value < least) ? least : value;
		return (most != null && lower > most) ? most : lower;
	}

	public function note(text:String):String {
		notes.add(text);
		return notes.all();
	}

	public function drawn():String {
		return pen.width + pen.style + pen.cap;
	}
}

/** A host class that hands on what it was given, and leaves some of it out. */
class HostDeclaredBelow extends HostDeclared {
	public function new(?x:Float, zoom:Float = 0) {
		super("below", x, null, null, zoom);
	}
}

/** A host class whose constructor and first values name its type parameter. */
class HostDeclaredFor<T:HostItem> extends HostDeclared {
	public var target:T;
	public var reached:HostDeclaredCalls<(HostDeclaredFor<T>) -> Void> = new HostDeclaredCalls<(HostDeclaredFor<T>) -> Void>();

	public function new(?targets:Array<T>, ?target:T, direction:Float = 1.5) {
		super("for", direction, targets == null ? null : targets.length);
		this.target = target == null && targets != null ? targets[0] : target;
	}

	public function reach():String {
		return reached.count() + ":" + (target == null ? "none" : target.tag + target.twice());
	}
}

/** What a structure makes, without a constructor of its own. */
@:structInit
class HostDeclaredPen {
	public var width:Int = 1;
	public var style:String = "plain";

	/** Null has to be given for it, it cannot be left out. */
	public var cap:Null<Int>;
}

/** An abstract declared beside the class that uses it. */
@:build(hxscript.macro.Abstract.build())
abstract HostDeclaredNotes(Array<String>) {
	public function new() {
		this = [];
	}

	public function add(text:String):Void {
		this.push(text);
	}

	public function all():String {
		return this.join(",");
	}
}

/** An abstract with a type parameter, declared beside the class that uses it. */
@:build(hxscript.macro.Abstract.build())
abstract HostDeclaredCalls<T>(Array<T>) {
	public function new() {
		this = [];
	}

	public function add(call:T):Void {
		this.push(call);
	}

	public function count():Int {
		return this.length;
	}
}
