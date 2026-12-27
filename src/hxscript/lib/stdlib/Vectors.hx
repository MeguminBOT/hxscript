package hxscript.lib.stdlib;

/**
 * What `haxe.ds.Vector` does with its data, whatever the elements are.
 *
 * The data is an array, which the host's own vectors of numbers keep in another form than one of anything, so nothing
 * here says what the elements are. Haxe's own interpreter has a type for it.
 */
@:keep
class Vectors {
	#if eval
	public static function create(length:Int, value:Dynamic):Dynamic {
		var made:eval.Vector<Dynamic> = new eval.Vector<Dynamic>(length);
		for (i in 0...length)
			made[i] = value;
		return made;
	}

	public static function length(data:eval.Vector<Dynamic>):Int {
		return data.length;
	}

	public static function get(data:eval.Vector<Dynamic>, index:Int):Dynamic {
		return data[index];
	}

	public static function set(data:eval.Vector<Dynamic>, index:Int, value:Dynamic):Dynamic {
		return data[index] = value;
	}

	public static function toArray(data:eval.Vector<Dynamic>):Array<Dynamic> {
		return data.toArray();
	}

	public static function fromArrayCopy(array:Array<Dynamic>):Dynamic {
		return eval.Vector.fromArrayCopy(array);
	}
	#else
	public static function create(length:Int, value:Dynamic):Dynamic {
		return [for (_ in 0...length) value];
	}

	public static function length(data:Dynamic):Int {
		return data.length;
	}

	public static function get(data:Dynamic, index:Int):Dynamic {
		return data[index];
	}

	public static function set(data:Dynamic, index:Int, value:Dynamic):Dynamic {
		return data[index] = value;
	}

	public static function toArray(data:Dynamic):Dynamic {
		return data.copy();
	}

	public static function fromArrayCopy(array:Dynamic):Dynamic {
		return array.copy();
	}
	#end

	public static function copy(data:Dynamic):Dynamic {
		return data.copy();
	}

	public static function fill(data:Dynamic, value:Dynamic):Void {
		for (i in 0...length(data))
			set(data, i, value);
	}

	/** Copies elements from one place to another, which may be the same data. */
	public static function blit(from:Dynamic, start:Int, to:Dynamic, at:Int, count:Int):Void {
		var held:Array<Dynamic> = [for (i in 0...count) get(from, start + i)];
		for (i in 0...count)
			set(to, at + i, held[i]);
	}

	public static function sort(data:Dynamic, compare:(Dynamic, Dynamic) -> Int):Void {
		#if eval
		throw 'not yet supported';
		#else
		data.sort(compare);
		#end
	}
}
