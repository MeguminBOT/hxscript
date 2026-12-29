package hxscript.types;

import hxscript.runtime.Interp;
import hxscript.syntax.Expr;

/** A function of an abstract that serves one of its operators. */
class AbstractOperator {
	/** Its name. */
	public var name:String;

	/**
	 * The types of its operands. The value it is called on is left out for one that is not static, and so is a last
	 * parameter that is told where the operator stands.
	 */
	public var takes:Array<Null<CType>>;

	/** The names of its parameters. */
	public var names:Array<String>;

	/** The type it answers, if it says so. */
	public var returns:Null<CType>;

	/** Whether both operands are arguments of it. */
	public var isStatic:Bool;

	/** Whether `@:commutative` lets the operands come the other way round. */
	public var commutative:Bool;

	/** Whether it only names the operator, which then works on the values themselves. */
	public var isBuiltin:Bool;

	/**
	 * @param f The field.
	 * @param fun Its function.
	 */
	public function new(f:FieldDecl, fun:FunctionDecl) {
		name = f.name;
		takes = [for (a in fun.args) a.t];
		if (takes.length > 0 && Interp.isPosInfos(takes[takes.length - 1]))
			takes.pop();
		names = [for (a in fun.args) a.name];
		returns = fun.ret;
		isStatic = f.access.contains(AStatic);
		isBuiltin = fun.expr == null;
		commutative = false;

		if (f.meta != null)
			for (entry in f.meta)
				if (entry.name == ':commutative')
					commutative = true;
	}

	/** @return Whether a parameter says that it may be null. */
	public static function isNullable(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Null'], _) | CTOpt(_): true;
			case CTParent(inner): isNullable(inner);
			case _: false;
		}
	}

	/**
	 * @param meta What stands before the function.
	 * @return The operators it serves, see `symbol`.
	 */
	public function symbols(meta:Metadata):Array<String> {
		var operands:Int = takes.length;
		var found:Array<String> = [];

		for (entry in meta) {
			var symbol:Null<String> = null;
			if (entry.name == ':arrayAccess')
				symbol = operands > 1 ? '[]=' : '[]';
			else if (entry.name == ':resolve')
				symbol = operands > (isStatic ? 2 : 1) ? '.=' : '.';
			else if (entry.name == ':op' && entry.params != null && entry.params.length > 0)
				symbol = AbstractOperator.symbol(entry.params[0], operands);

			if (symbol != null)
				found.push(symbol);
		}

		return found;
	}

	/**
	 * Names the operator an `@:op(...)` declares.
	 *
	 * @param shape What stands in the brackets.
	 * @param args How many operands the function takes besides the value.
	 * @return The symbol of a binary one, with `u` in front for a prefix one and `p` for a postfix one, `[]` and `[]=` for
	 *         an element, `.` and `.=` for a field, `()` for a call. Null for anything else.
	 */
	public static function symbol(shape:Expr, args:Int):Null<String> {
		return switch (ExprTools.expr(shape)) {
			case EBinop(op, _, _): op;
			case EUnop(op, prefix, _): (prefix ? 'u' : 'p') + op;
			case EArrayDecl(items) if (items.length == 0): args > 1 ? '[]=' : '[]';
			case EField(_, _, _): args > 1 ? '.=' : '.';
			case ECall(_, _): '()';
			case _: null;
		}
	}
}
