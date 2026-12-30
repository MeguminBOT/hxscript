package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.types.Inlined;
import hxscript.types.ScriptedClass;

/** What the name of a member stands for in an inline method that runs where there is no object, see `Inlined`. */
@:access(hxscript.types.ScriptedClass)
class Vacant extends Variable {
	/**
	 * @param type The class the method is declared in.
	 * @param field The member, which that class or one above it declares.
	 */
	public function new(type:ScriptedClass, field:FieldDecl) {
		super(null);
		isFinal = true;

		switch (field.kind) {
			case KFunction(_):
				ref = Reflect.makeVarArgs(args -> type.callAlone(field.name, args));
			case KVar(v):
				if (v.get == 'get' && type.runsAlone('get_${field.name}'))
					get = v.get;
				if (v.set == 'set' && type.runsAlone('set_${field.name}'))
					set = v.set;
		}
	}
}
