package hostaim;

/** Changes members by name, the way tweens of game libraries do. */
class Easing {
	public static function halfway(target:Dynamic, values:Dynamic):Dynamic {
		for (name in Reflect.fields(values)) {
			var from:Dynamic = Reflect.getProperty(target, name);
			if (from == null)
				throw 'no property $name';
			var to:Float = Reflect.field(values, name);
			Reflect.setProperty(target, name, from + (to - from) / 2);
		}
		return target;
	}

	public static function read(target:Dynamic, name:String):Dynamic {
		return Reflect.getProperty(target, name);
	}

	public static function call(target:Dynamic, name:String, with:Array<Dynamic>):Dynamic {
		return Reflect.callMethod(target, Reflect.field(target, name), with);
	}
}

/** A list whose members hold lists of the same kind: the typedef is no structure, but names itself. */
typedef Branches = Array<{name:String, below:Branches}>;

/** Takes and gives such a list. */
class Tree {
	public static function names(of:Branches):Array<String> {
		var into:Array<String> = [];
		for (one in of) {
			into.push(one.name);
			for (name in names(one.below))
				into.push(one.name + "/" + name);
		}
		return into;
	}

	public static function line(names:Array<String>):Branches {
		return names.length == 0 ? [] : [{name: names[0], below: line(names.slice(1))}];
	}
}
