import haxe.ds.Option;

typedef HostSpot = {
	var x:Int;
	var y:Float;
	@:optional var name:String;
}

@:build(hxscript.macro.Abstract.build())
enum abstract HostPick(Int) from Int to Int {
	var First = 1;
	var Second = 2;
}

/**
 * Functions of a host, each with an argument of another type, which they use as that type and describe.
 *
 * What a script hands over has to arrive as what the host declared, whatever the script's own values look like.
 */
class HostTaking {
	/** Functions a script puts here and the host calls. */
	public static var answer:Int->Int = null;

	public static var told:String->Float->Void = null;

	/** Values a script puts here and the host reads. */
	public static var spot:HostSpot = null;

	public static var table:Map<String, Int> = null;
	public static var walk:Iterable<Int> = null;
	public static var list:Array<Int> = null;

	public static function whole(v:Int):Int {
		return v + 1;
	}

	public static function broken(v:Float):Float {
		return v / 2;
	}

	public static function flag(v:Bool):Bool {
		return !v;
	}

	public static function text(v:String):String {
		return v == null ? 'none' : v.toUpperCase();
	}

	public static function maybeWhole(v:Null<Int>):String {
		return v == null ? 'none' : 'whole ' + (v + 1);
	}

	public static function maybeBroken(v:Null<Float>):String {
		return v == null ? 'none' : 'broken ' + (v / 2);
	}

	public static function maybeFlag(v:Null<Bool>):String {
		return v == null ? 'none' : 'flag ' + (!v);
	}

	public static function loose(v:Dynamic):String {
		if (v == null)
			return 'nothing';
		if (v is Int)
			return 'Int ' + v;
		if (v is Float)
			return 'Float ' + v;
		if (v is Bool)
			return 'Bool ' + v;
		if (v is String)
			return 'String ' + v;
		if (v is Array)
			return 'Array ' + (v : Array<Dynamic>).length;
		if (v is HostItem)
			return 'HostItem ' + (v : HostItem).n;
		if (v is haxe.Constraints.IMap)
			return 'map';
		if (Reflect.isFunction(v))
			return 'function';
		return 'something';
	}

	public static function walked(list:Iterable<Int>):String {
		var out:String = '';
		for (item in list)
			out += (item + 1) + ';';
		return out;
	}

	public static function walkedTexts(list:Iterable<String>):String {
		var out:String = '';
		for (item in list)
			out += item.toUpperCase() + ';';
		return out;
	}

	public static function stepped(steps:Iterator<Int>):String {
		var out:String = '';
		for (item in steps)
			out += (item + 1) + ';';
		return out;
	}

	public static function paired(pairs:KeyValueIterator<String, Int>):String {
		var out:String = '';
		for (key => value in pairs)
			out += key.toUpperCase() + (value + 1) + ';';
		return out;
	}

	public static function spotted(p:HostSpot):String {
		return (p.x + 1) + ',' + (p.y / 2) + ',' + p.name;
	}

	public static function moved(p:{x:Int, y:Float}):{x:Int, y:Float} {
		p.x += 10;
		p.y /= 2;
		return p;
	}

	public static function deep(p:{at:HostSpot, list:Array<Int>, call:Int->Int}):String {
		return (p.at.x + p.list.length) + ',' + p.call(p.list[0]);
	}

	public static function called(f:Int->Int, n:Int):Int {
		return f(n) * 2;
	}

	public static function calledBroken(f:Float->Float, v:Float):Float {
		return f(v) / 2;
	}

	public static function calledTexts(f:(String, Int) -> String):String {
		return f('a', 2).toUpperCase() + f('b', 3).length;
	}

	public static function calledFlag(f:HostItem->Bool, list:Array<HostItem>):Int {
		var count:Int = 0;
		for (item in list)
			if (f(item))
				count += item.n;
		return count;
	}

	public static function calledNothing(f:Void->Void):String {
		f();
		return 'called';
	}

	public static function calledMaybe(?f:Int->Int):Int {
		return f == null ? -1 : f(1);
	}

	public static function calledOptional(f:(?n:Int) -> Int):Int {
		return f() + f(5) * 10;
	}

	public static function calledTwice(f:Int->(Int->Int)):Int {
		return f(2)(3);
	}

	public static function calledItem(f:HostItem->HostItem):Int {
		return f(new HostItem(3)).twice();
	}

	public static function calledList(f:Array<Int>->Array<Int>):Int {
		var back:Array<Int> = f([1, 2]);
		return back.length * 10 + back[0];
	}

	public static function calledSpot(f:HostSpot->HostSpot):String {
		return spotted(f({x: 1, y: 3}));
	}

	public static function calledTable(f:Map<String, Int>->Map<String, Int>):String {
		return tabled(f(['a' => 1]));
	}

