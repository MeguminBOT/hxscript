package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Kind;
import hxscript.compile.Literals.Composed;
import hxscript.lib.stdlib.Abstracts;
import hxscript.syntax.Expr;
import hxscript.types.IScriptedType;
import hxscript.types.Inlined;
import hxscript.types.Needs;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;
import hxscript.types.Snapshot;
import hxscript.types.TypeCollection;
import hxscript.types.TypeTools;

/**
 * Makes the declarations of a module ready for a compiler. What comes out needs no imports and no guessing: every name is
 * spelled in full, every type that is written down holds, and every class has a constructor.
 */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedInterface)
@:access(hxscript.types.ScriptedEnum)
@:access(hxscript.Module)
class Lower {
	/** What `static function __init__` is called once a class is ready. */
	public static inline var START:String = 'start@';

	/** What is added to the name of a function that takes any number of arguments, for the one that takes them in a list. */
	public static inline var REST:String = '@rest';

	/** The types of the batch. */
	var world:World;

	/** The module. */
	var module:Module;

	/** The declarations that are ready. */
	var made:Array<ModuleDecl> = [];

	/**
	 * @param world The types of the batch.
	 * @param module The module.
	 */
	function new(world:World, module:Module) {
		this.world = world;
		this.module = module;
	}

	/**
	 * @param world The types of the batch.
	 * @param module A module that has started.
	 * @return Its declarations, ready for a compiler.
	 */
	public static function run(world:World, module:Module):Array<ModuleDecl> {
		if (!module.started)
			throw new Unsupported(module.name + ', which did not start' + (module.failure == null ? '' : ': ' + module.failure));

		return new Lower(world, module).work();
	}

	/** Where an object notes that it has been given its functions that take the place of values of the host's. */
	static inline var IS_SEATED:String = 'seated@';

	/** What the name of a function ends in that takes lists stored in another way than their types say. */
	public static inline var LOOSE:String = '@loose';

	function work():Array<ModuleDecl> {
		var hasFields:Bool = false;
		var from:Null<Position> = null;

		var isLibrary:Bool = false;
		for (type in module.declared)
			isLibrary = isLibrary || Abstracts.owns(type);
		if (isLibrary)
			made.push({d: DPackage(World.LIBRARY.concat(module.pack)), pos: module.decls[0].pos});

		for (decl in module.decls)
			switch (decl.d) {
				case DPackage(_):
					if (!isLibrary)
						made.push(decl);
				case DClass(c):
					classOf(cast find(c.name), c, decl.pos);
				case DInterface(c):
					interfaceOf(cast find(c.name), c, decl.pos);
				case DEnum(e):
					enumOf(cast find(e.name), e, decl.pos);
				case DAbstract(a):
					abstractOf(cast find(a.name), a.isPrivate, decl.pos);
				case DField(_):
					hasFields = true;
					from ??= decl.pos;
				case DImport(_, _) | DUsing(_) | DTypedef(_):
			}

		if (hasFields)
			classOf(module.moduleFields, module.moduleFields.decl, from);
		return made;
	}

	/** @return The type a declaration of the module stands for. */
	function find(name:String):IScriptedType {
		var type:Null<IScriptedType> = Lambda.find(module.declared, type -> type.name == name);
		if (type == null)
			throw new Unsupported('$name, which the module does not know');
		var holder:Null<ScriptedClass> = Needs.classOf(type);
		if (type.failed || !(holder == null ? type.initialized : holder.usable))
			throw new Unsupported('$name, which did not start');
		return type;
	}

	/** @return What a type is called within the package of its module: a `private` one is in a package of its own there. */
	function called(type:IScriptedType):String {
		return type.pack.slice(module.pack.length).concat([type.name]).join('.');
	}

	/** @return A type as the compilers read it. */
	static inline function named(type:Dynamic):CType {
		return CTPath([World.nameOf(type)], null);
	}

	/** @return The interfaces a class names, and all of the host that come with them, as the platforms do not look for those. */
	static function facing(interfaces:Array<Dynamic>):Array<CType> {
		var hosted:Array<String> = [];
		for (one in interfaces)
			ScriptedInterface.gather(one, hosted);
		return [for (one in interfaces) if (one is ScriptedInterface) named(one)].concat([for (path in hosted) if (Type.resolveClass(path) != null) named(Type.resolveClass(path))]);
	}

