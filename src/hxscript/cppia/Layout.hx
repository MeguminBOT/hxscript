package hxscript.cppia;

#if hxscript_cppia
import hxscript.compile.Layout.Machine;
import hxscript.compile.Layout.Plan;
import hxscript.syntax.Expr;

/**
 * What the types of a batch look like to each other once they are cppia.
 *
 * The place of a value is written as the type cppia keeps it as: `Int`, `Float`, `Bool`, `String`, one of the typed lists
 * `Array.int`, `Array.Float`, `Array.bool` and `Array.String`, `Void` for no result, and `Dynamic` for everything else.
 */
class Layout extends hxscript.compile.Layout {
	override function placeInEnum(arg:Argument):String {
		var place:String = arg.opt == true ? 'Dynamic' : placeOf(arg.t);
		return place == 'Bool' ? 'Dynamic' : place;
	}

	override function placeOfVariable(t:Null<CType>):String {
		return fieldOfType(t);
	}

	override function machineOfFunction(fn:FunctionDecl, isDynamic:Bool):Machine {
		return machineOf(fn, isDynamic, null);
	}

	override function machineOfMethod(plan:Plan, name:String, fn:FunctionDecl, isDynamic:Bool):Machine {
		var machine:Machine = machineOf(fn, isDynamic, lettersOf(plan, name));
		if (name == 'toString' && fn.args.length == 0)
			machine.gives = 'String';
		return machine;
	}

	/** @return How a function is called. */
	public static function machineOf(fn:FunctionDecl, isDynamic:Bool, letters:Null<String>):Machine {
		return {
			args: [
				for (i => arg in fn.args)
					letters != null && i + 1 < letters.length ? placeOfLetter(letters.charCodeAt(i + 1)) : placeOfArgument(arg)
			],
			gives: letters == null ? placeOf(fn.ret) : resultOfLetter(letters.charCodeAt(0), fn.ret),
			isDynamic: isDynamic
		};
	}

	/** @return The place of what an override gives, which the host reads by its own type. */
	static function resultOfLetter(letter:Null<Int>, ret:Null<CType>):String {
		return switch (letter) {
			case 'b'.code: FLAG;
			case 'v'.code if (placeOf(ret) == 'Void'): 'Void';
			case _: placeOfLetter(letter);
		}
	}

	/** The place of a condition for the host, which reads it as the number it is there. */
	public static inline var FLAG:String = 'Flag';

	/** @return The place of a letter of a host's method. */
	static function placeOfLetter(letter:Null<Int>):String {
		return switch (letter) {
			case 'i'.code: 'Int';
			case 'f'.code: 'Float';
			case 'b'.code: 'Bool';
			case 's'.code | 'S'.code: 'String';
			case _: 'Dynamic';
		}
	}

	/** @return The place of an argument, which has to be able to be null where it may be left out. */
	public static function placeOfArgument(arg:Argument):String {
		return arg.opt == true || arg.value != null ? 'Dynamic' : placeOf(arg.t);
	}

	/** @return The place of a value of a written type. */
	public static function placeOf(t:Null<CType>):String {
		return switch (t) {
			case CTPath([name = 'Int' | 'Float' | 'Bool' | 'String' | 'Void'], _): name;
			case _: 'Dynamic';
		}
	}

	/** @return The place of a variable of a class, where a typed list is kept as one so that whoever writes it by name fits it. */
	public static function fieldOfType(t:Null<CType>):String {
		var list:Null<String> = listOf(t);
		if (list != null)
			return list;
		var place:String = placeOf(t);
		return place == 'Bool' && !Config.nativeBoolSlots ? 'Dynamic' : place;
	}

	/** @return The name of the typed list a written type stands for, or null when it is none that is read in place. */
	public static function listOf(t:Null<CType>):Null<String> {
		return switch (t) {
			case CTPath(['Array'], [CTPath([name], _)]): listHolding(name);
			case _: null;
		}
	}

	/** @return The name of the list that holds nothing but values of a basic type, or null. */
	public static function listHolding(name:String):Null<String> {
		return switch (name) {
			case 'Int': 'Array.int';
			case 'Float': 'Array.Float';
			case 'Bool': 'Array.bool';
			case 'String': 'Array.String';
			case _: null;
		}
	}
}
#end
