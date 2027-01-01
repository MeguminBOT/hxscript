package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.syntax.Outline;
import hxscript.syntax.Spot;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.TypeParams;

/**
 * The members that scripts of a world give the word `null`, or compare with it. Haxe refuses both of a number and of a truth
 * value, so such a member is meant to hold null, whatever its first value is. So is one that has no first value.
 */
@:access(hxscript.types.ScriptedClass)
class Nulled {
	/** What stands before the name of a field of a structure. */
	public static inline var STRUCTURE:String = '{}.';

	/** What stands before the name of a member of something nothing tells the type of. */
	public static inline var ANY:String = '?.';

	/** At which levels it is so, as bits, by what a member is known by. */
	var levels:Map<String, Int> = [];

	/** Whether the type of a member is written, or that of what it answers, as far as that was asked. */
	var typed:Map<String, Bool> = [];

	/** The members that have a value where they are declared, but no type. */
	var begun:Map<String, {by:ScriptedClass, whole:Spot}> = [];

	/** @param world The world. */
	public function new(world:Environment) {
		for (module in world.modules)
			for (type in module.inOrder()) {
				var held:Null<ScriptedClass> = type is ScriptedClass ? cast type : type is ScriptedAbstract ? (cast type : ScriptedAbstract).impl : null;
				if (held == null)
					continue;
				var outline:Outline = held.outline();
				for (piece in outline.pieces) {
					look(held, piece.name, outline.whole(piece), () -> world.isCompared(piece.name));
					if (piece.root.e.match(EVar(_, null, _, _, _, _, _)))
						begun.set(key(held, piece.name), {by: held, whole: outline.whole(piece)});
				}
				for (field in held.decl.fields)
					switch (field.kind) {
						case KVar({type: null, expr: null}): note(key(held, field.name), -1);
						case KVar({type: _ != null => true}) | KFunction({ret: _ != null => true}): typed.set(key(held, field.name), true);
						case _:
					}
			}
	}

	/** Goes through what is written for a member of a class. */
	function look(by:ScriptedClass, member:String, whole:Spot, isResultAsked:Void->Bool):Void {
		whole.visit(function(use:Spot):Bool {
			switch (use.e.e) {
				case EIdent(name) | EField(_, name, _):
					var at:Int = use.nulled(isResultAsked);
					if (at != 0 && (use.e.e.match(EField(_, _, _)) || use.declaration(name) == null)) {
						note(by.telling().keyOf(use), at);
					}
				case EReturn(v):
					var at:Int = Spot.nothingIn(v);
					if (at != 0 && use.within()?.isWhole == true)
						note(key(by, member), at);
				case _:
			}
			return false;
		});
	}

	function note(key:Null<String>, at:Int):Void {
		if (key != null)
			levels.set(key, (levels.get(key) ?? 0) | at);
	}

	/**
	 * @param type A class.
	 * @param name A member of it.
	 * @return What that is known by here.
	 */
	public static function key(type:ScriptedClass, name:String):String {
		return TypeParams.home(type, name).path + '.' + name;
	}

	/**
	 * @param key What a member is known by.
	 * @return At which levels it is so, as bits, see `Spot.nulled`.
	 */
	public function at(key:String):Int {
		return isTyped(key) ? 0 : (levels.get(key) ?? 0) | (levels.get(ANY + key.substr(key.lastIndexOf('.') + 1)) ?? 0);
	}

	/** @return Whether the type of a member is written, or that of what it answers, so that it does not matter what a script does with it. */
	public function isTyped(key:String):Bool {
		if (!typed.exists(key)) {
			typed.set(key, false);
			var from:Null<{by:ScriptedClass, whole:Spot}> = begun.get(key);
			if (from != null)
				typed.set(key, new Origin(from.by.interp, from.by).isWritten(from.whole));
		}
		return typed.get(key);
	}
}