	/** Makes an abstract ready, which becomes the class of its functions. Its values are what lies underneath them. */
	function abstractOf(type:ScriptedAbstract, isPrivate:Bool, pos:Position):Void {
		var shape:Shape = world.rulesOf(type).shape;
		var fields:Array<FieldDecl> = [];
		for (field in shape.declaration().fields)
			switch (field.kind) {
				case KFunction(fn):
					if (fn.expr != null)
						method(shape, field, fn, fields, [], pos);
				case KVar(v):
					if (!shape.isReceiver(field.name))
						kept(shape, field, v, fields, pos);
			}

		made.push({
			d: DClass({
				name: called(type),
				params: [],
				meta: [],
				isPrivate: isPrivate,
				extend: null,
				implement: [],
				fields: [for (field in fields) {name: field.name, meta: field.meta, access: [APublic, AStatic], kind: field.kind}],
				isExtern: false
			}),
			pos: pos
		});
	}

	/** Makes a class ready. */
	function classOf(type:ScriptedClass, c:ClassDecl, pos:Position):Void {
		var shape:Shape = world.shapeOf(type);
		var above:Null<CType> = null;
		if (c.extend != null)
			above = named(shape.above != null ? shape.above.type : shape.host ?? throw new Unsupported('extends something that is no class to extend', pos));

		var fields:Array<FieldDecl> = [];
		var filled:Array<FieldDecl> = [];
		for (field in c.fields)
			switch (field.kind) {
				case KFunction(fn):
					if (field.name != 'new')
						method(shape, shape.memberOf(field), fn, fields, filled, pos);
					if (Inlined.runsAlone(type, field))
						alone(shape, shape.memberOf(field), fn, fields);
				case KVar(v):
					if (field.access.contains(AStatic))
						kept(shape, field, v, fields, pos);
					else {
						fields.push(variable(shape, field, v, pos));
						var first:Null<Expr> = v.expr != null || !ScriptedClass.isStored(field, v) ? null : firstOf(shape, v, pos);
						if (first != null)
							filled.push({name: field.name, meta: [], access: [], kind: KVar({get: v.get, set: v.set, expr: first, type: v.type, isFinal: null})});
					}
			}

		for (name in world.ownNames(shape))
			fields.push({name: name + World.OWN, meta: [], access: [APublic], kind: KVar({get: null, set: null, expr: null, type: null, isFinal: null})});

		if (world.declaresGiven(shape))
			fields.push({name: Params.HELD, meta: [], access: [APublic], kind: KVar({get: null, set: null, expr: null, type: null, isFinal: null})});

		for (name in world.gapsOf(c))
			fields.push({name: name + Params.GAP, meta: [], access: [APublic], kind: KVar({get: null, set: null, expr: null, type: CTPath(['Int'], null), isFinal: null})});

		if (shape.isSeating() && (shape.above == null || !shape.above.isSeating()))
			fields.push({name: IS_SEATED, meta: [], access: [APublic], kind: KVar({get: null, set: null, expr: null, type: null, isFinal: null})});

		if (isUnordered(shape))
			throw new Unsupported('first values that name members of the instance, in more than one class', pos);
		for (field in type.firstValues.fields)
			filled.push(field);

		if (type != module.moduleFields)
			fields.push(constructor(shape, filled, fields, pos));

		starting(shape, fields, pos);

		made.push({
			d: DClass({
				name: type == module.moduleFields ? c.name : called(type),
				params: [],
				meta: c.meta,
				isPrivate: c.isPrivate,
				extend: above,
				implement: facing(type.interfaces),
				fields: fields,
				isExtern: false,
				isAbstract: c.isAbstract
			}),
			pos: pos
		});
	}

