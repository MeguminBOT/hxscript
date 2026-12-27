package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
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

	/** The functions that may put another value in the place of the one they are called on. */
	var changing:Map<String, Bool> = [];

	/** The functions that call one of those on their own value. */
	var handing:Map<String, Bool> = [];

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
		readChanges();
	}

	/** @return Whether a function may put another value in the place of the one it is called on. */
	public inline function isChanging(name:String):Bool {
		return changing.exists(name);
	}

	/** @return Whether a function keeps the value it is called on where others can change it. */
	public inline function sharesSelf(name:String):Bool {
		return name == ScriptedAbstract.CTOR ? handing.exists(name) : changing.exists(name);
	}

	/**
	 * @param symbol An operator.
	 * @return Whether one of the functions that serve it may put another value in the place of its first operand.
	 */
	public function isChangedBy(symbol:String):Bool {
		var declared:Null<Array<AbstractOperator>> = operators.get(symbol);
		return declared != null && Lambda.exists(declared, o -> changing.exists(o.name));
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

	/** Finds the functions that change the value they are called on, themselves or through another one. */
	function readChanges():Void {
		var bodies:Map<String, Expr> = [];
		for (name => field in shape.statics)
			switch (field.kind) {
				case KFunction(fn) if (fn.expr != null && shape.isReceiver(name)): bodies.set(name, fn.expr);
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
