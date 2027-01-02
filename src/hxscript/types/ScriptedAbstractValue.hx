package hxscript.types;

import hxscript.syntax.Expr;

/**
 * A value boxed by a script-declared abstract.
 */
@:access(hxscript.runtime.Interp)
class ScriptedAbstractValue extends AbstractValue {
	/** The abstract that declares this value's behavior. */
	public var owner:ScriptedAbstract;

	/** What is given for the type parameters of the abstract, with full paths, or null when nothing has told so far. */
	public var given(default, null):Null<Array<CType>> = null;

	/** Whether it only stands for a null whose declared type names the abstract, while an operator for that is looked for. */
	public var isAbsent:Bool = false;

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
	 * Takes note of what is given for the type parameters of the abstract, unless that is known.
	 *
	 * @param params That, with full paths.
	 * @param isWritten Whether it stands in the source where the value is made, so that `Dynamic` is meant as such.
	 * @return This value.
	 */
	public function give(params:Null<Array<CType>>, isWritten:Bool = false):ScriptedAbstractValue {
		if (given == null && params != null && params.length > 0 && params.length == owner.params().length && !Lambda.exists(params, isWritten ? TypeParams.mentions : isUnknown))
			given = params;
		return this;
	}

	/** @return It as a value of the abstract its own one is declared over, or null where that is another type. */
	public function below():Null<ScriptedAbstractValue> {
		return owner.impl.interp.madeOf(__a, owner.beneath(given));
	}

	/** @return What it is underneath, which may be a value of another abstract. */
	public function under():Dynamic {
		var box:Null<ScriptedAbstractValue> = below();
		return box == null ? __a : (box : Dynamic);
	}

	/**
	 * @return What a function of its abstract runs on: the value underneath, as one of the abstract that is given for the type
	 *         parameter its own one is declared over where that is so.
	 */
	public function inner():Dynamic {
		if (given != null && __a != null) {
			var under:Null<ScriptedAbstractValue> = below();
			if (under != null)
				return under;
		}
		return __a;
	}

	/** @return Whether a type says nothing about its values. */
	static function isUnknown(t:CType):Bool {
		return t.match(CTPath(['Dynamic'] | ['Any'], _)) || TypeParams.mentions(t);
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

	/** @return What it is where `Dynamic` is written: what its conversion to that gives, else the value it wraps. */
	public function asDynamic():Dynamic {
		if (owner != null)
			for (f => ret in owner.toTargets)
				if (ret == 'Dynamic')
					return owner.callField(__a, f, []);
		return AbstractTools.underlying(this);
	}

	/** @return The text it adds to another one, which a conversion to `String` decides when there is no `toString`. */
	public function asText():String {
		if (owner != null && !owner.hasField('toString')) {
			var made:Dynamic = AbstractTools.leave(this, CTPath(['String'], null), owner.impl.interp);
			if (made != AbstractTools.NOWHERE)
				return Std.string(made);
		}

		return asString();
	}

	/** @return What `Std.string` and `trace` make of it, which its `toString` decides. */
	public function asString():String {
		return (owner != null && owner.hasField('toString')) ? owner.callField(__a, 'toString', []) : toString();
	}

	/** @return The text of what it wraps, which is all a list or a structure shows of it. */
	@:keep public function toString():String {
		return Std.string(__a);
	}
}
