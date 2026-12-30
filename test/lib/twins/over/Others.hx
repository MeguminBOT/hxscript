package twins.over;

import haxe.Exception;
import haxe.exceptions.ArgumentException;
import haxe.exceptions.NotImplementedException;
import haxe.exceptions.PosException;
import haxe.http.HttpBase;
import haxe.io.Bytes;
import haxe.io.BytesInput;
import haxe.io.BytesOutput;
import haxe.zip.Entry;
import haxe.zip.Reader;
import haxe.zip.Writer;

class Denied extends ArgumentException {
	public var level:Int;

	public function new(what:String, level:Int) {
		super(what, "denied " + what);
		this.level = level;
	}
}

class Later extends NotImplementedException {
	override public function toString():String return "later: " + super.toString();
}

class Placed extends PosException {
	public function line():Int return posInfos.lineNumber;
}

class Placeless extends Placed {}

/** Answers without asking anyone. */
class Canned extends HttpBase {
	public var asked:Array<String> = [];

	override public function request(?post:Bool):Void {
		asked.push((post == true ? "post " : "get ") + url + " " + [for (p in params) p.name + "=" + p.value].join("&"));
		onStatus(url == "none" ? 404 : 200);
		if (url == "none")
			onError("not there");
		else
			success(Bytes.ofString("body of " + url));
	}

	override public function setHeader(name:String, value:String) {
		super.setHeader(name.toLowerCase(), value);
	}

	public function header(name:String):String {
		for (h in headers)
			if (h.name == name)
				return h.value;
		return null;
	}
}

class Titled extends Writer {
	public var names:Array<String> = [];

	override public function writeEntryHeader(f:Entry):Void {
		names.push(f.fileName);
		super.writeEntryHeader(f);
	}
}

class Listing extends Reader {
	public var found:Int = 0;

	override public function readEntryHeader():Entry {
		var e:Entry = super.readEntryHeader();
		if (e != null) {
			found++;
			e.fileName = "/" + e.fileName;
		}
		return e;
	}
}

/** Classes over exceptions of the library with a place, over what asks for a page, and over what reads and writes archives. */
class Others {
	static function thrown(e:Exception):String {
		return try throw e catch (e:Denied) "denied " + e.level + " " + e.argument + " " + e.message catch (e:NotImplementedException) "later " + e.message catch (e:PosException) "at " + e.message catch (e:Exception) "other " + e.message;
	}

	public static function exceptions():Void {
		Say.that(thrown(new Denied("door", 3)));
		Say.that(thrown(new Later()));
		Say.that(thrown(new Placed("here")));
		Say.that(thrown(new Exception("plain")));
		var d = new Denied("x", 1);
		Say.that((d is PosException) + "," + (d is ArgumentException) + "," + (d is NotImplementedException));
		Say.that(StringTools.startsWith(new Later("soon").toString(), "later: soon in "));
		Say.that(StringTools.startsWith(d.toString(), "denied x in "));
		var p = new Placed("a", d);
		Say.that(p.previous == d);
		Say.that(p.line() > 0);
		Say.that(p.posInfos.methodName);
		var q = new Placeless("b", null, {fileName: "f", lineNumber: 7, className: "c", methodName: "m"});
		Say.that(q.line());
		Say.that(q.toString());
	}

	public static function pages():Void {
		var h = new Canned("home");
		var out:Array<String> = [];
		h.onData = d -> out.push("data " + d);
		h.onStatus = s -> out.push("status " + s);
		h.onError = e -> out.push("error " + e);
		h.setParameter("q", "1");
		h.addParameter("r", "2");
		h.request();
		h.url = "none";
		h.request(true);
		Say.that(out);
		Say.that(h.asked);
		h.setHeader("Accept", "all");
		h.setHeader("ACCEPT", "none");
		Say.that(h.header("accept"));
		var b:HttpBase = new Canned("other");
		b.onBytes = d -> Say.that(d.length);
		b.request(false);
		Say.that(b.responseData);
	}

	public static function archives():Void {
		var o = new BytesOutput();
		var w = new Titled(o);
		var files = new List<Entry>();
		for (name in ["a.txt", "b/c.txt"]) {
			var data = Bytes.ofString("in " + name);
			files.add({fileName: name, fileSize: data.length, fileTime: new Date(2020, 1, 2, 3, 4, 6), compressed: false, dataSize: data.length, data: data, crc32: haxe.crypto.Crc32.make(data)});
		}
		w.write(files);
		Say.that(w.names);
		var r = new Listing(new BytesInput(o.getBytes()));
		var back = r.read();
		Say.that(r.found);
		Say.that([for (f in back) f.fileName + "=" + f.data.toString()]);
	}

	public static function ticks():Void {
		var t = new Ticking(100000);
		t.run();
		t.run();
		t.stop();
		Say.that(t.count);
		t.run = () -> t.count = 50;
		t.run();
		Say.that(t.count);
		Say.that(t.stops);
	}
}

class Ticking extends haxe.Timer {
	public var count:Int = 0;
	public var stops:Int = 0;

	public function new(ms:Int) {
		super(ms);
		run = () -> count++;
	}

	override public function stop():Void {
		stops++;
		super.stop();
	}
}