	/** Makes a method or a static function ready. */
	function method(shape:Shape, field:FieldDecl, fn:FunctionDecl, fields:Array<FieldDecl>, filled:Array<FieldDecl>, pos:Position):Void {
		var isStatic:Bool = field.access.contains(AStatic);
		var expr:Expr = fn.expr ?? unimplemented(shape, field.name, pos);

		var args:Array<Argument> = fn.args;
		var isMaker:Bool = field.name == ScriptedAbstract.CTOR;
		if (isMaker)
			args = args.slice(1);

		var body:Body = new Body(world, shape, isStatic, field.name);
		body.open(fn);
		var gives:Null<Kind> = world.written(shape, field);
		var ret:Null<CType> = gives == null ? null : Types.written(Types.loosened(gives));
		var params:Array<Parameter> = world.parameters(args, shape.scope);
		function compose(body:Body):Composed {
			var made:Composed = body.settled(expr, () -> body.literals.compose(args, params, expr, gives, null, isMaker ? () -> body.literals.unmade(fn.args[0], gives) : null));
			return body.given.isAsking ? beginning(made, [body.given.receiving(field.name, fn, made.args)].concat(body.given.gaps())) : made;
		}

		body.isLoose = false;
		var composed:Composed = compose(body);
		if (body.packed.length > 0) {
			var loose:Body = new Body(world, shape, isStatic, field.name);
			loose.open(fn);
			var other:Composed = compose(loose);
			append(fields, loose.frame.statics);
			composed = guarded(shape, field, gives, ret, composed, other, body.packed, fields);
		} else
			append(fields, body.frame.statics);

		if (!isStatic && shape.host != null && Calls.hasHosted(shape.host, field.name) && world.isSafe(shape))
			composed = reporting(body, field.name, composed, gives);

		var hasRest:Bool = takesRest(params);
		var above:Null<Shape> = isStatic ? null : shape.above?.holderOf(field.name);
		var isGathered:Bool = switch (above?.members.get(field.name).kind) {
			case KFunction(over): takesRest(Types.parameters(over.args, above.scope));
			case _: hasRest;
		}
		if (above != null && isGathered != hasRest)
			throw new Unsupported('${field.name}, which takes any number of arguments and overrides a function that does not, or the other way round', pos);
		fields.push({
			name: hasRest ? field.name + REST : field.name,
			meta: field.meta,
			access: hasRest ? field.access.filter(one -> one != APrivate && one != APublic).concat([APublic]) : field.access,
			kind: KFunction({args: composed.args, expr: composed.e, ret: ret})
		});
		if (isStatic && !world.isApart && shape.type.isRebound(field.name))
			fields.push(replaced(shape, field, pos));

		if (!hasRest || above != null)
			return;
		if (!isStatic && shape.host != null && Calls.hasHosted(shape.host, field.name)) {
			fields.push(covering(field, composed, gives, ret));
			return;
		}

		var owner:Expr = {e: EIdent(isStatic ? World.nameOf(shape.declared) : 'this'), pos: pos};
		var gathered:Expr = gathering({e: EField(owner, field.name + REST, false), pos: pos}, composed.args.length - 1, pos);
		fields.push({
			name: field.name,
			meta: [],
			access: isStatic ? [AStatic, APublic] : [APublic],
			kind: KVar({get: null, set: null, expr: isStatic ? gathered : null, type: null, isFinal: null})
		});
		if (!isStatic)
			filled.push({name: field.name, meta: [], access: [], kind: KVar({get: null, set: null, expr: gathered, type: null, isFinal: true})});
	}

	/** Adds the version of an inline method that takes the object as its first argument, for where that may be null, see `Inlined`. */
	function alone(shape:Shape, field:FieldDecl, fn:FunctionDecl, fields:Array<FieldDecl>):Void {
		var body:Body = new Body(world, shape, false, field.name);
		body.seat = 'self@';
		body.open(fn);

		var gives:Null<Kind> = world.written(shape, field);
		var params:Array<Parameter> = world.parameters(fn.args, shape.scope);
		var made:Composed = body.settled(fn.expr, () -> body.literals.compose(fn.args, params, fn.expr, gives));
		if (body.given.isAsking)
			made = beginning(made, [body.given.receiving(field.name, fn, made.args)].concat(body.given.gaps()));

		append(fields, body.frame.statics);
		fields.push({
			name: field.name + Inlined.ALONE + (takesRest(params) ? REST : ''),
			meta: [],
			access: [AStatic, APublic],
			kind: KFunction({
				args: [({name: body.seat, t: body.self().e.t} : Argument)].concat(made.args),
				expr: made.e,
				ret: gives == null ? null : Types.written(Types.loosened(gives))
			})
		});
	}

