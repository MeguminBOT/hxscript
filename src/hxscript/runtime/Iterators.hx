package hxscript.runtime;

import haxe.Constraints.IMap;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedAbstractValue;

/**
 * Iterators of the standard library's own types.
 *
 * Their methods are inline, so a build only keeps them where something typed asks for them, and reflection finds
 * none otherwise. Asking here is what keeps them.
 */
class Iterators {
	/**
	 * @param v Something walked with `for`.
	 * @return Its iterator, or null when it is of none of the types known here.
	 */
	public static function of(v:Dynamic):Null<Iterator<Dynamic>> {
		if (v is String)
			return cast toIterator(new haxe.iterators.StringIterator(v));
		if (v is haxe.ds.List)
			return toIterator((v : haxe.ds.List<Dynamic>).iterator());
		if (v is IMap)
			return (v : IMap<Dynamic, Dynamic>).iterator();

		return null;
	}

	/**
	 * @param v Something walked with `for (key => value in v)`.
	 * @return Its iterator, or null when it is of none of the types known here.
	 */
	public static function ofPairs(v:Dynamic):Null<KeyValueIterator<Dynamic, Dynamic>> {
		if (v is IMap)
			return (v : IMap<Dynamic, Dynamic>).keyValueIterator();
		if (v is Array)
			return (v : Array<Dynamic>).keyValueIterator();
		if (v is String)
			return cast toIterator(new haxe.iterators.StringKeyValueIterator(v));
		if (v is haxe.ds.List)
			return toIterator((v : haxe.ds.List<Dynamic>).keyValueIterator());

		return null;
	}

	/**
	 * @param v A value of an abstract a script declared, walked with `for`.
	 * @param pairs Whether its keys are asked for as well.
	 * @return What is walked in its place, which its own `iterator` or `keyValueIterator` says, or the value underneath
	 *         where the abstract hands these on. Null when it has nothing of the kind.
	 */
	public static function ofAbstract(v:ScriptedAbstractValue, pairs:Bool):Dynamic {
		var owner:ScriptedAbstract = v.owner;
		var name:String = pairs ? 'keyValueIterator' : 'iterator';

		if (!pairs && owner.hasField('hasNext') && owner.hasField('next')) {
			var held:Dynamic = v.boxed;

			function step(method:String):Dynamic {
				var answer:Dynamic = owner.callField(held, method, []);
				var left:Null<Variable> = Interp.takeReassigned();
				if (left != null)
					held = left.r;
				return answer;
			}

			return new CallIterator(() -> step('hasNext') == true, () -> step('next'));
		}
		if (owner.hasField(name))
			return owner.callField(v.boxed, name, []);
		return owner.forwards(name) ? (v.below() : Dynamic) ?? v.boxed : null;
	}

	/** @return What walks a value of a script's abstract by index, when it has a length and `[]`, or null. */
	public static function byIndex(v:ScriptedAbstractValue):Dynamic {
		var owner:ScriptedAbstract = v.owner;
		if (!owner.ops.exists('[]') || !(owner.hasField('get_length') || owner.forwards('length')))
			return null;

		var at:Int = 0;
		return new CallIterator(() -> at < (owner.getField(v.boxed, 'length') : Int), () -> owner.callField(v.boxed, owner.ops.get('[]'), [at++]));
	}

	/** Gives an iterator the type every other has, which is what keeps its methods in a build. */
	public static inline function toIterator<T>(it:Iterator<T>):Iterator<T> {
		return it;
	}
}

/** An iterator made of two functions. */
@:keep
class CallIterator {
	var more:Void->Bool;
	var take:Void->Dynamic;

	/**
	 * @param more Whether anything is left.
	 * @param take The next value.
	 */
	public function new(more:Void->Bool, take:Void->Dynamic) {
		this.more = more;
		this.take = take;
	}

	public function hasNext():Bool {
		return more();
	}

	public function next():Dynamic {
		return take();
	}
}
