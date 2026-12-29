package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.types.AbstractOperator;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;

/**
 * Which functions of an abstract may put another value in the place of the one they are called on. The compiled form of
 * such a function takes that value in a list of one, and leaves there what it became.
 */
@:access(hxscript.types.ScriptedClass)
class Changes {
	/** Those functions. */
	var changing:Map<String, Bool> = [];

	/** The functions that call one of those on their own value. */
	var handing:Map<String, Bool> = [];

	/** The functions that serve each operator, in the order declared. */
	var operators:Map<String, Array<AbstractOperator>>;

	/** @param type The abstract. */
	public function new(type:ScriptedAbstract) {
		operators = type.operators;

		var bodies:Map<String, Expr> = [];
		for (field in type.impl.decl.fields)
			switch (field.kind) {
				case KFunction(fn) if (fn.expr != null && type.impl.receivers?.exists(field.name) == true): bodies.set(field.name, fn.expr);
				case _:
			}

		var isOver:Bool = false;
		while (!isOver) {
			isOver = true;
			for (name => body in bodies)
				if (name != ScriptedAbstract.CTOR && !changing.exists(name) && changes(body, true)) {
					changing.set(name, true);
					isOver = false;
				}
		}

		for (name => body in bodies)
			if (changes(body, false))
				handing.set(name, true);
	}

	/** @return Whether a function may put another value in the place of the one it is called on. */
	public inline function isChanging(name:String):Bool {
		return changing.exists(name);
	}

	/** @return Whether a function calls one of those on its own value. */
	public inline function isHanding(name:String):Bool {
		return handing.exists(name);
	}

	/**
	 * @param symbol An operator.
	 * @return Whether one of the functions that serve it may put another value in the place of its first operand.
	 */
	public function isChangedBy(symbol:String):Bool {
		var declared:Null<Array<AbstractOperator>> = operators.get(symbol);
		return declared != null && Lambda.exists(declared, o -> changing.exists(o.name));
	}

	/** @return Whether an expression gives `this` another value, through the functions known to do so or by itself. */
	function changes(e:Expr, isDirect:Bool):Bool {
		return switch (e.e) {
			case EBinop(op, target, _) if ((op == '=' || Frame.isAssignment(op)) && (isSelf(target) && isDirect || isSetting(target))): true;
			case EUnop('++' | '--', _, target) if (isSelf(target) && isDirect || isSetting(target)): true;
			case ECall({e: EIdent(name)} | {e: EField({e: EIdent('abstract')}, name, _)}, _) if (changing.exists(name)): true;
			case _:
				var found:Bool = false;
				ExprTools.iter(e, inner -> found = found || changes(inner, isDirect));
				found;
		}
	}

	static function isSelf(e:Expr):Bool {
		return switch (e.e) {
			case EIdent('this' | 'abstract'): true;
			case EParent(inner): isSelf(inner);
			case _: false;
		}
	}

	/** @return Whether giving something a value calls a function that changes `this`. */
	function isSetting(target:Expr):Bool {
		return switch (target.e) {
			case EParent(inner): isSetting(inner);
			case EIdent(name) | EField({e: EIdent('abstract')}, name, _): changing.exists('set_$name');
			case EArray({e: EIdent('abstract')}, _): isChangedBy('[]=');
			case _: false;
		}
	}
}
#end