	/** @return What the host calls for a function that takes any number of arguments, which gets those in a list as its own does. */
	static function covering(field:FieldDecl, composed:Composed, gives:Null<Kind>, ret:Null<CType>):FieldDecl {
		var pos:Position = composed.e.pos;
		inline function mk(def:ExprDef):Expr
			return {e: def, pos: pos};

		var call:Expr = mk(ECall(mk(EField(mk(EIdent('this')), field.name + REST, false)), [for (arg in composed.args) mk(EIdent(arg.name))]));
		var isEmpty:Bool = gives == KVoid || gives == null && composed.gives.kind == KVoid;
		return {
			name: field.name,
			meta: [],
			access: field.access,
			kind: KFunction({args: composed.args, expr: mk(EBlock([isEmpty ? call : mk(EReturn(call))])), ret: ret})
		};
	}

	/** @return A function that does something first. */
	static function beginning(composed:Composed, first:Array<Expr>):Composed {
		return {args: composed.args, e: {e: EBlock(first.concat([composed.e])), pos: composed.e.pos}, gives: composed.gives};
	}

	/** Lets a method the host calls report what it throws, for objects of a class that is marked `@:safe`. */
	static function reporting(body:Body, name:String, composed:Composed, gives:Null<Kind>):Composed {
		var pos:Position = composed.e.pos;
		inline function mk(def:ExprDef):Expr
			return {e: def, pos: pos};

		body.at = pos;
		var given:Kind = gives ?? composed.gives.kind;
		var tell:Expr = body.helper('failed', [new Term(EIdent('this'), pos, KUnknown, false), new Term(EIdent('failure@'), pos, KUnknown, false), body.text(name)], KVoid).e;
		var answer:Array<Expr> = given == KVoid ? [] : [mk(EReturn(body.convert.unset(given, gives != null || composed.gives.isSure).e))];
		return {
			args: composed.args,
			e: mk(EBlock([mk(ETry(composed.e, 'failure@', CTPath(['Dynamic'], null), mk(EBlock([tell].concat(answer))), null))])),
			gives: composed.gives
		};
	}

	/** Makes a function that works on packed lists hand on what it is given to another version of it, when a list is stored in another way. */
	function guarded(shape:Shape, field:FieldDecl, gives:Null<Kind>, ret:Null<CType>, composed:Composed, other:Composed,
			packed:Array<{id:String, of:Kind}>, fields:Array<FieldDecl>):Composed {
		var isStatic:Bool = field.access.contains(AStatic);
		var name:String = field.name + LOOSE + (isStatic ? '' : '@' + shape.path);
		fields.push({
			name: name,
			meta: [],
			access: isStatic ? [AStatic, APrivate] : [APrivate],
			kind: KFunction({args: other.args, expr: other.e, ret: ret})
		});

		var pos:Position = composed.e.pos;
		inline function mk(def:ExprDef):Expr
			return {e: def, pos: pos};

		var test:Null<Expr> = null;
		for (one in packed) {
			var of:Expr = mk(EConst(CString(Types.describe(Types.plain(one.of)))));
			var held:Expr = mk(ECall(mk(EField(mk(EIdent('@hxscript.runtime.Compiled')), 'isPacked', false)), [mk(EIdent(one.id)), of]));
			held.t = CTPath(['Bool'], null);
			test = test == null ? held : mk(EBinop('&&', test, held));
		}
		test.t = CTPath(['Bool'], null);

		var owner:Expr = mk(EIdent(isStatic ? World.nameOf(shape.declared) : 'this'));
		var call:Expr = mk(ECall(mk(EField(owner, name, false)), [for (arg in composed.args) mk(EIdent(arg.name))]));
		var isEmpty:Bool = gives == KVoid || gives == null && other.gives.kind == KVoid;
		var refuse:Expr = mk(EUnop('!', true, test));
		refuse.t = CTPath(['Bool'], null);
		var hand:Expr = mk(EIf(refuse, mk(EBlock(isEmpty ? [call, mk(EReturn(null))] : [mk(EReturn(call))])), null));
		return {args: composed.args, e: mk(EBlock([hand, composed.e])), gives: composed.gives};
	}

