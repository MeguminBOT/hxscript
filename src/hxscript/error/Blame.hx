package hxscript.error;

import haxe.Exception;
import haxe.ValueException;
import hxscript.runtime.ScriptStack;

/**
 * Remembers where in a script an error was raised that says nothing about it itself.
 *
 * An error of the interpreter carries the script's stack. A value a script throws does not, nor does an error of
 * the host's own code called from a script, and by the time either is reported the functions it left are gone from
 * the stack. The innermost of them is the one that knows the line, so it notes the stack here as the error leaves
 * it, and whoever reports the error asks for it.
 */
class Blame {
	/** How many script functions are running, over all interpreters. */
	public static var depth:Int = 0;

	/** What was thrown, for the last error noted. */
	static var thrown:Dynamic = null;

	/** The script's stack where it was raised. */
	static var raisedAt:Null<ScriptStack> = null;

	/** The depth of the last function it left. */
	static var left:Int = -1;

	/**
	 * Notes that an error leaves the function running at the present depth.
	 *
	 * It is still the error noted before when the last function that one left was called by this one and the value
	 * is the same, and then the place noted first stays.
	 *
	 * @param e The error.
	 * @param stack The stack of the interpreter the function runs on.
	 */
	public static function note(e:Exception, stack:ScriptStack):Void {
		if (e is InterpException)
			return;

		var value:Dynamic = valueOf(e);
		if (left != depth + 1 || thrown != value) {
			thrown = value;
			raisedAt = stack.snapshot();
		}

		left = depth;
	}

	/**
	 * @param e An error being reported.
	 * @return The script's stack where it was raised, or null when no script function let it through.
	 */
	public static function of(e:Exception):Null<ScriptStack> {
		return (raisedAt != null && thrown == valueOf(e)) ? raisedAt : null;
	}

	/** Forgets the last error, which a script has dealt with. */
	public static function clear():Void {
		thrown = null;
		raisedAt = null;
		left = -1;
	}

	/** @return What was thrown: the exception itself, or the value it was wrapped around. */
	static function valueOf(e:Exception):Dynamic {
		return (e is ValueException) ? (cast e : ValueException).value : e;
	}
}
