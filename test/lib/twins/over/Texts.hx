package twins.over;

import haxe.Serializer;
import haxe.Template;
import haxe.Unserializer;
import haxe.crypto.BaseCode;
import haxe.crypto.Hmac;
import haxe.format.JsonParser;
import haxe.format.JsonPrinter;
import haxe.io.Bytes;

/** A text that is put together, with something around it. */
class Framed extends StringBuf {
	var times:Int = 0;

	public function new(by:String) {
		super();
		add(by);
	}

	public function twice(s:String):Framed {
		add(s);
		add(s);
		times++;
		return this;
	}

	override public function toString():String return "[" + super.toString() + "|" + times + "]";
}

class Noted extends Serializer {
	public var seen:Array<String> = [];

	override public function serialize(v:Dynamic):Void {
		seen.push(Std.string(v));
		super.serialize(v);
	}
}

/** Reads every whole number as one more. */
class More extends Unserializer {
	public var depth:Int = 0;

	override public function unserialize():Dynamic {
		depth++;
		var v:Dynamic = super.unserialize();
		return v is Int ? (v : Int) + 1 : v;
	}
}

/** Knows a name that is nowhere in what it is given. */
class Naming extends Template {
	var name:String;

	public function new(text:String, name:String) {
		this.name = name;
		super("::if (hidden != null)::" + text + "::else::none::end::");
	}

	override function resolve(v:String):Dynamic {
		return switch (v) {
			case "hidden": name;
			case "size": name.length;
			case _: super.resolve(v);
		}
	}
}

class Halves extends BaseCode {
	public var asked:Int = 0;

	public function new() super(Bytes.ofString("ab"));

	override public function encodeBytes(b:Bytes):Bytes {
		asked++;
		return super.encodeBytes(b);
	}
}

class Salted extends Hmac {
	var salt:String;

	public function new(salt:String) {
		super(MD5);
		this.salt = salt;
	}

	override public function make(key:Bytes, msg:Bytes):Bytes return super.make(key, Bytes.ofString(salt + msg.toString()));
}

/** Reads a text and gives every list turned around. */
class Turned extends JsonParser {
	public var lists:Int = 0;

	public function new(s:String) super(s);

	public function parsed():Dynamic return doParse();

	override function parseRec():Dynamic {
		var v:Dynamic = super.parseRec();
		if (v is Array) {
			lists++;
			(v : Array<Dynamic>).reverse();
		}
		return v;
	}
}

/** Prints texts in capitals and leaves out what is null. */
class Shouting extends JsonPrinter {
	public function new(?space:String) super(null, space);

	public function print(v:Dynamic):String {
		write("", v);
		return buf.toString();
	}

	override function quote(s:String):Void super.quote(s.toUpperCase());

	override function fieldsString(v:Dynamic, fields:Array<String>):Void {
		fields.sort((a, b) -> a < b ? -1 : a > b ? 1 : 0);
		super.fieldsString(v, [for (f in fields) if (Reflect.field(v, f) != null) f]);
	}
}

/** Classes over what the library reads and writes texts with. */
class Texts {
	public static function framed():Void {
		var f = new Framed("<");
		f.twice("ab").twice("c");
		f.addChar(65);
		f.addSub("wxyz", 1, 2);
		f.add(true);
		f.add(null);
		Say.that(f.toString());
		Say.that(f.length);
		var b:StringBuf = f;
		b.add(3);
		Say.that(b.toString());
		Say.that(Std.string(b));
		Say.that("" + b);
	}

	public static function serialized():Void {
		var s = new Noted();
		s.serialize([1, 2]);
		s.serialize("a");
		s.serialize({x: 1.5});
		Say.that(s.toString());
		Say.that(s.seen.length);
		Say.that(s.seen[1] + s.seen[2] + s.seen[3]);
		Say.that(Unserializer.run(s.toString()));
	}

	public static function unserialized():Void {
		var u = new More(Serializer.run([1, 2, 3]));
		Say.that(u.unserialize());
		Say.that(u.depth);
		u = new More(Serializer.run({a: 5, b: "s"}));
		var o:{a:Int, b:String} = u.unserialize();
		Say.that(o.a + o.b);
	}

	public static function named():Void {
		var t = new Naming("::hidden:: ::given:: ::size::", "me");
		Say.that(t.execute({given: "you"}));
		Say.that(new Naming("::hidden::", null).execute({}));
		Say.that(new Naming("::foreach all::::__current__::::hidden:: ::end::", "x").execute({all: [1, 2]}));
	}

	public static function coded():Void {
		var h = new Halves();
		Say.that(h.encodeString("A"));
		Say.that(h.asked);
		Say.that(h.decodeString("abaaaaba"));
		var plain = new Hmac(MD5).make(Bytes.ofString("k"), Bytes.ofString("saltm")).toHex();
		var salted = new Salted("salt").make(Bytes.ofString("k"), Bytes.ofString("m")).toHex();
		Say.that(plain == salted);
		Say.that(salted.length);
	}

	public static function parsed():Void {
		var p = new Turned('{"a": [1, 2, [3, 4]], "b": "t"}');
		var v:{a:Array<Dynamic>, b:String} = p.parsed();
		Say.that(v.a);
		Say.that(v.b);
		Say.that(p.lists);
		Say.that(try { new Turned("[1,").parsed(); "none"; } catch (e:Dynamic) "threw");
	}

	public static function printed():Void {
		Say.that(new Shouting().print({b: "x", a: ["y", null], c: null}));
		Say.that(new Shouting(" ").print({b: 1}));
		Say.that(new Shouting().print("t"));
	}
}