	/** @return A function that takes any number of arguments, and hands them to the one that takes them in a list. */
	public static function gathering(fn:Expr, count:Int, pos:Position):Expr {
		inline function mk(def:ExprDef):Expr
			return {e: def, pos: pos};

		var list:Expr = mk(EIdent('given@'));
		var args:Array<Expr> = [for (i in 0...count) mk(EArray(list, mk(EConst(CInt(i)))))];
		args.push(mk(ECall(mk(EField(list, 'slice', false)), [mk(EConst(CInt(count)))])));

		var work:Expr = mk(EBlock([mk(EReturn(mk(ECall(fn, args))))]));
		return mk(ECall(mk(EField(mk(EIdent('@hxscript.runtime.Compiled')), 'gathering', false)), [mk(EFunction([{name: 'given@'}], work, null, null))]));
	}

	static function append(fields:Array<FieldDecl>, more:Array<FieldDecl>):Void {
		for (field in more)
			fields.push(field);
	}

	/** Refuses a property that is reached in another way than there are, which only says so when it is read or written. */
	static function check(field:FieldDecl, v:VarDecl, pos:Position):Void {
		for (mode in [v.get, v.set])
			switch (mode) {
				case null | 'default' | 'null' | 'get' | 'set' | 'dynamic' | 'never':
				case _: throw new Unsupported('the property access $mode of ${field.name}', v.expr?.pos ?? pos);
			}
	}

	/** @return A variable of an instance, whose first value is written into the constructor. */
	function variable(shape:Shape, field:FieldDecl, v:VarDecl, pos:Position):FieldDecl {
		check(field, v, pos);
		return {
			name: field.name,
			meta: field.meta,
			access: field.access,
			kind: KVar({get: v.get, set: v.set, expr: null, type: v.type == null ? null : Types.written(world.held(shape, field)), isFinal: null})
		};
	}

	/**
	 * @param shape A class.
	 * @param v One of its variables.
	 * @param pos Where the class stands.
	 * @return The first value of the variable, or null when it has none. One that holds numbers of 64 bits gets null for it, which becomes
	 *         0 there: the platform has a place of its own for every other number alone.
	 */
	static function firstOf(shape:Shape, v:VarDecl, pos:Position):Null<Expr> {
		var kind:Null<Kind> = v.expr != null || v.type == null ? null : Types.kindOf(v.type, shape.scope);
		return kind == null || kind.match(KNull(_)) || !Types.isLong(kind) ? v.expr : {e: EIdent('null'), pos: pos};
	}

	/** Makes a static variable ready. A first value that takes more than one step is worked out by a function of its own. */
	function kept(shape:Shape, field:FieldDecl, v:VarDecl, fields:Array<FieldDecl>, pos:Position):Void {
		check(field, v, pos);
		var type:Null<CType> = v.type == null ? null : Types.written(world.held(shape, field));
		var first:Null<Expr> = firstOf(shape, v, pos);
		fields.push({
			name: field.name,
			meta: field.meta,
			access: field.access,
			kind: KVar({
				get: v.get,
				set: v.set,
				expr: first == null ? null : worked(shape, field, v, first, type, fields, pos),
				type: type,
				isFinal: null,
				rank: shape.type.ranks.get(field.name),
				kept: world.isApart || !shape.type.takesOver(field, v) ? null : worked(shape, field, v, null, type, fields, pos)
			})
		});
	}

	/**
	 * @param shape The class.
	 * @param field The static.
	 * @param v Its declaration.
	 * @param written What it is to hold, or null for what it held before its class was compiled.
	 * @param type The type it has in what comes out.
	 * @param fields Gets the functions made for that.
	 * @param pos Where the class stands.
	 * @return What works that out.
	 */
	function worked(shape:Shape, field:FieldDecl, v:VarDecl, written:Null<Expr>, type:Null<CType>, fields:Array<FieldDecl>, pos:Position):Expr {
		var body:Body = new Body(world, shape, true, field.name);
		var kind:Null<Kind> = v.type == null && written != null ? null : world.held(shape, field);
		var given:Term = body.settled(written, function():Term {
			var term:Term = written == null ? before(body, shape.type, field.name, pos) : body.value(written, kind);
			term = kind == null ? body.convert.open(term) : written == null && Types.isAbstract(kind) ? body.abstracts.asItIs(term, kind) : body.convert.to(term, kind);
			if (kind != null && Types.isLoose(term.kind, kind))
				world.loosen(shape, field);
			return term;
		});
		append(fields, body.frame.statics);
		if (body.out.length == 0 && given.kind != KNever)
			return given.e;

		var name:String = field.name + (written == null ? '@before' : '@first');
		fields.push({
			name: name,
			meta: [],
			access: [AStatic, APrivate],
			kind: KFunction({args: [], expr: {e: EBlock(body.out.concat([{e: EReturn(given.e), pos: pos}])), pos: pos}, ret: type})
		});
		return {e: ECall({e: EField({e: EIdent(World.nameOf(shape.declared)), pos: pos}, name, false), pos: pos}, []), pos: written?.pos ?? pos, t: given.e.t};
	}

