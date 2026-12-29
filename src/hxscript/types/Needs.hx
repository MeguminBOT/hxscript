package hxscript.types;

import hxscript.runtime.Interp;
import hxscript.runtime.Reference;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;

using StringTools;
using hxscript.types.TypeTools;

/** What a piece of a script names, as far as that tells what has to be there before it runs. */
enum Mention {
	/** A class. */
	MType(of:ScriptedClass);

	/**
	 * A static of a class. `isBare` tells that it is written without the class, as only the class itself can, or only
	 * assigned to: what does so takes the static as it is by then.
	 */
	MStatic(of:ScriptedClass, name:String, isBare:Bool);

	/** A new object of a class. */
	MNew(of:ScriptedClass);

	/** A function of a class that may be called without a word of it. */
	MMaybe(of:ScriptedClass, name:String);

	/** A member of something whose type nothing here knows. */
	MMember(name:String);
}

/**
 * What the first values of the statics of some modules name, and the functions they call.
 *
 * Haxe finds that out from typed code, to give each class its first values behind those it needs. A script has no types to
 * go by, so what is called on an object is taken for any method of that name.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedAbstract)
class Needs {
	/** The types whose values may have a member of a name. */
	var types:Array<IScriptedType>;

	/** What was read so far, by the class and what it was read for. */
	var lists:Map<String, Array<Mention>> = [];

	/** The members of each class that was asked for so far, by path and name. */
	var members:Map<String, Map<String, FieldDecl>> = [];

	/** The classes with a member of a name that belongs to an object, once asked for. */
	var having:Null<Map<String, Array<ScriptedClass>>> = null;

	/** Whether a type that is written may be one of an abstract with functions, which a value can go through without a word of it. */
	var isConverting:Bool = false;

	/** The class that is being read. */
	var type:ScriptedClass;

	/** What it names so far. */
	var found:Array<Mention> = [];

	/** The names of the local variables in reach. */
	var locals:Array<String> = [];

	/** @param types The types whose values may have a member of a name. */
	public function new(types:Array<IScriptedType>) {
		this.types = types;
		for (type in types)
			if (type is ScriptedAbstract && (cast type : ScriptedAbstract).impl != null)
				isConverting = isConverting || Lambda.exists((cast type : ScriptedAbstract).impl.decl.fields, field -> field.kind.match(KFunction(_)));
	}

	/**
	 * @param of A class.
	 * @return What has to be there before its statics get their first values.
	 */
	public function start(of:ScriptedClass):Array<Mention> {
		return listed(of, '<start>', function():Void {
			if (of.extending is ScriptedClass)
				found.push(MType(cast of.extending));
			for (mention in begin(of))
				found.push(mention);

			var names:Array<String> = [for (field in of.decl.fields) if (field.access.contains(AStatic) && field.kind.match(KVar(_))) field.name];
			names.sort(Reflect.compare);
			for (name in names)
				for (mention in first(of, name))
					found.push(mention);
		});
	}

	/**
	 * @param of A class.
	 * @return What its `__init__` names.
	 */
	public function begin(of:ScriptedClass):Array<Mention> {
		var field:Null<FieldDecl> = memberOf(of, '__init__');
		return field == null || !field.access.contains(AStatic) ? [] : used(of, '__init__');
	}

	/**
	 * @param of A class.
	 * @param name One of its statics.
	 * @return What its first value names.
	 */
	public function first(of:ScriptedClass, name:String):Array<Mention> {
		return listed(of, name + ' =', () -> switch (memberOf(of, name)?.kind) {
			case KVar(v):
				typed(v.type);
				if (v.expr != null)
					walk(v.expr);
			case _:
		});
	}

	/**
	 * @param of A class.
	 * @param name One of its members.
	 * @return What is named by the code that runs when it is read, written or called.
	 */
	public function used(of:ScriptedClass, name:String):Array<Mention> {
		return listed(of, name, function():Void {
			switch (memberOf(of, name)?.kind) {
				case KFunction(fn):
					code(fn.args, fn.ret, fn.expr);
				case KVar(v):
					typed(v.type);
					for (accessor in [v.get == 'get' ? 'get_' + name : null, v.set == 'set' ? 'set_' + name : null])
						if (accessor != null && memberOf(of, accessor) != null)
							found.push(MStatic(of, accessor, true));
				case _:
			}
		});
	}

	/**
	 * @param of A class.
	 * @return What its constructor names.
	 */
	public function built(of:ScriptedClass):Array<Mention> {
		return listed(of, 'new', () -> switch (memberOf(of, 'new')?.kind) {
			case KFunction(fn): code(fn.args, fn.ret, fn.expr);
			case _:
		});
	}

	/**
	 * @param of A class.
	 * @return What else is named by the code that runs when an object of it is made.
	 */
	public function made(of:ScriptedClass):Array<Mention> {
		return listed(of, 'new =', function():Void {
			for (field in of.decl.fields)
				switch (field.kind) {
					case KVar(v) if (!field.access.contains(AStatic)):
						typed(v.type);
						if (v.expr != null)
							walk(v.expr);
					case KFunction(_) if (field.access.contains(AOverride) && of.hostClass() != null):
						found.push(MMaybe(of, field.name));
					case _:
				}
			if (of.extending is ScriptedClass)
				found.push(MNew(cast of.extending));
		});
	}

	/** @return Whether a static is a constant, which Haxe puts in the place of its name: an `inline` one made of nothing else than constants. */
	public function isConstant(of:ScriptedClass, name:String):Bool {
		var key:String = of.path + ' ' + name;
		var known:Null<Bool> = constants.get(key);
		if (known != null)
			return known;

		constants.set(key, false);
		var field:Null<FieldDecl> = memberOf(of, name);
		known = field != null && field.access.contains(AInline) && field.access.contains(AStatic) && switch (field.kind) {
			case KVar(v):
				v.expr != null && isPlain(v.expr) && Lambda.foreach(first(of, name), mention -> switch (mention) {
					case MType(_) | MMaybe(_, _): true;
					case MStatic(other, part, _): other == of && part == name || isConstant(other, part);
					case _: false;
				});
			case KFunction(_): false;
		}
		constants.set(key, known);
		return known;
	}

	/** What `isConstant` has answered, by class and name. */
	var constants:Map<String, Bool> = [];

	/** @return Whether an expression has nothing in it that runs a function, makes an object or stores something. */
	static function isPlain(e:Expr):Bool {
		return switch (e.e) {
			case EConst(_) | EIdent(_): true;
			case EParent(inner) | EField(inner, _) | ECheckType(inner, _) | ECast(inner, _) | EMeta(_, _, inner): isPlain(inner);
			case EUnop(op, _, inner): op != '++' && op != '--' && isPlain(inner);
			case EBinop('==' | '!=' | '<=' | '>=', a, b): isPlain(a) && isPlain(b);
			case EBinop(op, a, b): op != 'in' && op != '=>' && !op.endsWith('=') && isPlain(a) && isPlain(b);
			case ETernary(c, a, b): isPlain(c) && isPlain(a) && isPlain(b);
			case _: false;
		}
	}

	/**
	 * @param name The name of something an object has.
	 * @return The classes whose objects have one, and the abstracts whose values do.
	 */
	public function classesWith(name:String):Array<ScriptedClass> {
		if (having == null) {
			having = [];
			for (type in types) {
				var of:Null<ScriptedClass> = classOf(type);
				if (of == null)
					continue;
				for (field in of.decl.fields)
					if (field.name != 'new' && (!field.access.contains(AStatic) || of.receivers?.exists(field.name) == true)) {
						if (!having.exists(field.name))
							having.set(field.name, []);
						having.get(field.name).push(of);
					}
			}
		}
		return having.get(name) ?? [];
	}

	/**
	 * @param type A type.
	 * @return The class that has its statics: itself, or the one with the functions of an abstract. Null for any other type.
	 */
	public static function classOf(type:Dynamic):Null<ScriptedClass> {
		return type is ScriptedClass ? cast type : type is ScriptedAbstract ? (cast type : ScriptedAbstract).impl : null;
	}

	/** @return A member a class declares itself, or null. */
	function memberOf(of:ScriptedClass, name:String):Null<FieldDecl> {
		var known:Null<Map<String, FieldDecl>> = members.get(of.path);
		if (known == null) {
			known = [for (field in of.decl.fields) field.name => field];
			members.set(of.path, known);
		}
		return known.get(name);
	}

	/** Reads something once. */
	function listed(of:ScriptedClass, what:String, read:Void->Void):Array<Mention> {
		var key:String = of.path + ' ' + what;
		var known:Null<Array<Mention>> = lists.get(key);
		if (known != null)
			return known;

		var outer:ScriptedClass = type;
		var list:Array<Mention> = found;
		var names:Array<String> = locals;
		type = of;
		found = [];
		locals = [];
		read();
		known = found;
		type = outer;
		found = list;
		locals = names;
		lists.set(key, known);
		return known;
	}

	/** Reads a function. */
	function code(args:Array<Argument>, ret:Null<CType>, body:Null<Expr>):Void {
		var mark:Int = locals.length;
		typed(ret);
		for (arg in args) {
			typed(arg.t);
			if (arg.value != null)
				walk(arg.value);
			locals.push(arg.name);
		}
		if (body != null)
			walk(body);
		locals.resize(mark);
	}

	/** Reads an expression. */
	function walk(e:Expr):Void {
		switch (e.e) {
			case EIdent(name):
				named(name, false);

			case EField(o, name):
				member(o, name, false);

			case EBinop('=', {e: EField(o, name)}, value):
				member(o, name, true);
				walk(value);

			case ECall(callee, args):
				walk(callee);
				for (arg in args)
					walk(arg);
				switch (callee.e) {
					case EField(_, 'createInstance' | 'createEmptyInstance'):
						for (arg in args) {
							var of:Null<ScriptedClass> = classOf(typeOf(arg));
							if (of != null)
								found.push(MNew(of));
						}
					case _:
				}

			case ENew(path, args):
				for (arg in args)
					walk(arg);
				make(meant(type.interp.typeNamed(path)));

			case EVar(name, t, value):
				typed(t);
				if (value != null)
					walk(value);
				locals.push(name);

			case EFunction(args, body, name, ret):
				if (name != null)
					locals.push(name);
				code(args, ret, body);

			case EBlock(list):
				var mark:Int = locals.length;
				for (one in list)
					walk(one);
				locals.resize(mark);

			case EFor(name, over, body):
				var mark:Int = locals.length;
				walk(over);
				locals.push(name);
				walk(body);
				locals.resize(mark);

			case EForGen(head, body):
				var mark:Int = locals.length;
				switch (head.e) {
					case EBinop('in', names, over):
						walk(over);
						ExprTools.iter(names, name -> take(name));
						take(names);
					case _: walk(head);
				}
				walk(body);
				locals.resize(mark);

			case ETry(body, name, t, caught, extra):
				walk(body);
				for (one in [{v: name, t: t, expr: caught}].concat(extra ?? [])) {
					locals.push(one.v);
					walk(one.expr);
					locals.pop();
				}

			case ESwitch(value, cases, other):
				walk(value);
				for (one in cases) {
					var mark:Int = locals.length;
					for (pattern in one.values)
						matched(pattern);
					if (one.guard != null)
						walk(one.guard);
					walk(one.expr);
					locals.resize(mark);
				}
				if (other != null)
					walk(other);

			case ECheckType(inner, t) | ECast(inner, t):
				typed(t);
				walk(inner);

			case EMeta(_, _, inner):
				walk(inner);

			case EDecl(_):

			case _:
				ExprTools.iter(e, walk);
		}
	}

	/** Takes a name for that of a local variable. */
	function take(e:Expr):Void {
		switch (e.e) {
			case EIdent(name): locals.push(name);
			case _:
		}
	}

	/** Reads what is looked for in a value. What it names that is nothing yet is a variable from there on. */
	function matched(e:Expr):Void {
		switch (e.e) {
			case EIdent(name):
				if (!named(name, true))
					locals.push(name);
			case EVar(name, _, _):
				locals.push(name);
			case EField(_, _):
				walk(e);
			case ECall(callee, args):
				matched(callee);
				for (arg in args)
					matched(arg);
			case _:
				ExprTools.iter(e, matched);
		}
	}

	/**
	 * Reads a name.
	 *
	 * @param name The name.
	 * @param isTold Whether it may be one nothing knows.
	 * @return Whether it is known.
	 */
	function named(name:String, isTold:Bool):Bool {
		if (locals.contains(name))
			return true;
		switch (name) {
			case 'this' | 'super' | 'null' | 'true' | 'false' | 'trace' | '_':
				return true;
			case _:
		}

		var own:Null<FieldDecl> = memberOf(type, name);
		if (own != null) {
			found.push(own.access.contains(AStatic) ? MStatic(type, name, true) : MMember(name));
			return true;
		}
		if (type.hasMember(name)) {
			found.push(MMember(name));
			return true;
		}

		var held:Dynamic = heldBy(name, isTold);
		if (held is Reference) {
			switch (cast(held, Reference)) {
				case RProperty(of, field):
					ofType(of, field, false);
				case _:
			}
			return true;
		}

		held = meant(held);
		var of:Null<ScriptedClass> = classOf(held);
		if (of != null)
			found.push(MType(of));
		return held != null;
	}

	/** @return What a name stands for that is no member and no local variable, or null. */
	function heldBy(name:String, isTold:Bool):Dynamic {
		var reader:Interp = type.interp;
		var held:Dynamic = reader.imports.kept(name) ?? reader.variables.kept(name);
		if (held != null || reader.variables.exists(name))
			return held;
		if (name.isTypeIdentifier())
			held = reader.typeNamed(name);
		return held ?? (isTold ? null : reader.borrowed(name));
	}

	/** Reads a member of something. */
	function member(o:Expr, name:String, isWritten:Bool):Void {
		var of:Dynamic = typeOf(o);
		if (of != null) {
			ofType(of, name, isWritten);
			return;
		}

		walk(o);
		found.push(MMember(name));
		for (one in type.interp.usings)
			if (one is ScriptedClass && memberOf(cast one, name) != null)
				found.push(MMaybe(cast one, name));
	}

	/** Reads a static of a type. */
	function ofType(of:Dynamic, name:String, isWritten:Bool):Void {
		var holder:Null<ScriptedClass> = classOf(of);
		if (holder == null)
			return;

		var field:Null<FieldDecl> = memberOf(holder, name);
		found.push(field == null || !field.access.contains(AStatic) ? MType(holder) : MStatic(holder, name, isWritten));
	}

	/** @return The type an expression names, a class of the host included, or null when it is a value. */
	function typeOf(e:Expr):Dynamic {
		var parts:Array<String> = [];
		var at:Expr = e;
		while (true)
			switch (at.e) {
				case EField(o, name):
					parts.unshift(name);
					at = o;
				case EIdent(name):
					parts.unshift(name);
					break;
				case _:
					return null;
			}

		if (!parts[parts.length - 1].isTypeIdentifier() || locals.contains(parts[0]) || memberOf(type, parts[0]) != null)
			return null;

		var found:Dynamic = parts.length == 1 ? heldBy(parts[0], true) : type.interp.typeNamed(parts.join('.'));
		return found is Reference ? null : meant(found);
	}

	/** @return A type, or what a typedef stands for. */
	static function meant(of:Dynamic):Dynamic {
		return of is ScriptedTypedef ? (cast of : ScriptedTypedef).alias ?? of : of;
	}

	/** Notes a new object of a type. */
	function make(of:Dynamic):Void {
		if (of is ScriptedClass)
			found.push(MNew(cast of));
		else if (of is ScriptedAbstract && (cast of : ScriptedAbstract).impl != null)
			found.push(MStatic((cast of : ScriptedAbstract).impl, ScriptedAbstract.CTOR, true));
	}

	/** Notes the functions a value may go through where a type is written, when that is one of an abstract. */
	function typed(t:Null<CType>):Void {
		if (!isConverting)
			return;

		switch (t) {
			case null:
			case CTPath(['Dynamic'], [CTNamed(_, _)]):
			case CTPath(path, params):
				if (params != null)
					for (param in params)
						typed(param);
				var of:Dynamic = meant(type.interp.typeNamed(path.join('.')));
				if (of is ScriptedAbstract && (cast of : ScriptedAbstract).impl != null)
					converted(cast of);
			case CTFun(args, ret):
				for (arg in args)
					typed(arg);
				typed(ret);
			case CTAnon(fields):
				for (field in fields)
					typed(field.t);
			case CTParent(inner) | CTOpt(inner) | CTNamed(_, inner):
				typed(inner);
			case CTIntersect(types):
				for (one in types)
					typed(one);
			case CTExpr(_):
		}
	}

	/** Notes the functions that run without being named when a value of an abstract is made, used or handed on. */
	function converted(of:ScriptedAbstract):Void {
		for (field in of.impl.decl.fields)
			if (field.kind.match(KFunction(_)) && Lambda.exists(field.meta ?? [], entry -> UNNAMED.contains(entry.name)))
				found.push(MMaybe(of.impl, field.name));
	}

	/** What a function of an abstract is marked with that is called without its name. */
	static final UNNAMED:Array<String> = [':op', ':from', ':to', ':arrayAccess', ':resolve'];
}
