package twins.handed;

import hostaim.Aims;
import hostaim.Axes;

interface INamed extends IMarked {
	function name():String;
}

class Plain implements IAimed {
	public function new() {}

	public function aimed(axes:Axes):Axes {
		return axes == Flat ? Both : None;
	}
}

class Marked implements IMarked {
	var count:Int = 0;

	public function new() {}

	public function aimed(axes:Axes):Axes {
		count++;
		return axes;
	}

	public function mark():String {
		return "m" + count;
	}
}

class Named extends Marked implements INamed {
	public function name():String {
		return "n" + mark();
	}
}

class Below extends Named {}

/** Classes of scripts behind interfaces of the host. */
class Behind {
	static function all():Array<Dynamic> {
		return [new Plain(), new Marked(), new Named(), new Below(), new Aims(), "text", 3, null, {mark: 1}];
	}

	public static function tested():Void {
		Say.that([for (one in all()) one is IAimed]);
		Say.that([for (one in all()) one is IMarked]);
		Say.that([for (one in all()) one is INamed]);
		Say.that([for (one in all()) one is IOther]);
		Say.that([for (one in all()) Std.isOfType(one, IAimed)]);
		Say.that([for (one in all()) Std.isOfType(one, IMarked)]);
		Say.that([for (one in all()) Std.downcast(one, IMarked) != null]);
	}

	public static function converted():Void {
		var kept:Array<String> = [];
		for (one in all())
			if (one != null)
				kept.push(try { var as:IAimed = cast(one, IAimed); as == null ? "null" : "as"; } catch (e:Dynamic) "no");
		for (one in all())
			if (one != null)
				kept.push(try { var as:IMarked = cast(one, IMarked); as == null ? "null" : as.mark(); } catch (e:Dynamic) "no");
		Say.that(kept);
	}

	/** Haxe refuses null there on hxcpp, and gives null everywhere else. */
	@:judges(hl)
	public static function nothingConverted():Void {
		var nothing:Dynamic = null;
		Say.that(try { var as:IAimed = cast(nothing, IAimed); as == null ? "null" : "as"; } catch (e:Dynamic) "no");
		Say.that(try { var as:IMarked = cast(nothing, IMarked); as == null ? "null" : as.mark(); } catch (e:Dynamic) "no");
	}

	public static function called():Void {
		var list:Array<IAimed> = [new Plain(), new Marked(), new Named(), new Below(), new Aims()];
		for (one in list) {
			Say.that(one.aimed(Flat) == Flat);
			Say.that(one.aimed(Flat).isFlat);
		}
		var marked:IMarked = new Below();
		marked.aimed(Both);
		Say.that(marked.mark());
		var aimed:IAimed = marked;
		Say.that(aimed.aimed(Upright) == Upright);
		Say.that(marked.mark());
		var by:Axes->Axes = aimed.aimed;
		Say.that(by(Flat) == Flat);
	}

	public static function caught():Void {
		for (one in all()) {
			Say.that(try { throw one; "none"; } catch (e:IMarked) "marked " + e.mark() catch (e:IAimed) "aimed" catch (e:String) e catch (e:Dynamic) "other");
		}
	}

	public static function further():Void {
		var named:INamed = new Below();
		Say.that(named.aimed(Flat).isFlat);
		Say.that(named.aimed(Flat) == Flat);
		Say.that(named.aimed(Both) == Both);
		Say.that(named.name() + named.mark());
		var turned = named.aimed(Upright);
		Say.that(turned == Upright);
		Say.that(named is IAimed);
	}

	public static function typed():Void {
		var by:Map<String, IAimed> = ["a" => new Plain(), "b" => new Named()];
		Say.that(by["a"].aimed(Flat) == Both);
		Say.that(by["b"].aimed(Flat) == Both);
		var none:Null<IAimed> = null;
		Say.that(none == null);
		Say.that(none is IAimed);
	}
}