	/** @return What puts the function that took the place of a `dynamic` one there again once that is compiled. */
	function replaced(shape:Shape, field:FieldDecl, pos:Position):FieldDecl {
		var held:Term = before(new Body(world, shape, true, field.name), shape.type, field.name, pos);
		var into:Expr = {e: EField({e: EIdent(World.nameOf(shape.declared)), pos: pos}, field.name, false), pos: pos};
		return {
			name: field.name + Step.KEPT,
			meta: [],
			access: [AStatic, APrivate],
			kind: KVar({get: null, set: null, expr: {e: EBinop('=', into, held.e), pos: pos}, type: null, isFinal: null})
		};
	}

	/** @return What a static held before its class was compiled, with which it goes on. */
	function before(body:Body, type:ScriptedClass, name:String, pos:Position):Term {
		body.at = pos;
		var held:Snapshot = new Snapshot(module.interp.environment);
		held.before(type, name);
		if (held.isForeign)
			throw new Unsupported('$name, which goes on with an object of a script as it was before', pos);
		return body.helper('kept', [body.text(type.path), body.text(name)], KAny, false);
	}

	/** Lets `static function __init__` run when the statics get their first values, as a loader may run it in another order. */
	static function starting(shape:Shape, fields:Array<FieldDecl>, pos:Position):Void {
		for (field in fields)
			switch (field.kind) {
				case KFunction(fn) if (field.name == '__init__' && field.access.contains(AStatic)):
					field.name = START;
					fn.ret = null;
					fields.unshift({
						name: START + 'ed',
						meta: [],
						access: [AStatic, APrivate],
						kind: KVar({
							get: null,
							set: null,
							expr: {e: ECall({e: EField({e: EIdent(World.nameOf(shape.declared)), pos: pos}, START, false), pos: pos}, []), pos: pos},
							type: null,
							isFinal: null,
							rank: shape.type.ranks.get('__init__')
						})
					});
					return;
				case _:
			}
	}

	/** @return Whether the last parameter takes everything that is left. */
	public static function takesRest(params:Array<Parameter>):Bool {
		return Lambda.exists(params, param -> param.rest == true);
	}

	/** Makes the constructor ready: the one that is written, or one that hands everything to the base. */
	function constructor(shape:Shape, filled:Array<FieldDecl>, fields:Array<FieldDecl>, pos:Position):FieldDecl {
		var body:Body = new Body(world, shape, false, 'new');
		var fn:Null<FunctionDecl> = shape.type.constructorDeclared();
		var composed:Composed;

		if (fn != null) {
			var params:Array<Parameter> = world.parameters(fn.args, shape.scope);
			if (fn.expr == null && !shape.type.decl.isExtern)
				throw new Unsupported('a constructor that does nothing', pos);
			var does:Expr = fn.expr ?? unimplemented(shape, 'new', pos);
			var isUnasked:Bool = !shape.type.firstValues.asksAbove
				&& (shape.above != null || shape.host != null && TypeCollection.isBare(shape.host) && TypeCollection.constructorArgs(shape.host) == 0);
			if (isUnasked && shape.above != null && Calls.constructorOf(shape.above) != null)
				throw new Unsupported('a constructor that leaves out super()', pos);
			composed = body.settled(outline(does, filled), () -> body.literals.compose(fn.args, params, does, KVoid, null, function():Void {
				fill(body, shape, filled, pos);
				if (isUnasked)
					body.put(ECall({e: EIdent('super'), pos: pos}, []));
			}));
		} else {
			var args:Array<Argument> = passed(shape, pos);
			composed = body.settled(outline(null, filled), function():Composed {
				var list:Array<Expr> = body.aside(() -> fill(body, shape, filled, pos));
				if (shape.above != null || shape.host != null && TypeCollection.constructorArgs(shape.host) != -1)
					list.push({e: ECall({e: EIdent('super'), pos: pos}, [for (arg in args) {e: EIdent(arg.name), pos: pos}]), pos: pos});
				return {args: args, e: {e: EBlock(list), pos: pos}, gives: {kind: KVoid, isSure: true}};
			});
		}

		append(fields, body.frame.statics);
		if (world.keepsGiven(shape))
			composed = beginning(composed, [body.given.beginning(fn, composed.args)].concat(body.given.gaps()));
		if (shape.isSeating())
			composed = beginning(composed, [seating(shape, fields, pos)]);
		if (world.isSafe(shape))
			composed = reporting(body, 'new', composed, KVoid);
		return {
			name: 'new',
			meta: constructorMeta(shape),
			access: [APublic],
			kind: KFunction({args: composed.args, expr: composed.e, ret: null})
		};
	}

