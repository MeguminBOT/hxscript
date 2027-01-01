package twins.system;

#if sys
import haxe.io.Bytes;
import haxe.io.Eof;
import sys.FileSystem;
import sys.io.File;
import sys.io.FileInput;
import sys.io.FileOutput;
import sys.io.Process;
#end

/** Files and programs, which a host has that keeps what talks to them. */
class Files {
	#if sys
	/** @return A folder of its own that holds nothing. */
	static function folder(name:String):String {
		var at:String = (Sys.getEnv("TMPDIR") ?? Sys.getEnv("TEMP") ?? "/tmp") + "/hxscript-twin-" + name;
		if (!FileSystem.exists(at))
			FileSystem.createDirectory(at);
		for (left in FileSystem.readDirectory(at))
			FileSystem.deleteFile(at + "/" + left);
		return at;
	}
	#end

	public static function texts():Void {
		#if sys
		var at:String = folder("texts");
		File.saveContent('$at/one.txt', "one\ntwo");
		Say.that(File.getContent('$at/one.txt'));
		Say.that(FileSystem.stat('$at/one.txt').size);
		Say.that(FileSystem.isDirectory(at));
		Say.that(FileSystem.isDirectory('$at/one.txt'));
		File.copy('$at/one.txt', '$at/two.txt');
		FileSystem.rename('$at/one.txt', '$at/three.txt');
		var names:Array<String> = FileSystem.readDirectory(at);
		names.sort(Reflect.compare);
		Say.that(names);
		for (name in names)
			FileSystem.deleteFile('$at/$name');
		FileSystem.deleteDirectory(at);
		Say.that(FileSystem.exists(at));
		#end
	}

	public static function streams():Void {
		#if sys
		var at:String = folder("streams") + "/lines.txt";
		var out:FileOutput = File.write(at, false);
		out.writeString("one\n");
		out.close();
		out = File.append(at);
		out.writeString("two\nthree");
		out.flush();
		Say.that(out.tell() >= 0);
		out.close();
		var from:FileInput = File.read(at);
		Say.that(from.readLine());
		Say.that(from.tell());
		from.seek(1, SeekCur);
		Say.that(from.readLine());
		Say.that(from.eof());
		try {
			while (true)
				Say.that(from.readLine());
		} catch (e:Eof)
			Say.that("end");
		from.seek(0, SeekBegin);
		Say.that(from.readAll().toString());
		from.close();
		FileSystem.deleteFile(at);
		#end
	}

	public static function bytes():Void {
		#if sys
		var at:String = folder("bytes") + "/some.bin";
		var held:Bytes = Bytes.alloc(6);
		for (i in 0...held.length)
			held.set(i, i * 50);
		File.saveBytes(at, held);
		Say.that(File.getBytes(at).toHex());
		var from:FileInput = File.read(at, true);
		from.bigEndian = true;
		Say.that(from.readByte());
		Say.that(from.readUInt16());
		from.bigEndian = false;
		Say.that(from.readUInt16());
		var left:Bytes = Bytes.alloc(4);
		Say.that(from.readBytes(left, 1, 3));
		Say.that(left.toHex());
		from.close();
		FileSystem.deleteFile(at);
		#end
	}

	public static function thereIsNone():Void {
		#if sys
		var at:String = folder("none") + "/none.txt";
		Say.that(FileSystem.exists(at));
		Say.that(try File.getContent(at) catch (e:Dynamic) "not read");
		Say.that(try { File.read(at); "read"; } catch (e:Dynamic) "not opened");
		Say.that(try { FileSystem.deleteFile(at); "deleted"; } catch (e:Dynamic) "not deleted");
		Say.that(try { File.saveContent('$at/deeper.txt', "one"); "saved"; } catch (e:haxe.Exception) "not saved");
		#end
	}

	public static function programs():Void {
		#if sys
		var run:Process = new Process("echo one");
		Say.that(run.stdout.readLine());
		Say.that(run.exitCode());
		run.close();
		var other:Process = new Process("exit 4");
		Say.that(other.exitCode());
		other.close();
		#end
	}
}
