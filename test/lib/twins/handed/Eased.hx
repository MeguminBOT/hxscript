package twins.handed;

import hostaim.Aim;
import hostaim.Easing;
import hostaim.Easing.Branches;
import hostaim.Easing.Tree;

@:keep
class Moving {
	public var x:Float = 2;
	public var y:Float = 0.5;
	public var seen:Int = 0;
	public var angle(default, set):Float = 10;
	public var twice(get, set):Float;
	public var name:String = "moving";

	public function new() {}

	function set_angle(v:Float):Float {
		seen++;
		return angle = v;
	}

	function get_twice():Float {
		return x * 2;
	}

	function set_twice(v:Float):Float {
		x = v / 2;
		return v;
	}

	public function told(more:String):String {
		return name + more + x;
	}
}

@:keep
class Further extends Moving {
	public var z:Float = 8;
}

@:keep
class Shading extends Aim {
	public var depth:Float = 4;
	public var shade(default, set):Float = 6;

	public function new() {
		super();
	}

	function set_shade(v:Float):Float {
		depth = v;
		return shade = v;
	}
}

/** Objects of scripts whose members the host reaches by name. */
class Eased {
	public static function variables():Void {
		var one:Moving = new Moving();
		Easing.halfway(one, {x: 4, y: 1.5});
		Say.that(one.x + " " + one.y);
		Say.that(Easing.read(one, "name"));
		Say.that(Easing.read(one, "x"));
		Say.that(Easing.read(one, "nothing") == null);
		Say.that(try { Easing.halfway(one, {nothing: 1}); "none"; } catch (e:Dynamic) Std.string(e));
		var two:Further = new Further();
		Easing.halfway(two, {x: 6, z: 0});
		Say.that(two.x + " " + two.z);
	}

	public static function properties():Void {
		var one:Moving = new Moving();
		Easing.halfway(one, {angle: 20});
		Say.that(one.angle + " " + one.seen);
		Easing.halfway(one, {twice: 8});
		Say.that(one.x + " " + one.twice);
		Say.that(Easing.read(one, "twice"));
	}

	public static function methods():Void {
		var one:Further = new Further();
		Say.that(Easing.call(one, "told", ["!"]));
	}

	public static function overHost():Void {
		var one:Shading = new Shading();
		Easing.halfway(one, {depth: 8});
		Say.that(one.depth);
		Easing.halfway(one, {shade: 16});
		Say.that(one.shade + " " + one.depth);
		Say.that(Easing.read(one, "depth"));
	}

	public static function selfNaming():Void {
		Say.that(Tree.names([{name: "a", below: [{name: "b", below: []}]}, {name: "c", below: []}]).join(" "));
		var back:Branches = Tree.line(["x", "y"]);
		Say.that(back[0].name + back[0].below[0].name + back[0].below[0].below.length);
	}
}