	/**
	 * @param shape A class.
	 * @param fields Gets the functions made for that.
	 * @param pos Where the class stands.
	 * @return What the first constructor that runs for an object does before anything else: it puts the functions into it
	 *         that take the place of `dynamic` ones of the host's.
	 */
	function seating(shape:Shape, fields:Array<FieldDecl>, pos:Position):Expr {
		inline function mk(def:ExprDef):Expr
			return {e: def, pos: pos};

		inline function own(name:String):Expr
			return mk(EField(mk(EIdent('this')), name, false));

		var names:Array<String> = [];
		var at:Null<Shape> = shape;
		while (at != null) {
			for (name in at.seated)
				if (!names.contains(name))
					names.push(name);
			at = at.above;
		}

		var body:Body = new Body(world, shape, false, 'new');
		var all:Expr = mk(EBlock([for (name in names) mk(EBinop('=', own(name), own(name + Shape.SEATED)))]));
		var does:Array<Expr> = body.settled(all, () -> body.aside(() -> body.run(all)));
		append(fields, body.frame.statics);
		var noted:Expr = mk(EBinop('=', own(IS_SEATED), body.truth(true).e));
		return mk(EIf(mk(EBinop('==', own(IS_SEATED), mk(EIdent('null')))), mk(EBlock([noted].concat(does))), null));
	}

	/**
	 * @param shape A class.
	 * @return Whether its instances get their first values before any constructor runs, which one of them asks for by naming
	 *         a member, and whether that can be told from every class giving its own at the start of its constructor.
	 */
	static function isUnordered(shape:Shape):Bool {
		var isNaming:Bool = false;
		var count:Int = 0;
		var at:Null<Shape> = shape;
		while (at != null) {
			if (at.type.firstValues.fields.length > 0)
				count++;
			isNaming = isNaming || at.type.firstValues.names != null;
			at = at.above;
		}

		if (!isNaming || shape.above == null)
			return false;
		if (count > 1)
			return true;

		var made:Null<FunctionDecl> = shape.type.constructorDeclared();
		return shape.type.firstValues.fields.length == 0 && made != null && !beginsAbove(made.expr);
	}

	/** @return Whether the first thing a constructor does is to run the one above. */
	static function beginsAbove(e:Null<Expr>):Bool {
		return switch (e?.e) {
			case EBlock(list) if (list.length > 0): beginsAbove(list[0]);
			case ECall({e: EIdent('super')}, _): true;
			case _: false;
		}
	}

	/** @return What a function does that is declared without a body. */
	static function unimplemented(shape:Shape, name:String, pos:Position):Expr {
		var kind:String = shape.type.decl.isExtern ? 'Extern function' : 'Abstract method';
		return {e: EThrow({e: EConst(CString('$kind ${shape.type.path}.$name is not implemented')), pos: pos}), pos: pos};
	}

	/** @return The metadata of the constructor a class declares. */
	static function constructorMeta(shape:Shape):Metadata {
		for (field in shape.type.decl.fields)
			if (field.name == 'new')
				return field.meta;
		return [];
	}

	/** @return The first values and the body of a constructor in one, so that what they assign is known before either is read. */
	static function outline(expr:Null<Expr>, filled:Array<FieldDecl>):Null<Expr> {
		var list:Array<Expr> = [];
		for (field in filled)
			switch (field.kind) {
				case KVar(v) if (v.expr != null): list.push(v.expr);
				case _:
			}
		if (expr != null)
			list.push(expr);
		return list.length == 0 ? null : {e: EBlock(list), pos: list[0].pos};
	}

