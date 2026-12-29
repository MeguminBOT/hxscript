/**
 * A base whose own code calls each of its methods with a value of the kind it takes, and uses what comes back as that kind.
 *
 * That is what a host does with the methods a script overrides, and it does so by its own types whatever
 * the script wrote down.
 */
class HostCalling {
	/** What ran, in order. */
	public var trail:Array<String> = [];

	/** A property whose accessors a script overrides. */
	public var level(get, set):Int;

	var held:Int = 4;

	/** A function a script puts another one in place of. */
	public dynamic function done(v:Int, by:Float):Float {
		return v * by;
	}

	public function new() {}

	function get_level():Int {
		return held;
	}

	function set_level(v:Int):Int {
		return held = v;
	}

	public function whole(v:Int):Int {
		return v;
	}

	public function broken(v:Float):Float {
		return v;
	}

	public function flag(v:Bool):Bool {
		return v;
	}

	public function text(v:String):String {
		return v;
	}

	public function item(v:HostItem):HostItem {
		return v;
	}

	public function open(v:Dynamic):Dynamic {
		return v;
	}

	public function maybeWhole(v:Null<Int>):Null<Int> {
		return v;
	}

	public function maybeBroken(v:Null<Float>):Null<Float> {
		return v;
	}

	public function maybeFlag(v:Null<Bool>):Null<Bool> {
		return v;
	}

	public function list(v:Array<Int>):Array<Int> {
		return v;
	}

	public function table(v:Map<String, Int>):Map<String, Int> {
		return v;
	}

	public function work(v:Int->Int):Int->Int {
		return v;
	}

	public function shape(v:{n:Int, f:Float}):{n:Int, f:Float} {
		return v;
	}

	public function axes(v:HostAxes):HostAxes {
		return v;
	}

	public function vec(v:HostVec):HostVec {
		return v;
	}

	public function nothing(v:Float, n:Int):Void {
		trail.push('host$v$n');
	}

	public function mixed(a:Int, b:Float, c:Bool, d:String, e:HostItem, f:Float, g:Int, h:Dynamic):String {
		return '$a,$b,$c,$d,${e.n},$f,$g,$h';
	}

	public function left(?a:Int, ?b:Float, ?c:Bool, ?d:String, ?e:HostItem):String {
		return '$a,$b,$c,$d,${e == null}';
	}

	public function given(a:Int = 3, b:Float = 1.5, c:Bool = true, d:String = 'd'):String {
		return '$a,$b,$c,$d';
	}

	/** Calls one of them and answers what came back. */
	public function ask(name:String):String {
		return switch (name) {
			case 'whole': '${whole(7) + 1},${whole(-300000) - 1}';
			case 'broken': '${broken(2.5) * 2},${broken(3) / 2}';
			case 'flag': (flag(true) ? 'yes' : 'no') + ',' + (flag(false) ? 'yes' : 'no');
			case 'text': text('a').length + text('b') + ',' + (text('') == '');
			case 'item': '${item(new HostItem(4)).twice()}';
			case 'open': '${open(1)},${open(1.5)},${open(true)},${open('t')},${open(null)}';
			case 'maybeWhole': '${maybeWhole(7)},${maybeWhole(null) == null}';
			case 'maybeBroken': '${maybeBroken(7.5)},${maybeBroken(null) == null}';
			case 'maybeFlag': '${maybeFlag(true)},${maybeFlag(false)},${maybeFlag(null) == null}';
			case 'list':
				var given:Array<Int> = [1, 2];
				var back:Array<Int> = list(given);
				back.push(9);
				'${back[0] + back[back.length - 1]},${given.length},${back.length}';
			case 'table':
				var back:Map<String, Int> = table(['a' => 1]);
				'${back.get('a') + 1},${back.exists('b')}';
			case 'work': '${work(function(n:Int):Int return n + 1)(5) * 2}';
			case 'shape':
				var back:{n:Int, f:Float} = shape({n: 2, f: 0.5});
				'${back.n + 1},${back.f * 2}';
			case 'axes': '${(axes(HostAxes.X) : Int) + 1}';
			case 'vec': '${vec(new HostVec(3, 4)).length}';
			case 'nothing':
				trail = [];
				nothing(0.5, 2);
				trail.join(' ');
			case 'mixed': mixed(1, 2.5, true, 'd', new HostItem(5), 6, 7, 8.5);
			case 'left': [left(), left(1), left(1, 2.5, false), left(null, null, true, 'd', new HostItem(1))].join(' ');
			case 'given': [given(), given(5), given(5, 2.5, false), given(6, 1, true, 'z')].join(' ');
			case 'level':
				level = 6;
				level += 2;
				'$level,$held';
			case 'done': '${done(2, 1.5)}';
			case _: throw 'no $name';
		}
	}
}
