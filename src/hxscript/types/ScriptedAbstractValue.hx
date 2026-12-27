package hxscript.types;

import hxscript.syntax.Expr;

/**
 * A value boxed by a script-declared abstract.
 */
class ScriptedAbstractValue extends AbstractValue {
	/** The abstract that declares this value's behavior. */
	public var owner:ScriptedAbstract;

	/** The value this box wraps. */
	public var boxed(get, never):Dynamic;

	/** @return The underlying value this box wraps. */
	inline function get_boxed():Dynamic {
		return __a;
	}

	/**
	 * Boxes a value.
	 *
	 * @param v The underlying value.
	 * @param owner The declaring abstract.
	 */
	public function new(v:Dynamic, owner:ScriptedAbstract) {
		this.owner = owner;
		super(v);
	}

	/**
	 * Converts to one of the abstract's `to` targets. The conversion methods are `@:to`-annotated
	 * fields, so the first one whose declared return type names the target wins. One that declares none is asked, and
	 * its value tells.
	 *
	 * @param t The target type name.
	 * @return The converted value, or null when the abstract declares no such conversion.
	 */
	override public function resolveTo(t:String):Dynamic {
		if (owner == null)
			return null;

		var short:String = t.substr(t.lastIndexOf('.') + 1);
		var undeclared:Bool = false;

		for (f => ret in owner.toTargets) {
			if (ret == null)
				undeclared = true;
			else if (ret == t || ret.substr(ret.lastIndexOf('.') + 1) == short)
				return owner.callField(__a, f, []);
		}

		if (undeclared)
			for (f => ret in owner.toTargets) {
				var made:Dynamic = ret == null ? owner.callField(__a, f, []) : null;
				if (made != null && owner.impl.interp.isOf(made, CTPath(t.split('.'), null)))
					return made;
			}

		return null;
	}

	/** @return The text it adds to another one, which a conversion to `String` decides when there is no `toString`. */
	public function asText():String {
		if (owner != null && !owner.hasField('toString')) {
			var converted:Dynamic = resolveTo('String');
			if (converted != null)
				return converted;
		}

		return toString();
	}

	/** @return The boxed value's own string form, so an abstract prints as what it wraps. */
	public function toString():String {
		if (owner != null && owner.hasField('toString'))
			return owner.callField(__a, 'toString', []);
		return Std.string(__a);
	}
}
