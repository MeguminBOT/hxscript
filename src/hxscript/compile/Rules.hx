package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.syntax.Expr;
import hxscript.types.AbstractOperator;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;

/** What an abstract says about its values. */
@:access(hxscript.types.ScriptedAbstract)
@:access(hxscript.types.ScriptedClass)
class Rules {
	/** Its functions and variables, where one that is asked of a value takes that value first. */
	public var shape(default, null):Shape;

	/** The abstract. */
	public var type(default, null):ScriptedAbstract;

	/** Its path. */
	public var path(default, null):String;

	/** Its type parameters. */
	public var params(default, null):Array<String>;

	/** The types it takes values of as they are. */
	public var from(default, null):Array<CType>;

	/** The types its values are taken for as they are. */
	public var to(default, null):Array<CType>;

	/** The functions that make one of another value, in the order declared. */
	public var makers(default, null):Array<FieldDecl> = [];

	/** The functions that make another value of one, in the order declared. */
	public var givers(default, null):Array<FieldDecl> = [];

	/** The functions that serve each operator, in the order declared. */
	public var operators(default, null):Map<String, Array<AbstractOperator>>;

	/** Whether a value goes into another abstract through what lies underneath, as `@:transitive` says. */
	public var isTransitive(default, null):Bool;

	/** Which functions may put another value in the place of the one they are called on. */
	var changes:Changes;

	/** @param shape The functions and variables of the abstract. */
	public function new(shape:Shape) {
		this.shape = shape;
		type = shape.of;
		path = shape.path;

		params = type.decl.params ?? [];
		from = type.from;
		to = type.to;
		operators = type.operators;

		for (field in type.decl.fields)
			if (field.meta != null && field.kind.match(KFunction(_)))
				for (entry in field.meta)
					if (entry.name == ':from')
						makers.push(shape.statics.get(field.name));
					else if (entry.name == ':to' && shape.isReceiver(field.name))
						givers.push(shape.statics.get(field.name));

		isTransitive = Lambda.exists(type.decl.meta ?? [], entry -> entry.name == ':transitive');
		changes = type.changes;
	}

	/** @return Whether a function may put another value in the place of the one it is called on. */
	public inline function isChanging(name:String):Bool {
		return changes.isChanging(name);
	}

	/** @return Whether a function keeps the value it is called on where others can change it. */
	public inline function sharesSelf(name:String):Bool {
		return name == ScriptedAbstract.CTOR ? changes.isHanding(name) : changes.isChanging(name);
	}

	/**
	 * @param symbol An operator.
	 * @return Whether one of the functions that serve it may put another value in the place of its first operand.
	 */
	public inline function isChangedBy(symbol:String):Bool {
		return changes.isChangedBy(symbol);
	}

	/**
	 * @param name A name.
	 * @return The function or property of that name that is asked of a value, or null.
	 */
	public function member(name:String):Null<FieldDecl> {
		return name != ScriptedAbstract.CTOR && shape.isReceiver(name) ? shape.statics.get(name) : null;
	}

	/** @return Whether a field is that of the value underneath, by `@:forward`. */
	public inline function forwards(name:String):Bool {
		return type.forwards(name);
	}

	/** @return Whether its values are taken for what lies underneath them. */
	public function opens():Bool {
		var held:Kind = Types.plain(KAbstract(type, []));
		return Lambda.exists(to, t -> Types.same(Types.plain(Types.kindOf(t, shape.scope)), held));
	}
}
#end
