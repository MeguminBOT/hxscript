package hxscript.types;

import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;

/**
 * The first values of the variables a class gives its instances, and when they are due.
 *
 * Haxe puts them in front of the constructor's body, the last declared first, so those of a class are there before the
 * constructor of the class above runs, whose own first values come with it. It refuses one that names a member of the
 * instance. A script may write one all the same: such an instance gets all its values before any constructor runs, those
 * of the topmost class first and in the order declared, so that a value finds the ones written before it.
 */
class FirstValues {
	/** The variables that have one, in the order they get it. */
	public var fields(default, null):Array<FieldDecl> = [];

	/** The members of the instance that they name, or null when they name none. */
	public var names(default, null):Null<Array<String>> = null;

	/** Whether the constructor the class declares runs the one above. */
	public var asksAbove(default, null):Bool = false;

	/** @param t The class. */
	public function new(t:ScriptedClass) {
		for (field in @:privateAccess t.decl.fields)
			switch (field.kind) {
				case KVar({expr: expr}) if (expr != null && !field.access.contains(AStatic)):
					fields.unshift(field);
				case _:
			}

		for (field in fields)
			switch (field.kind) {
				case KVar(v):
					var own:Map<String, Bool> = new Map();
					locals(v.expr, own, false);
					search(v.expr, t, own);
				case KFunction(_):
			}

		if (names != null)
			fields.reverse();

		var declared:Null<FunctionDecl> = t.constructorDeclared();
		asksAbove = declared != null && declared.expr != null && asks(declared.expr);
	}

	/** Notes the members of the instance an expression names. */
	function search(e:Expr, t:ScriptedClass, own:Map<String, Bool>):Void {
		switch (e.e) {
			case EField({e: EIdent('this')}, name, _):
				(names ??= []).push(name);
			case EIdent(id) if (id == 'this' || (!own.exists(id) && t.hasMember(id))):
				(names ??= []).push(id);
			case _:
				ExprTools.iter(e, inner -> search(inner, t, own));
		}
	}

	/** Collects the names an expression declares. */
	static function locals(e:Expr, own:Map<String, Bool>, isPattern:Bool):Void {
		switch (e.e) {
			case EIdent(id) if (isPattern):
				own.set(id, true);
			case EVar(id, _, _, _, _, _, _):
				own.set(id, true);
			case EFor(id, _, _):
				own.set(id, true);
			case EForGen({e: EBinop('in', names, _)}, _):
				locals(names, own, true);
			case EFunction(args, _, name, _, _):
				for (arg in args)
					own.set(arg.name, true);
				if (name != null)
					own.set(name, true);
			case ETry(_, name, _, _, others):
				own.set(name, true);
				if (others != null)
					for (other in others)
						own.set(other.v, true);
			case ESwitch(_, cases, _):
				for (line in cases)
					for (value in line.values)
						locals(value, own, true);
			case _:
		}

		ExprTools.iter(e, inner -> locals(inner, own, isPattern));
	}

	/** @return Whether an expression runs the constructor of the class above. */
	static function asks(e:Expr):Bool {
		return switch (e.e) {
			case ECall({e: EIdent('super')}, _): true;
			case EFunction(_, _, _, _, _): false;
			case _:
				var found:Bool = false;
				ExprTools.iter(e, inner -> found = found || asks(inner));
				found;
		}
	}
}
