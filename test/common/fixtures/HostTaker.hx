import haxe.ds.Option;
import HostTaking.HostPick;
import HostTaking.HostSpot;

/**
 * What `HostTaking` does, as methods of an object, which are called in another way than statics are.
 */
class HostTaker {
	public var answer:Int->Int = null;
	public var told:String->Float->Void = null;
	public var spot:HostSpot = null;
	public var table:Map<String, Int> = null;
	public var walk:Iterable<Int> = null;
	public var list:Array<Int> = null;

	public function new(?answer:Int->Int, ?spot:HostSpot, ?table:Map<String, Int>, ?walk:Iterable<Int>, ?list:Array<Int>) {
		this.answer = answer;
		this.spot = spot;
		this.table = table;
		this.walk = walk;
		this.list = list;
	}

	public function whole(v:Int):Int {
		return HostTaking.whole(v);
	}

	public function broken(v:Float):Float {
		return HostTaking.broken(v);
	}

	public function flag(v:Bool):Bool {
		return HostTaking.flag(v);
	}

	public function text(v:String):String {
		return HostTaking.text(v);
	}

	public function maybeWhole(v:Null<Int>):String {
		return HostTaking.maybeWhole(v);
	}

	public function maybeBroken(v:Null<Float>):String {
		return HostTaking.maybeBroken(v);
	}

	public function maybeFlag(v:Null<Bool>):String {
		return HostTaking.maybeFlag(v);
	}

	public function loose(v:Dynamic):String {
		return HostTaking.loose(v);
	}

	public function walked(list:Iterable<Int>):String {
		return HostTaking.walked(list);
	}

	public function walkedTexts(list:Iterable<String>):String {
		return HostTaking.walkedTexts(list);
	}

	public function stepped(steps:Iterator<Int>):String {
		return HostTaking.stepped(steps);
	}

	public function paired(pairs:KeyValueIterator<String, Int>):String {
		return HostTaking.paired(pairs);
	}

	public function spotted(p:HostSpot):String {
		return HostTaking.spotted(p);
	}

	public function moved(p:{x:Int, y:Float}):{x:Int, y:Float} {
		return HostTaking.moved(p);
	}

	public function deep(p:{at:HostSpot, list:Array<Int>, call:Int->Int}):String {
		return HostTaking.deep(p);
	}

	public function called(f:Int->Int, n:Int):Int {
		return HostTaking.called(f, n);
	}

	public function calledBroken(f:Float->Float, v:Float):Float {
		return HostTaking.calledBroken(f, v);
	}

	public function calledTexts(f:(String, Int) -> String):String {
		return HostTaking.calledTexts(f);
	}

	public function calledFlag(f:HostItem->Bool, list:Array<HostItem>):Int {
		return HostTaking.calledFlag(f, list);
	}

	public function calledNothing(f:Void->Void):String {
		return HostTaking.calledNothing(f);
	}

	public function calledMaybe(?f:Int->Int):Int {
		return HostTaking.calledMaybe(f);
	}

	public function calledOptional(f:(?n:Int) -> Int):Int {
		return HostTaking.calledOptional(f);
	}

	public function calledTwice(f:Int->(Int->Int)):Int {
		return HostTaking.calledTwice(f);
	}

	public function calledItem(f:HostItem->HostItem):Int {
		return HostTaking.calledItem(f);
	}

	public function calledList(f:Array<Int>->Array<Int>):Int {
		return HostTaking.calledList(f);
	}

	public function calledSpot(f:HostSpot->HostSpot):String {
		return HostTaking.calledSpot(f);
	}

	public function calledTable(f:Map<String, Int>->Map<String, Int>):String {
		return HostTaking.calledTable(f);
	}

	public function sorted(list:Array<Int>, by:(Int, Int) -> Int):Array<Int> {
		return HostTaking.sorted(list, by);
	}

	public function tried(f:Void->Int):String {
		return HostTaking.tried(f);
	}

	public function ints(list:Array<Int>):Int {
		return HostTaking.ints(list);
	}

	public function floats(list:Array<Float>):Float {
		return HostTaking.floats(list);
	}

	public function flags(list:Array<Bool>):Int {
		return HostTaking.flags(list);
	}

	public function texts(list:Array<String>):String {
		return HostTaking.texts(list);
	}

	public function items(list:Array<HostItem>):Int {
		return HostTaking.items(list);
	}

	public function anything(list:Array<Dynamic>):String {
		return HostTaking.anything(list);
	}

	public function nested(list:Array<Array<Int>>):Int {
		return HostTaking.nested(list);
	}

	public function spots(list:Array<HostSpot>):String {
		return HostTaking.spots(list);
	}

	public function calls(list:Array<Int->Int>):Int {
		return HostTaking.calls(list);
	}

	public function maybes(list:Array<Null<Int>>):String {
		return HostTaking.maybes(list);
	}

	/** Puts one more into a list it was given. */
	public function grown(list:Array<Int>):Int {
		return HostTaking.grown(list);
	}

	public function tabled(m:Map<String, Int>):String {
		return HostTaking.tabled(m);
	}

	public function numbered(m:Map<Int, String>):String {
		return HostTaking.numbered(m);
	}

	public function itemed(m:Map<HostItem, Int>):Int {
		return HostTaking.itemed(m);
	}

	/** Puts one more into a map it was given. */
	public function filled(m:Map<String, Int>):Void {
		HostTaking.filled(m);
	}

	public function chosen(v:Option<Int>):String {
		return HostTaking.chosen(v);
	}

	public function axes(v:HostAxes):Int {
		return HostTaking.axes(v);
	}

	public function vec(v:HostVec):Float {
		return HostTaking.vec(v);
	}

	public function picked(v:HostPick):Int {
		return HostTaking.picked(v);
	}

	public function either(v:haxe.extern.EitherType<Int, String>):String {
		return HostTaking.either(v);
	}

	public function anyway(v:Any):String {
		return HostTaking.anyway(v);
	}

	public function unsigned(v:UInt):String {
		return HostTaking.unsigned(v);
	}

	public function kindOf(v:Class<Dynamic>):String {
		return HostTaking.kindOf(v);
	}

	public function same<T>(v:T):T {
		return HostTaking.same(v);
	}

	public function firstOf<T>(list:Array<T>):T {
		return HostTaking.firstOf(list);
	}

	public function through<T, R>(list:Array<T>, f:T->R):Array<R> {
		return HostTaking.through(list, f);
	}

	public function rest(first:String, ...more:Int):String {
		return HostTaking.rest(first, ...more);
	}

	public function given(a:Int = 3, b:Float = 1.5, c:Bool = true, d:String = 'd', ?e:Int->Int):String {
		return HostTaking.given(a, b, c, d, e);
	}

	/** Calls and reads what a script put into the fields above. */
	public function kept():String {
		var out:Array<String> = [];
		out.push(answer == null ? 'none' : '' + answer(4));
		if (told != null)
			told('told', 2.5);
		out.push(spot == null ? 'none' : HostTaking.spotted(spot));
		out.push(table == null ? 'none' : HostTaking.tabled(table));
		out.push(walk == null ? 'none' : HostTaking.walked(walk));
		out.push(list == null ? 'none' : '' + HostTaking.ints(list));
		return out.join(' ');
	}
}
