package twins.over;

import haxe.io.Bytes;
import haxe.io.BytesInput;
import haxe.io.BytesOutput;
import haxe.io.Eof;
import haxe.io.Error;
import haxe.io.Input;
import haxe.io.Output;
import haxe.io.StringInput;

/** Keeps what is written to it. It has no constructor above it to call. */
class Kept extends Output {
	public static var made:Int = 0;

	public var held:Array<Int> = [];

	var mark:String;

	public function new(mark:String) {
		this.mark = mark;
		made++;
	}

	override public function writeByte(c:Int):Void {
		held.push(c);
	}

	public function text():String return mark + ":" + [for (c in held) String.fromCharCode(c)].join("");
}

/** Takes no more than three bytes at once, and counts how often it is asked. */
class Narrow extends Kept {
	public var asked:Int = 0;
	public var flushes:Int = 0;

	override public function writeBytes(s:Bytes, pos:Int, len:Int):Int {
		asked++;
		return super.writeBytes(s, pos, len > 3 ? 3 : len);
	}

	override public function flush():Void {
		flushes++;
		super.flush();
	}
}

/** Writes in capitals into another one. */
class Loud extends Output {
	var into:Output;

	public function new(into:Output) this.into = into;

	override public function writeByte(c:Int):Void into.writeByte(c >= 97 && c <= 122 ? c - 32 : c);

	override public function close():Void into.writeString("#");
}

/** Reads a text from its end. */
class Backwards extends Input {
	var from:String;
	var at:Int;

	public function new(from:String) {
		this.from = from;
		at = from.length;
	}

	override public function readByte():Int {
		if (at == 0)
			throw new Eof();
		return StringTools.fastCodeAt(from, --at);
	}
}

/** Gives two bytes at once, whatever it is asked for. */
class Slow extends BytesInput {
	public var times:Int = 0;

	override public function readBytes(buf:Bytes, pos:Int, len:Int):Int {
		times++;
		return super.readBytes(buf, pos, len < 2 ? len : 2);
	}
}

/** Notes what is read out of a text. */
class Noting extends StringInput {
	public var seen:Array<Int> = [];

	public function new(s:String) {
		super(s + "!");
	}

	override public function readByte():Int {
		var got:Int = super.readByte();
		seen.push(got);
		return got;
	}
}

/** Counts the bytes that go into a buffer of the library. */
class Counting extends BytesOutput {
	public var count:Int = 0;

	public function new() {
		super();
		writeByte(48);
	}

	override public function writeByte(c:Int):Void {
		count++;
		super.writeByte(c);
	}
}

/** Classes over the streams of the library, used by a script and by the library. */
class Streams {
	static function all(o:Output):Void {
		o.writeString("ab");
		o.writeByte(99);
		o.writeInt16(0x4241);
	}

	static function tried(f:() -> Dynamic):String {
		return try Std.string(f()) catch (e:Eof) "eof" catch (e:Error) "error " + e catch (e:Dynamic) "threw";
	}

	public static function written():Void {
		var one = new Kept("one");
		all(one);
		Say.that(one.text());
		var o:Output = one;
		o.bigEndian = true;
		o.writeInt16(0x4142);
		o.writeInt32(0x41424344);
		Say.that(one.text());
		Say.that(one.held.length);
		Say.that(o == one);
		Say.that((o is Kept) + "," + (o is Narrow) + "," + (o is BytesOutput));
		Say.that(Kept.made > 0);
	}

	public static function narrowed():Void {
		var one = new Narrow("n");
		one.writeString("hello you");
		Say.that(one.text());
		Say.that(one.asked);
		one.flush();
		(one : Output).flush();
		Say.that(one.flushes);
		one.writeFullBytes(Bytes.ofString("0123456789"), 2, 7);
		Say.that(one.text());
		Say.that(one.asked);
	}

	public static function throughAnother():Void {
		var one = new Kept("in");
		var loud = new Loud(one);
		all(loud);
		loud.close();
		Say.that(one.text());
		loud.writeInput(new StringInput("from there"));
		Say.that(one.text());
		Say.that(tried(() -> { loud.writeInput(new Backwards("back")); 0; }));
		Say.that(one.text());
		loud.writeInput(new Slow(Bytes.ofString("slowly")), 4);
		Say.that(one.text());
	}

	public static function read():Void {
		var r = new Backwards("olleh\nereht");
		Say.that(r.readLine());
		Say.that(r.readString(2));
		Say.that(r.readUntil("l".code));
		Say.that(tried(() -> r.readByte()));
		Say.that(tried(() -> r.readByte()));
		Say.that(tried(() -> r.readByte()));
		Say.that(tried(() -> r.readLine()));
		Say.that(tried(() -> new Backwards("abc").readAll().toString()));
		Say.that(tried(() -> new Backwards("abc").read(3).toString()));
		var i:Input = new Backwards("BA");
		Say.that(i.readUInt16());
		i = new Backwards("BA");
		i.bigEndian = true;
		Say.that(i.readUInt16());
	}

	public static function readSlowly():Void {
		var s = new Slow(Bytes.ofString("0123456789"));
		var into = Bytes.alloc(6);
		Say.that(s.readBytes(into, 0, 6));
		s.readFullBytes(into, 0, 5);
		Say.that(into.sub(0, 5).toString());
		Say.that(s.times);
		Say.that(s.position);
		Say.that(s.readAll().toString());
		var t = new Slow(Bytes.ofString("0123456789"), 4, 3);
		Say.that(t.length);
		Say.that(t.readAll().toString());
		Say.that(t.times > 1);
	}

	public static function noted():Void {
		var n = new Noting("a b");
		Say.that(n.readUntil(" ".code));
		Say.that(n.readByte());
		Say.that(n.seen);
		Say.that(n.readLine());
		Say.that(n.seen.length);
	}

	public static function counted():Void {
		var c = new Counting();
		c.writeByte(49);
		c.writeString("abc");
		Say.that(c.count);
		c.writeInt32(0x31323334);
		Say.that(c.getBytes().toString());
		Say.that(c.count);
	}
}
