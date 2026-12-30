package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;

/** The fields of a structure. What a field holds is worked out when it is asked for, as a structure may hold itself. */
class Structure {
	/** The fields as they are written down. */
	public var fields(default, null):Array<{name:String, t:CType, ?meta:Metadata}>;

	/** What the fields hold, as far as it is known already. */
	var kinds:Map<String, Kind>;

	/** Whose names the types are written with. */
	var within:Null<Interp>;

	/** What is put in for the type parameters. */
	var bound:Null<Map<String, Kind>>;

	/** The types a typedef brings along for its values with `@:using`, or null for none. */
	public var brings(default, null):Null<Array<Dynamic>> = null;

	/**
	 * @param fields The fields as they are written down.
	 * @param within Whose names the types are written with.
	 * @param bound What is put in for the type parameters.
	 * @param kinds What the fields hold, where that is known already.
	 */
	public function new(fields:Array<{name:String, t:CType, ?meta:Metadata}>, within:Null<Interp>, ?bound:Map<String, Kind>, ?kinds:Map<String, Kind>) {
		this.fields = fields;
		this.within = within;
		this.bound = bound;
		this.kinds = kinds ?? [];
	}

	/**
	 * @param held What each field of a literal holds.
	 * @param spare The fields that a value may lack, or null for none.
	 * @return The structure with those fields.
	 */
	public static function of(held:Array<{name:String, kind:Kind}>, ?spare:Array<String>):Structure {
		var kinds:Map<String, Kind> = [for (field in held) field.name => field.kind];
		return new Structure([
			for (field in held)
				spare != null && spare.contains(field.name) ? {name: field.name, t: null, meta: [{name: ':optional', params: null}]} : {name: field.name, t: null}
		], null, null, kinds);
	}

	/** What `position` answers. */
	static var placed:Null<Structure> = null;

	/** @return The structure `haxe.PosInfos` stands for. */
	public static function position():Structure {
		if (placed != null)
			return placed;

		placed = of([
			{name: 'fileName', kind: KText},
			{name: 'lineNumber', kind: KInt},
			{name: 'className', kind: KText},
			{name: 'methodName', kind: KText},
			{name: 'customParams', kind: KNull(KArray(KAny, true))}
		]);
		placed.fields[4].meta = [{name: ':optional', params: null}];
		return placed;
	}

	/**
	 * @param name A field.
	 * @return What it holds, or null when there is no such field.
	 */
	public function kindOf(name:String):Null<Kind> {
		var known:Null<Kind> = kinds.get(name);
		if (known != null)
			return known;

		for (field in fields)
			if (field.name == name) {
				var found:Kind = Types.kindOf(field.t, within, bound);
				if (ExprTools.isOptionalField(field))
					found = Types.nullable(found);
				kinds.set(name, found);
				return found;
			}

		return null;
	}

	/** @return Whether it is that of a structure written as a value, whose fields nobody declared. */
	public inline function isLiteral():Bool {
		return within == null;
	}

	/**
	 * @param name A field.
	 * @return Whether a value may lack it.
	 */
	public function isOptional(name:String):Bool {
		for (field in fields)
			if (field.name == name)
				return ExprTools.isOptionalField(field);
		return true;
	}

	/**
	 * @param types The types a typedef brings along for its values.
	 * @return This structure with them.
	 */
	public function bringing(types:Array<Dynamic>):Structure {
		var made:Structure = new Structure(fields, within, bound, kinds);
		made.brings = types;
		return made;
	}

	/** @return Whether it is what `haxe.PosInfos` stands for. */
	public function isPosition():Bool {
		var names:Array<String> = ['fileName', 'lineNumber', 'className', 'methodName'];
		return fields.length == 5 && Lambda.foreach(names, name -> Lambda.exists(fields, field -> field.name == name));
	}

	/**
	 * @param put What is put in for type parameters that are still open.
	 * @return This structure with them.
	 */
	public function with(put:Map<String, Kind>):Structure {
		if (within == null)
			return new Structure(fields, null, null, [for (name => kind in kinds) name => Types.substitute(kind, put)]);

		var all:Map<String, Kind> = put.copy();
		if (bound != null)
			for (name => kind in bound)
				all.set(name, Types.substitute(kind, put));

		var made:Structure = new Structure(fields, within, all);
		made.brings = brings;
		return made;
	}
}
#end