	public static function sorted(list:Array<Int>, by:(Int, Int) -> Int):Array<Int> {
		var out:Array<Int> = list.copy();
		out.sort(by);
		return out;
	}

	public static function tried(f:Void->Int):String {
		return try 'gave ' + f() catch (e:String) 'text ' + e catch (e:HostItem) 'item ' + e.n catch (e:Dynamic) 'other ' + e;
	}

	public static function ints(list:Array<Int>):Int {
		var sum:Int = 0;
		for (v in list)
			sum += v;
		return sum;
	}

	public static function floats(list:Array<Float>):Float {
		var sum:Float = 0;
		for (v in list)
			sum += v / 2;
		return sum;
	}

	public static function flags(list:Array<Bool>):Int {
		var count:Int = 0;
		for (v in list)
			if (v)
				count++;
		return count;
	}

	public static function texts(list:Array<String>):String {
		return [for (v in list) v.toUpperCase()].join('-');
	}

	public static function items(list:Array<HostItem>):Int {
		var sum:Int = 0;
		for (v in list)
			sum += v.twice();
		return sum;
	}

	public static function anything(list:Array<Dynamic>):String {
		return [for (v in list) loose(v)].join('-');
	}

	public static function nested(list:Array<Array<Int>>):Int {
		var sum:Int = 0;
		for (row in list)
			for (v in row)
				sum += v;
		return sum;
	}

	public static function spots(list:Array<HostSpot>):String {
		return [for (p in list) spotted(p)].join(' ');
	}

	public static function calls(list:Array<Int->Int>):Int {
		var sum:Int = 0;
		for (f in list)
			sum += f(2);
		return sum;
	}

	public static function maybes(list:Array<Null<Int>>):String {
		return [for (v in list) maybeWhole(v)].join('-');
	}

	/** Puts one more into a list it was given. */
	public static function grown(list:Array<Int>):Int {
		return list.push(9);
	}

	public static function tabled(m:Map<String, Int>):String {
		var keys:Array<String> = [for (key in m.keys()) key];
		keys.sort(Reflect.compare);
		return [for (key in keys) key.toUpperCase() + (m[key] + 1)].join(',');
	}

	public static function numbered(m:Map<Int, String>):String {
		var keys:Array<Int> = [for (key in m.keys()) key];
		keys.sort(Reflect.compare);
		return [for (key in keys) (key + 1) + m[key].toUpperCase()].join(',');
	}

	public static function itemed(m:Map<HostItem, Int>):Int {
		var sum:Int = 0;
		for (key => value in m)
			sum += key.n * value;
		return sum;
	}

	/** Puts one more into a map it was given. */
	public static function filled(m:Map<String, Int>):Void {
		m['added'] = 5;
	}

	public static function chosen(v:Option<Int>):String {
		return switch (v) {
			case Some(n): 'some ' + (n + 1);
			case None: 'none';
		}
	}

	public static function axes(v:HostAxes):Int {
		return (v : Int) + 1;
	}

	public static function vec(v:HostVec):Float {
		return v.length;
	}

	public static function picked(v:HostPick):Int {
		return (v : Int) + 1;
	}

	public static function either(v:haxe.extern.EitherType<Int, String>):String {
		return loose(v);
	}

	public static function anyway(v:Any):String {
		return loose(v);
	}

	public static function unsigned(v:UInt):String {
		return '' + v;
	}

	public static function kindOf(v:Class<Dynamic>):String {
		return Type.getClassName(v);
	}

	public static function same<T>(v:T):T {
		return v;
	}

	public static function firstOf<T>(list:Array<T>):T {
		return list[0];
	}

	public static function through<T, R>(list:Array<T>, f:T->R):Array<R> {
		return [for (v in list) f(v)];
	}

	public static function rest(first:String, ...more:Int):String {
		var sum:Int = 0;
		for (v in more)
			sum += v;
		return first + sum + '/' + more.length;
	}

	public static function given(a:Int = 3, b:Float = 1.5, c:Bool = true, d:String = 'd', ?e:Int->Int):String {
		return '$a,$b,$c,$d,' + (e == null ? 'none' : '' + e(a));
	}

	/** Calls and reads what a script put into the statics above. */
	public static function kept():String {
		var out:Array<String> = [];
		out.push(answer == null ? 'none' : '' + answer(4));
		if (told != null)
			told('told', 2.5);
		out.push(spot == null ? 'none' : spotted(spot));
		out.push(table == null ? 'none' : tabled(table));
		out.push(walk == null ? 'none' : walked(walk));
		out.push(list == null ? 'none' : '' + ints(list));
		return out.join(' ');
	}

	/** Empties the statics above. */
	public static function reset():Void {
		answer = null;
		told = null;
		spot = null;
		table = null;
		walk = null;
		list = null;
	}
}