	/** Writes the first values of the variables of an instance. */
	function fill(body:Body, shape:Shape, filled:Array<FieldDecl>, pos:Position):Void {
		for (field in filled)
			switch (field.kind) {
				case KVar(v):
					body.at = v.expr.pos;
					body.member = field.name;
					var isMade:Bool = !shape.members.exists(field.name) || shape.members.get(field.name).kind.match(KFunction(_));
					var kind:Null<Kind> = v.type == null || isMade ? null : world.held(shape, field);
					var given:Term = isMade ? new Term(v.expr.e, v.expr.pos, KUnknown, false) : body.value(v.expr, kind);
					body.at = v.expr.pos;
					if (given.kind == KNever)
						continue;

					given = kind == null ? body.convert.open(given) : body.convert.to(given, kind);
					if (kind != null && Types.isLoose(given.kind, kind))
						world.loosen(shape, field);
					var target:Expr = body.mk(EField(body.mk(EIdent('this')), field.name, false));
					if (v.get != null && v.get != 'default' || v.set != null && v.set != 'default')
						target = body.mk(EMeta(':bypassAccessor', null, target));
					body.put(EBinop('=', target, given.e));
				case KFunction(_):
			}
		body.member = body.name;
	}

	/** @return What a constructor takes that nobody wrote: what the next one above takes. */
	function passed(shape:Shape, pos:Position):Array<Argument> {
		var holder:Null<Shape> = shape.above == null ? null : Calls.constructorOf(shape.above);
		if (holder != null)
			return switch (holder.members.get('new').kind) {
				case KFunction(fn):
					[
						for (param in Types.parameters(fn.args, holder.scope)) {
							var isKnown:Bool = param.rest != true && !param.opt && !Types.isUnplaced(param.kind) && !Types.isOpen(param.kind);
							{name: param.name, t: isKnown ? Types.written(param.kind) : null, opt: param.opt};
						}
					];
				case KVar(_): [];
			}

		if (shape.host == null)
			return [];

		var count:Null<Int> = TypeCollection.constructorArgs(shape.host);
		if (count == null)
			throw new Unsupported('no constructor of its own, over ${Type.getClassName(shape.host)}, whose constructor shape is unknown', pos);
		return [for (i in 0...count) {name: 'passed@$i', opt: true}];
	}

	/** Makes an interface ready. */
	function interfaceOf(type:ScriptedInterface, c:ClassDecl, pos:Position):Void {
		var fields:Array<FieldDecl> = [
			for (field in c.fields)
				{
					name: field.name,
					meta: field.meta,
					access: field.access,
					kind: switch (field.kind) {
						case KVar(v):
							KVar({get: v.get, set: v.set, expr: null, type: v.type == null ? null : Types.written(Types.kindOf(v.type, type.interp)), isFinal: null});
						case KFunction(fn):
							KFunction({args: [
								for (param in Types.parameters(fn.args, type.interp))
									{name: param.name, t: param.opt || Types.isOpen(param.kind) ? null : Types.written(param.kind), opt: param.opt}
							], expr: null, ret: fn.ret == null ? null : Types.written(Types.kindOf(fn.ret, type.interp))});
					}
				}
		];

		made.push({
			d: DInterface({
				name: called(type),
				params: [],
				meta: c.meta,
				isPrivate: c.isPrivate,
				extend: null,
				implement: [for (parent in type.parents) if (parent != null) named(parent)],
				fields: fields,
				isExtern: false
			}),
			pos: pos
		});
	}

	/** Makes an enum ready. */
	function enumOf(type:ScriptedEnum, e:EnumDecl, pos:Position):Void {
		var constructs:Map<String, EnumFieldDecl> = [
			for (name => construct in e.constructs)
				name => {
					name: construct.name,
					meta: construct.meta,
					arguments: construct.arguments == null ? null : [
						for (param in Types.parameters(construct.arguments, module.interp))
							{name: param.name, t: Types.isOpen(param.kind) ? null : Types.written(param.kind), opt: param.opt}
					]
				}
		];

		made.push({
			d: DEnum({
				name: called(type),
				params: [],
				meta: e.meta,
				isPrivate: e.isPrivate,
				constructs: constructs,
				names: e.names
			}),
			pos: pos
		});
	}
}
#end
