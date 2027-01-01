package hxscript.hl;

#if (hl && hxscript_hl)
import haxe.io.Bytes;
import hxscript.compile.GlobalUse;
import hxscript.compile.Layout.Machine;
import hxscript.compile.Layout.Plan;
import hxscript.compile.Layout.pathOf;
import hxscript.compile.Layout.typeNamed;
import hxscript.compile.Unit;
import hxscript.compile.Unsupported;
import hxscript.hl.Code.Home;
import hxscript.hl.Support.Own;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Globals;
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.types.TypeCollection;
import hxscript.types.TypeTools;
import hxscript.compile.Step;

/** The first value of a static variable, which a function of its own works out. */
typedef First = {
	/** The place the interpreter gave it among all of them, for one that has its value already. */
	var rank:Int;

	/** The place it was written at. */
	var at:Int;

	/** The function. */
	var findex:Int;

	/** What its class is called. */
	var path:String;

	/** The name of `compile.Step`. */
	var name:String;
}

/** A type of the host that compiled code names. */
typedef HostType = {
	/** The name HashLink has for it. */
	var name:String;

	/** The type itself. */
	var type:Dynamic;
}

/**
 * Writes what `compile.Lower` makes of a module as HashLink bytecode.
 *
 * It reads the few forms that pass writes and refuses everything else. An expression's own type is only taken for true
 * where the pass has written one; everywhere else a value is an object, whose own type HashLink looks at when it is used.
 */
class Emitter {
	/** The class compiled code asks for everything an instruction cannot answer. */
	static inline var HELPER:String = 'hxscript.runtime.Compiled';

	/** The class that reads and writes fields by their names. */
	static inline var FIELDS:String = 'hxscript.runtime.Fields';

	/** The class that knows what names of the host stand for. */
	static inline var GLOBALS:String = 'hxscript.runtime.Globals';

	/** The class for what only HashLink needs to be asked. */
	static inline var SUPPORT:String = 'hxscript.hl.Support';

	/** How many values the functions of `Support` take one by one at most. */
	static inline var SINGLY:Int = 4;

	/** The functions that look a type up by its name, which depends on the world that asks. */
	static final WORLDLY:Map<String, Array<String>> = [
		'Type' => ['resolveClass', 'resolveEnum'],
		'haxe.rtti.Meta' => ['getType', 'getStatics', 'getFields'],
		'haxe.Unserializer' => ['run', 'new'],
		'Reflect' => ['hasField', 'fields'],
		HELPER => ['kept', 'failed', 'received', 'begun', 'make', 'constant']
	];

	/** The types the host may promise for a name it puts into reach. */
	static final TYPED:Array<String> = ['Int', 'Float', 'Bool', 'String'];

	/** Whether the host keeps the sign of a zero it negates, as a program made through C does. */
	static final SIGNED:Bool = isSigned(Std.parseFloat('0'));

	/** The bytecode. */
	var module:Bytecode = new Bytecode();

	/** What the types of the batch look like. */
	var layout:Layout;

	/** Script types that are compiled already or stay interpreted, which this batch cannot name, with the reason where one is known. */
	var missing:Map<String, Null<String>>;

	/** The types the host has promised for names it puts into reach. */
	var pins:Map<String, String>;

	/** The world the modules belong to. */
	var world:Environment;

	/** The classes of the batch, by path. */
	public var forms(default, null):Map<String, Form> = [];

	/** The same in the order they were laid out, a base class first. */
	public var order(default, null):Array<Form> = [];

	/** The declarations of the classes, by path. */
	var declared:Map<String, ClassDecl> = [];

	/** The entries that stand for a class of the host, which the loader puts in their place. */
	public var links(default, null):Array<{at:Int, type:hl.Type}> = [];

	/** What has to be put into globals before anything runs. */
	public var fills(default, null):Array<{at:Int, value:Dynamic}> = [];

	/** The first values of the static variables. */
	public var firsts(default, null):Array<First> = [];

	/** The names of the host each module reads. */
	public var globalUses(default, null):Array<GlobalUse> = [];

	/** The global of everything of the host that was named so far, by a text that tells it apart. */
	var kept:Map<String, Int> = [];

	/** The types of the host that were named so far, by path. */
	var natives:Map<String, HostType> = [];

	/** The static fields each class of the host has, by the name HashLink has for it. */
	var statics:Map<String, Map<String, Bool>> = [];

	/** The type of nothing. */
	var nothing:Int;

	/** The type of an `Int`. */
	var whole:Int;

	/** The type of a `Float`. */
	var broken:Int;

	/** The type of a `Single`. */
	var single:Int;

	/** The type of a `Bool`. */
	var flag:Int;

	/** The type of everything that is an object. */
	var object:Int;

	/** The type of a structure that is being made. */
	var structure:Int;

	/** What the module being written is called. */
	var unit:String = '';

	/** The names the host has put into the module's reach, or null. */
	var scope:Null<Interp> = null;

	/** The class being written. */
	var form:Null<Form> = null;

	/** The function being written. */
	var code:Null<Code> = null;

	/** The global with the type the function being written gives the host, or -1. */
	var given:Int = -1;

	/** The local variables that are given a value while a closure has them. */
	var cells:Map<String, Bool> = [];

	/** The local variables that are given a value after they were made. */
	var changed:Map<String, Bool> = [];

	/** The local variables of the blocks around the place reached that lie in registers of their own. */
	var locals:Array<String> = [];

	/** Where the expression being written stands. */
	var at:Null<Position> = null;

	/**
	 * @param layout What the types of the batch look like.
	 * @param units The modules, as `compile.Lower` leaves them.
	 * @param missing The paths of script types that are not in the batch, with the reason where one is known.
	 * @param pins What the host has promised for names it puts into reach, each `name` or `name:Type`.
	 * @param world The world the modules belong to.
	 */
	public function new(layout:Layout, units:Array<Unit>, missing:Map<String, Null<String>>, pins:Array<String>, world:Environment) {
		this.layout = layout;
		this.missing = missing;
		this.pins = [for (entry in pins) entry.split(':')[0] => entry.split(':')[1] ?? 'Dynamic'];
		this.world = world;

		nothing = module.prim(HVoid);
		whole = module.prim(HI32);
		broken = module.prim(HF64);
		single = module.prim(HF32);
		flag = module.prim(HBool);
		object = module.prim(HDyn);
		structure = module.prim(HDynObj);

		var paths:Array<String> = [];
		for (input in units) {
			var pack:String = '';
			for (decl in input.decls)
				switch (decl.d) {
					case DPackage(path):
						pack = path.length == 0 ? '' : path.join('.') + '.';
					case DClass(c):
						declared.set(pack + c.name, c);
						paths.push(pack + c.name);
					case _:
				}
		}
		for (path in paths)
			lay(path);
	}

	/** @return A class of the batch, laid out behind the one it extends. */
	function lay(path:String):Form {
		var known:Null<Form> = forms.get(path);
		if (known != null)
			return known;

		var plan:Plan = layout.of(path);
		var above:Null<Plan> = layout.baseOf(plan);
		var base:Null<Form> = above == null ? null : lay(above.path);
		var host:Null<hl.Type> = plan.above == null || above != null ? null : layout.typeOf(plan.above);
		var made:Form = {
			plan: plan,
			base: base,
			host: host,
			type: module.reserveType(),
			holder: module.reserveType(),
			global: 0,
			fieldCount: base != null ? base.fieldCount : host == null ? 0 : Loader.fieldCount(host),
			seatCount: base != null ? base.seatCount : host == null ? 0 : Loader.protoCount(host)
		};
		made.global = module.global(made.holder);
		forms.set(path, made);
		order.push(made);

		var first:Int = Loader.fieldCount(hl.Type.get((null : hl.BaseType.Class)));
		for (field in declared.get(path).fields) {
			var isShared:Bool = field.access.contains(AStatic);
			switch (field.kind) {
				case KVar(v) if (isStored(field, v)):
					var type:Int = typeOf((isShared ? plan.values : plan.fields).get(field.name));
					if (isShared)
						addStatic(made, first, field.name, type);
					else
						addField(made, field.name, type);

				case KVar(_):

				case KFunction(_):
					var findex:Int = module.reserve();
					if (isShared || field.name == 'new') {
						made.functions.set(field.name, findex);
						if (isShared)
							addStatic(made, first, field.name, object);
					} else
						addMethod(made, field.name, findex);
			}
		}
		return made;
	}

	function addStatic(made:Form, first:Int, name:String, type:Int):Void {
		made.staticPlaces.set(name, first + made.statics.length);
		made.statics.push({name: module.stringId(name), type: type});
	}

	function addField(made:Form, name:String, type:Int):Void {
		made.places.set(name, made.fieldCount++);
		made.fields.push({name: module.stringId(name), type: type});
	}

	/** Gives a method its seat, which is that of the one it overrides, or lets a variable hold it when it can be given another value. */
	function addMethod(made:Form, name:String, findex:Int):Void {
		made.methods.set(name, findex);
		if (made.plan.methods.get(name).isDynamic) {
			if (made.placeOf(name) < 0)
				addField(made, name, object);
			made.bindings.push(made.placeOf(name));
			made.bindings.push(findex);
			return;
		}

		var seat:Int = made.base == null ? -1 : made.base.seatOf(name);
		var host:Null<hl.Type> = layout.hostTypeOf(made.plan);
		if (seat < 0 && host != null)
			seat = Loader.protoAt(host, name);
		if (seat < 0 && layout.calledAs(made.plan, name) != null)
			seat = made.seatCount++;
		if (seat >= 0)
			made.seats.set(name, seat);
		made.protos.push({name: module.stringId(name), findex: findex, pindex: seat});
	}

	/** @return Whether a variable has a place of its own. */
	static function isStored(field:FieldDecl, v:VarDecl):Bool {
		if (v.get == null || v.get == 'default' || v.get == 'null' || v.set == null || v.set == 'default' || v.set == 'null')
			return true;
		for (entry in field.meta ?? [])
			if (entry.name == ':isVar')
				return true;
		return false;
	}

	/** @return The finished bytecode. */
	public function finish():Bytes {
		var above:hl.Type = hl.Type.get((null : hl.BaseType.Class));
		for (made in order) {
			if (made.base == null && made.host != null)
				links.push({at: made.type, type: made.host});
			links.push({at: made.holder, type: above});
			module.defineType(made.type,
				TObj(module.stringId(made.plan.path), made.fields, made.protos, made.base == null ? -1 : made.base.type, made.global + 1, made.bindings));
			module.defineType(made.holder, TObj(module.stringId(TypeTools.textOf(made.plan.path)), made.statics, [], -1, 0));
		}

		var entry:Int = module.reserve();
		module.add({type: module.typeId(TFun([], nothing)), findex: entry, regs: [nothing], ops: [{op: ORet, args: [0]}]});
		module.entry = entry;
		return module.pack();
	}

	/**
	 * Writes the types of a module.
	 *
	 * @param decls Its declarations, as `compile.Lower` leaves them.
	 * @param name What the module is called.
	 * @param scope The interpreter that knows the names the host has put into its reach, or null.
	 */
	public function emit(decls:Array<ModuleDecl>, name:String, scope:Null<Interp>):Void {
		this.unit = name;
		this.scope = scope;

		var pack:String = '';
		for (decl in decls) {
			at = decl.pos;
			switch (decl.d) {
				case DPackage(path):
					pack = path.length == 0 ? '' : path.join('.') + '.';
				case DClass(c):
					classOf(c, pack + c.name);
				case DInterface(_) | DEnum(_):
				case _:
					throw refusal('a declaration that is not made ready');
			}
		}
	}

	function refusal(reason:String):Unsupported {
		return new Unsupported(reason, at);
	}

	/** Writes the functions of a class. */
	function classOf(c:ClassDecl, path:String):Void {
		form = forms.get(path);
		var plan:Plan = form.plan;
		if (plan.above != null && form.base == null) {
			nativeOf(plan.above);
			if (form.host == null)
				throw refusal('extends ${plan.above}, which is no class of the host');
		}
		for (one in plan.interfaces)
			if (layout.of(one) == null)
				nativeOf(one);

		var host:Null<hl.Type> = layout.hostTypeOf(plan);
		for (field in c.fields)
			switch (field.kind) {
				case KFunction(fn):
					method(field, fn, host);
				case KVar(v):
					if (host != null && form.places.exists(field.name) && Loader.declares(host, field.name))
						throw refusal('${field.name}, which ${layout.hostOf(plan)} has already');
					variable(field, v);
			}

		if (form.methods.exists('toString') && (form.base == null || form.base.declaring('toString') == null) && (host == null || Loader.protoAt(host, 'toString') < 0))
			writeText();
	}

	/** Writes the method HashLink asks for the text of an object. */
	function writeText():Void {
		var findex:Int = module.reserve();
		var bytes:Int = module.prim(HBytes);
		code = new Code('Bytes');
		code.self = code.add(form.type);

		var machine:Machine = form.plan.methods.get('toString');
		var text:Int = invokeOn(code.self, form, 'toString', machine, [for (place in machine.args) blank(place)], -1);
		var made:Int = code.temp(bytes);
		var asks:Int = code.temp(module.typeId(TFun([object], bytes)));
		code.op(OGetGlobal, [asks, functionOf(SUPPORT, 'text', module.typeId(TFun([object], bytes)))]);
		code.op(OCallClosure, [made, asks, fit(text, 'Dynamic')]);
		code.op(ORet, [made]);
		module.add({type: module.typeId(TFun([form.type], bytes)), findex: findex, regs: code.regs, ops: code.ops});
		form.protos.push({name: module.stringId('__string'), findex: findex, pindex: -1});
		code = null;
	}

	/** Writes a method, a static function or a constructor. */
	function method(field:FieldDecl, fn:FunctionDecl, host:Null<hl.Type>):Void {
		var isStatic:Bool = field.access.contains(AStatic);
		var isShared:Bool = isStatic || field.name == 'new';
		var machine:Machine = (isShared ? form.plan.functions : form.plan.methods).get(field.name);
		given = -1;
		if (!isShared)
			checkOverride(field, fn, machine, host);

		settle(fn.args, fn.expr);
		code = new Code(machine.gives);
		if (!isStatic)
			code.self = code.add(form.type);
		var args:Array<Int> = [for (place in machine.args) code.add(typeOf(place))];
		body(fn.args, machine, args, fn.expr);

		module.add({
			type: functionType(isStatic ? -1 : form.type, machine),
			findex: (isShared ? form.functions : form.methods).get(field.name),
			regs: code.regs,
			ops: code.ops
		});
		code = null;
	}

	/** Refuses a method that the host could not call the way it calls its own. */
	function checkOverride(field:FieldDecl, fn:FunctionDecl, machine:Machine, host:Null<hl.Type>):Void {
		if (host == null || !layout.isHosted(form.plan, field.name))
			return;
		if (field.access.contains(ADynamic))
			throw refusal('${field.name} of the host as a function that can be given another value');
		if (Loader.protoAt(host, field.name) < 0) {
			if (Loader.fieldKind(host, field.name) >= 0)
				throw refusal('${field.name}, which is a variable of the host');
			return;
		}
		if (fn.args.length > machine.args.length)
			throw refusal('${field.name} with more arguments than the host hands over');
		for (place in machine.args)
			if (place == 'Other' || place == 'Other?' || place == 'Dynamic?')
				throw refusal('${field.name}, which takes what no script can hold');
		if (machine.gives == 'Other')
			throw refusal('${field.name}, which gives what no script can hold');
		if (machine.gives == 'Own') {
			var type:Null<hl.Type> = Loader.protoType(host, field.name, -1);
			if (type == null)
				throw refusal('${field.name}, which gives a type of the host that the native module does not tell');
			given = constant('${layout.hostOf(form.plan)}.${field.name} gives', new Own(type));
		}
	}

	/** Writes what gives a static variable its first value, and what lets it go on with the one it had before. */
	function variable(field:FieldDecl, v:VarDecl):Void {
		if (!field.access.contains(AStatic))
			return;

		if (v.kept != null)
			step(field, v.kept, field.name + Step.KEPT, v.rank);
		if (v.expr != null)
			step(field, v.expr, field.name, v.rank);
	}

	/** Writes a function that gives a static variable a value. */
	function step(field:FieldDecl, value:Expr, name:String, rank:Null<Int>):Void {
		settle([], value);
		code = new Code('Void');
		var first:Int = fitted(value, form.plan.values.get(field.name));
		var owner:Int = code.temp(form.holder);
		code.op(OGetGlobal, [owner, form.global]);
		code.op(OSetField, [owner, form.staticPlaces.get(field.name), first]);
		code.op(ORet, [code.temp(nothing)]);

		var findex:Int = module.reserve();
		module.add({type: module.typeId(TFun([], nothing)), findex: findex, regs: code.regs, ops: code.ops});
		firsts.push({rank: rank ?? -1, at: firsts.length, findex: findex, path: form.plan.path, name: name});
		code = null;
	}

	/** Finds the local variables of a function that a closure shares with the code around it. */
	function settle(args:Array<Argument>, body:Expr):Void {
		var homes:Map<String, Int> = [for (arg in args) arg.name => 0];
		var captured:Map<String, Bool> = [];
		cells = [];
		changed = [];
		locals = [];

		function scan(e:Expr, depth:Int):Void {
			switch (e.e) {
				case EIdent(name):
					if (homes.exists(name) && homes.get(name) < depth)
						captured.set(name, true);
				case EBinop('=', {e: EIdent(name)}, _):
					changed.set(name, true);
				case EVar(name, _, _, _, _, _) | ETry(_, name, _, _, _):
					homes.set(name, depth);
				case EFunction(own, inner, _, _, _):
					var hidden:Array<Null<Int>> = [for (arg in own) homes.get(arg.name)];
					for (arg in own)
						homes.set(arg.name, depth + 1);
					scan(inner, depth + 1);
					for (i => home in hidden)
						if (home != null)
							homes.set(own[i].name, home);
					return;
				case _:
			}
			ExprTools.iter(e, inner -> scan(inner, depth));
		}

		scan(body, 0);
		for (name in captured.keys())
			if (changed.exists(name))
				cells.set(name, true);
	}

	/**
	 * Writes what a function does.
	 *
	 * @param args The arguments a script writes.
	 * @param machine Where they and the result are kept.
	 * @param regs The registers they arrive in.
	 * @param work What it does.
	 */
	function body(args:Array<Argument>, machine:Machine, regs:Array<Int>, work:Expr):Void {
		for (i => arg in args) {
			var place:String = machine.args[i];
			var own:String = Layout.placeOfArgument(arg);
			if (!cells.exists(arg.name) && (place == own || own == 'Dynamic' && place != 'Single' && place.charCodeAt(place.length - 1) != '?'.code && !changed.exists(arg.name)))
				code.homes.set(arg.name, {reg: regs[i], place: place, cell: -1});
			else
				declare(arg.name, own, opened(regs[i], place));
		}

		for (e in listOf(work))
			statement(e);
		if (!isOver(work))
			leave(null);
	}

	/** @return What an argument of a method of the host holds, which is null when it lies nowhere. */
	function opened(reg:Int, place:String):Int {
		if (place.charCodeAt(place.length - 1) != '?'.code)
			return reg;

		var made:Int = code.take(object);
		code.op(ONull, [made]);
		var skip:Int = code.jump(OJNull, [reg]);
		var value:Int = code.temp(typeOf(place.substr(0, place.length - 1)));
		code.op(OUnref, [value, reg]);
		code.op(OToDyn, [made, value]);
		code.land([skip]);
		return made;
	}

	/** @return The type of a function. */
	function functionType(self:Int, machine:Machine):Int {
		var args:Array<Int> = [for (place in machine.args) typeOf(place)];
		if (self >= 0)
			args.unshift(self);
		return module.typeId(TFun(args, typeOf(machine.gives)));
	}

	/** @return The type of the registers of a place. */
	function typeOf(place:String):Int {
		return switch (place) {
			case 'Int': whole;
			case 'Float': broken;
			case 'Bool': flag;
			case 'Single': single;
			case 'Void': nothing;
			case 'Int?' | 'Float?' | 'Bool?' | 'Single?': module.typeId(TRef(typeOf(place.substr(0, place.length - 1))));
			case _: object;
		}
	}

	/** @return The statements of a block, or the one statement that stands for it. */
	static function listOf(e:Expr):Array<Expr> {
		return switch (e.e) {
			case EBlock(list): list;
			case _: [e];
		}
	}

	/** @return Whether nothing after a statement is ever reached. */
	static function isOver(e:Expr):Bool {
		return switch (e.e) {
			case EReturn(_) | EThrow(_): true;
			case EBlock(list): list.length > 0 && isOver(list[list.length - 1]);
			case EIf(_, yes, no): no != null && isOver(yes) && isOver(no);
			case _: false;
		}
	}

	/** @return A register of a type, which is the one that is wished for when that is of the type. */
	inline function room(type:Int, wish:Int):Int {
		return wish >= 0 && code.regs[wish] == type ? wish : code.temp(type);
	}

	/** @return A register with what stands in a place before anything is put there. */
	function blank(place:String, wish:Int = -1):Int {
		var made:Int = room(typeOf(place), wish);
		switch (place) {
			case 'Int': code.op(OInt, [made, module.intId(0)]);
			case 'Float' | 'Single': code.op(OFloat, [made, module.floatId(0.0)]);
			case 'Bool': code.op(OBool, [made, 0]);
			case 'Void':
			case _: code.op(ONull, [made]);
		}
		return made;
	}

	/**
	 * @param reg A register with a value.
	 * @param place A place.
	 * @param wish The register it should end in, or -1.
	 * @return A register with the value the way that place has it.
	 */
	function fit(reg:Int, place:String, wish:Int = -1):Int {
		var type:Int = typeOf(place);
		var from:Int = code.regs[reg];
		if (from == type) {
			if (wish < 0 || wish == reg)
				return reg;
			code.op(OMov, [wish, reg]);
			return wish;
		}
		if (type == nothing)
			return code.temp(nothing);
		if (from == nothing)
			return blank(place, wish);

		var isNumber:Bool = from == whole || from == broken || from == single;
		if (type != object && !isNumber && from != object)
			reg = fit(reg, 'Dynamic');

		var made:Int = room(type, wish);
		if (type == object)
			code.op(isNumber || from == flag ? OToDyn : OMov, [made, reg]);
		else if (isNumber && type == whole)
			code.op(OToInt, [made, reg]);
		else if (isNumber && type != flag)
			code.op(OToSFloat, [made, reg]);
		else
			code.op(OSafeCast, [made, isNumber ? fit(reg, 'Dynamic') : reg]);
		return made;
	}

	/** @return A register with the value of an expression the way a place has it. */
	function fitted(e:Expr, place:String, wish:Int = -1):Int {
		return fit(value(e, wish), place, wish);
	}

	/** @return Whether a zero that is negated divides to an infinity below zero. */
	static function isSigned(zero:Float):Bool {
		return 1 / -zero < 0;
	}

	/** @return The place a value is known to belong to, `Dynamic` when nothing is known. */
	static inline function known(e:Expr):String {
		return Layout.placeOf(e.t);
	}

	static function isText(e:Expr):Bool {
		return e.e.match(EConst(CString(_, _))) || e.t != null && e.t.match(CTPath(['String'], _));
	}

	/** @return The local variable an expression reads or gives a value, or null. */
	static function localIn(e:Expr):Null<String> {
		return switch (e.e) {
			case EIdent(name) | EBinop('=', {e: EIdent(name)}, _): name;
			case EParent(inner): localIn(inner);
			case _: null;
		}
	}

	/** @return Whether an expression gives a local variable a value. */
	static function assigns(e:Expr, name:String):Bool {
		var found:Bool = false;
		function search(e:Expr):Void {
			switch (e.e) {
				case EBinop('=', {e: EIdent(other)}, _) if (other == name):
					found = true;
				case _:
			}
			if (!found)
				ExprTools.iter(e, search);
		}
		search(e);
		return found;
	}

	/**
	 * Works out values one after the other.
	 *
	 * @param list The expressions.
	 * @param places Where each of them belongs, or null to leave it as it comes.
	 * @return The registers they are in.
	 */
	function operands(list:Array<Expr>, ?places:Array<String>):Array<Int> {
		var regs:Array<Int> = [];
		for (i => e in list) {
			var reg:Int = places == null ? value(e) : fitted(e, places[i]);
			var name:Null<String> = localIn(e);
			if (name != null && changed.exists(name)) {
				var home:Null<Home> = code.homes.get(name);
				if (home != null && home.reg == reg)
					for (later in i + 1...list.length)
						if (assigns(list[later], name)) {
							var made:Int = code.temp(code.regs[reg]);
							code.op(OMov, [made, reg]);
							reg = made;
							break;
						}
			}
			regs.push(reg);
		}
		return regs;
	}

	/** @return Two operands, each the way what is known about it makes an operator treat it. */
	function pair(a:Expr, b:Expr):Array<Int> {
		var regs:Array<Int> = operands([a, b]);
		for (i => e in [a, b])
			switch (known(e)) {
				case place = 'Int' | 'Float': regs[i] = fit(regs[i], place);
				case _:
			}
		return regs;
	}

	/** Makes a local variable. */
	function declare(name:String, place:String, first:Int):Void {
		if (cells.exists(name)) {
			var cell:Int = cellOf(place);
			var reg:Int = code.take(cell);
			var held:Int = fit(first, place);
			code.op(ONew, [reg]);
			code.op(OSetField, [reg, 0, held]);
			code.homes.set(name, {reg: reg, place: place, cell: cell});
		} else {
			var reg:Int = code.take(typeOf(place));
			fit(first, place, reg);
			code.homes.set(name, {reg: reg, place: place, cell: -1});
		}
		locals.push(name);
	}

	/** @return The type of an object that holds one value of a place. */
	function cellOf(place:String):Int {
		return module.typeId(TObj(module.stringId('hxscript.' + place), [{name: module.stringId('value'), type: typeOf(place)}], [], -1, 0));
	}

	/** Ends the reach of every local variable made since there were `count`. */
	function forget(count:Int):Void {
		while (locals.length > count) {
			var name:String = locals.pop();
			code.give(code.homes.get(name).reg);
			code.homes.remove(name);
		}
	}

	/** Writes a statement. */
	function statement(e:Expr):Void {
		at = e.pos ?? at;
		var mark:Int = code.mark();
		switch (e.e) {
			case EBlock(list):
				var count:Int = locals.length;
				for (one in list)
					statement(one);
				forget(count);

			case EVar(name, t, first, null, null, _):
				variableOf(name, Layout.placeOf(t), first);

			case EIf(test, yes, no):
				var skips:Array<Int> = [];
				condition(test, false, skips);
				code.release(mark);
				statement(yes);
				if (no == null)
					code.land(skips);
				else {
					var end:Int = code.jump(OJAlways, []);
					code.land(skips);
					statement(no);
					code.land([end]);
				}

			case EWhile(test, body):
				var start:Int = code.label();
				var exits:Array<Int> = [];
				condition(test, false, exits);
				code.release(mark);
				code.loops.push({breaks: exits, nexts: [], traps: code.traps});
				statement(body);
				code.land(code.loops.pop().nexts);
				code.back(start);
				code.land(exits);

			case EDoWhile(test, body):
				var start:Int = code.label();
				var exits:Array<Int> = [];
				code.loops.push({breaks: exits, nexts: [], traps: code.traps});
				statement(body);
				code.land(code.loops.pop().nexts);
				condition(test, false, exits);
				code.back(start);
				code.land(exits);

			case EBreak:
				leap(code.loops[code.loops.length - 1].breaks);

			case EContinue:
				leap(code.loops[code.loops.length - 1].nexts);

			case EReturn(v):
				leave(v);

			case EThrow(v):
				code.op(OThrow, [fitted(v, 'Dynamic')]);

			case ETry(body, name, _, handler, null):
				attempt(body, name, handler);

			case ESwitch(v, cases, other):
				choice(v, cases, other);

			case _:
				value(e);
		}
		code.release(mark);
	}

	/** Makes a local variable of what a statement says about it. */
	function variableOf(name:String, place:String, first:Null<Expr>):Void {
		if (cells.exists(name)) {
			declare(name, place, first == null ? blank(place) : fitted(first, place));
			return;
		}

		var reg:Int = code.take(typeOf(place));
		if (first == null)
			blank(place, reg);
		else
			fitted(first, place, reg);
		code.homes.set(name, {reg: reg, place: place, cell: -1});
		locals.push(name);
	}

	/** Jumps out of what a loop repeats, past the handlers that wait inside it. */
	function leap(jumps:Array<Int>):Void {
		for (_ in code.loops[code.loops.length - 1].traps...code.traps)
			code.op(OEndTrap, [0]);
		jumps.push(code.jump(OJAlways, []));
	}

	/** Leaves the function with a value, or with nothing. */
	function leave(v:Null<Expr>):Void {
		var result:Int;
		if (code.gives == 'Void') {
			if (v != null)
				value(v);
			result = code.temp(nothing);
		} else if (v == null)
			result = blank(code.gives);
		else if (given >= 0)
			result = foreign(SUPPORT, 'own', [fitted(v, 'Dynamic'), read(given)]);
		else
			result = fitted(v, code.gives);

		for (_ in 0...code.traps)
			code.op(OEndTrap, [0]);
		code.op(ORet, [result]);
	}

	/** Writes a statement whose errors are handled. */
	function attempt(work:Expr, name:String, handler:Expr):Void {
		var raised:Int = code.take(object);
		var trap:Int = code.jump(OTrap, [raised]);
		code.traps++;
		statement(work);
		code.traps--;
		code.op(OEndTrap, [1]);
		var end:Int = code.jump(OJAlways, []);

		code.land([trap]);
		var count:Int = locals.length;
		declare(name, 'Dynamic', raised);
		statement(handler);
		forget(count);
		code.land([end]);
		code.give(raised);
	}

	/** Writes a choice between constants. */
	function choice(v:Expr, cases:Array<{values:Array<Expr>, expr:Expr, ?guard:Expr}>, other:Null<Expr>):Void {
		var held:Int = value(v);
		if (known(v) == 'Int' || known(v) == 'Float')
			held = fit(held, known(v));

		var ends:Array<Int> = [];
		for (one in cases) {
			if (one.guard != null)
				throw refusal('a condition behind a pattern');

			var hits:Array<Int> = [];
			for (constant in one.values)
				if (constant.e.match(EIdent('null')))
					hits.push(code.jump(OJNull, [fit(held, 'Dynamic')]));
				else
					compared('==', [held, value(constant)], true, hits);
			var skip:Int = code.jump(OJAlways, []);
			code.land(hits);
			statement(one.expr);
			ends.push(code.jump(OJAlways, []));
			code.land([skip]);
		}
		if (other != null)
			statement(other);
		code.land(ends);
	}

	/**
	 * Asks a condition.
	 *
	 * @param e The condition.
	 * @param wanted What it has to be for the jump.
	 * @param jumps Gets every jump that is made then.
	 */
	function condition(e:Expr, wanted:Bool, jumps:Array<Int>):Void {
		at = e.pos ?? at;
		switch (e.e) {
			case EParent(inner):
				condition(inner, wanted, jumps);

			case EIdent(name = 'true' | 'false'):
				if ((name == 'true') == wanted)
					jumps.push(code.jump(OJAlways, []));

			case EUnop('!', _, inner):
				condition(inner, !wanted, jumps);

			case EBinop(op = '&&' | '||', a, b):
				if ((op == '||') == wanted) {
					condition(a, wanted, jumps);
					condition(b, wanted, jumps);
				} else {
					var past:Array<Int> = [];
					condition(a, !wanted, past);
					condition(b, wanted, jumps);
					code.land(past);
				}

			case EBinop(op = '==' | '!=', a, {e: EIdent('null')}):
				var reg:Int = fit(value(a), 'Dynamic');
				jumps.push(code.jump((op == '==') == wanted ? OJNull : OJNotNull, [reg]));

			case EBinop(op = '==' | '!=' | '<' | '<=' | '>' | '>=', a, b):
				compared(op, pair(a, b), wanted, jumps);

			case _:
				jumps.push(code.jump(wanted ? OJTrue : OJFalse, [fitted(e, 'Bool')]));
		}
	}

	/** Compares two values, and jumps when that says what is wanted. */
	function compared(op:String, sides:Array<Int>, wanted:Bool, jumps:Array<Int>):Void {
		var a:Int = sides[0];
		var b:Int = sides[1];
		var left:Int = code.regs[a];
		var right:Int = code.regs[b];
		var isBroken:Bool = false;
		if ((left == whole || left == broken) && (right == whole || right == broken)) {
			isBroken = left == broken || right == broken;
			if (isBroken) {
				a = fit(a, 'Float');
				b = fit(b, 'Float');
			}
		} else if (left != flag || right != flag) {
			a = fit(a, 'Dynamic');
			b = fit(b, 'Dynamic');
			if (op != '==' && op != '!=') {
				var answer:Int = foreign(HELPER, op == '<' ? 'less' : op == '<=' ? 'atMost' : op == '>' ? 'more' : 'atLeast', [a, b]);
				jumps.push(code.jump(wanted ? OJTrue : OJFalse, [answer]));
				return;
			}
		}

		jumps.push(switch (op) {
			case '==': code.jump(wanted ? OJEq : OJNotEq, [a, b]);
			case '!=': code.jump(wanted ? OJNotEq : OJEq, [a, b]);
			case '<': code.jump(wanted ? OJSLt : isBroken ? OJNotLt : OJSGte, [a, b]);
			case '>': code.jump(wanted ? OJSLt : isBroken ? OJNotLt : OJSGte, [b, a]);
			case '>=': code.jump(wanted ? OJSGte : isBroken ? OJNotGte : OJSLt, [a, b]);
			case _: code.jump(wanted ? OJSGte : isBroken ? OJNotGte : OJSLt, [b, a]);
		});
	}

	/** @return A register with what a condition says. */
	function asked(e:Expr, wish:Int):Int {
		var hits:Array<Int> = [];
		condition(e, true, hits);
		var made:Int = room(flag, wish);
		code.op(OBool, [made, 0]);
		var end:Int = code.jump(OJAlways, []);
		code.land(hits);
		code.op(OBool, [made, 1]);
		code.land([end]);
		return made;
	}

	/**
	 * Works out a value.
	 *
	 * @param e The expression.
	 * @param wish The register it should end in where that is possible, or -1. Nothing is put there before everything the
	 *        value is made of is worked out.
	 * @return The register it is in.
	 */
	function value(e:Expr, wish:Int = -1):Int {
		at = e.pos ?? at;
		switch (e.e) {
			case EConst(CInt(v)):
				var made:Int = room(whole, wish);
				code.op(OInt, [made, module.intId(v)]);
				return made;

			case EConst(CFloat(v)):
				var made:Int = room(broken, wish);
				code.op(OFloat, [made, module.floatId(v)]);
				return made;

			case EConst(CString(v, _)):
				return text(v, wish);

			case EConst(CReg(pattern, flags)):
				return foreign(SUPPORT, 'regex', [text(pattern), text(flags ?? '')], wish);

			case EIdent('null'):
				return blank('Dynamic', wish);

			case EIdent(name = 'true' | 'false'):
				var made:Int = room(flag, wish);
				code.op(OBool, [made, name == 'true' ? 1 : 0]);
				return made;

			case EIdent('this'):
				return fit(code.self, 'Dynamic', wish);

			case EIdent(name):
				return named(e, name, wish);

			case EParent(inner):
				return value(inner, wish);

			case EBinop('=', target, given):
				return assign(target, given, wish);

			case EBinop('&&' | '||' | '==' | '!=' | '<' | '<=' | '>' | '>=', _, _) | EUnop('!', _, _):
				return asked(e, wish);

			case EBinop(op, a, b):
				return binary(op, e, a, b, wish);

			case EUnop('-', _, inner):
				var reg:Int = value(inner);
				if (code.regs[reg] != whole || known(inner) == 'Float')
					reg = fit(reg, known(inner) == 'Int' ? 'Int' : 'Float');
				var made:Int = room(code.regs[reg], wish);
				if (SIGNED && code.regs[reg] == broken) {
					var turning:Int = code.temp(broken);
					code.op(OFloat, [turning, module.floatId(-1.0)]);
					code.op(OMul, [made, reg, turning]);
				} else {
					code.op(ONeg, [made, reg]);
				}
				return made;

			case EUnop('~', _, inner):
				var reg:Int = fitted(inner, 'Int');
				var all:Int = code.temp(whole);
				code.op(OInt, [all, module.intId(-1)]);
				var made:Int = room(whole, wish);
				code.op(OXor, [made, reg, all]);
				return made;

			case ETernary(test, yes, no):
				return either(e, test, yes, no, wish);

			case EArray(owner, index):
				return foreign(SUPPORT, 'element', operands([owner, index], ['Dynamic', 'Int']), wish);

			case EArrayDecl(items):
				return list(items, wish);

			case EObject(fields):
				var made:Int = code.temp(structure);
				code.op(ONew, [made]);
				for (field in fields) {
					var mark:Int = code.mark();
					var held:Int = value(field.e);
					if (code.regs[held] == object)
						foreign(SUPPORT, 'hold', [made, number(Loader.hash(field.name)), held]);
					else
						code.op(ODynSet, [made, module.stringId(field.name), held]);
					code.release(mark);
				}
				return fit(made, 'Dynamic', wish);

			case ENew(name, args):
				return construct(name.substr(1), args, wish);

			case EFunction(args, work, _, ret, _):
				return closure(args, work, ret, wish);

			case ECall(callee, args):
				return call(callee, args, wish);

			case EField(owner, name, _):
				return field(owner, name, wish);

			case ECheckType(inner, t):
				return switch (t) {
					case CTPath(['Array'], _): value(inner, wish);
					case CTPath([name = 'Int' | 'Float'], _): fitted(inner, name, wish);
					case _: throw refusal('a value read as another type');
				}

			case EMeta(':bypassAccessor', _, {e: EField(owner, name, _)}):
				return isKept(owner, name) ? load(owner, name, wish) : foreign(FIELDS, 'stored', [fitted(owner, 'Dynamic'), text(name)], wish);

			case _:
				throw refusal('an expression that is not made ready (${e.e.getName()})');
		}
	}

	/** @return A register with what a global holds. */
	function read(global:Int, wish:Int = -1):Int {
		var made:Int = room(object, wish);
		code.op(OGetGlobal, [made, global]);
		return made;
	}

	/** @return A register with a text. */
	inline function text(v:String, wish:Int = -1):Int {
		return read(constant(hasZero(v) ? '0"' + [for (i in 0...v.length) StringTools.fastCodeAt(v, i)].join(' ') : '"$v', v), wish);
	}

	/** @return Whether a character of a text is a zero, behind which a map does not look at its keys. */
	static function hasZero(v:String):Bool {
		for (i in 0...v.length)
			if (StringTools.fastCodeAt(v, i) == 0)
				return true;
		return false;
	}

	/**
	 * @param key A text that tells it apart from everything else.
	 * @param value Something of the host.
	 * @return The global that holds it.
	 */
	function constant(key:String, value:Dynamic):Int {
		var known:Null<Int> = kept.get(key);
		if (known != null)
			return known;

		var made:Int = module.global(object);
		fills.push({at: made, value: value});
		kept.set(key, made);
		return made;
	}

	/** @return The global that holds a static function of the host, which is called as a type. */
	function functionOf(type:String, name:String, as:Int):Int {
		var key:String = '$type.$name()';
		var known:Null<Int> = kept.get(key);
		if (known != null)
			return known;

		var made:Int = module.global(as);
		fills.push({at: made, value: Reflect.field(Type.resolveClass(type), name)});
		kept.set(key, made);
		return made;
	}

	/** @return What a name stands for: a local variable, a type or something of the host. */
	function named(e:Expr, name:String, wish:Int):Int {
		var type:Null<String> = typeNamed(e);
		if (type != null)
			return typeValue(type, wish);

		var home:Null<Home> = code.homes.get(name);
		if (home == null)
			return bound(name, wish);
		if (home.cell < 0)
			return home.reg;
		var made:Int = room(typeOf(home.place), wish);
		code.op(OField, [made, home.reg, 0]);
		return made;
	}

	/** @return A type as a value. */
	function typeValue(path:String, wish:Int = -1):Int {
		var own:Null<Form> = forms.get(path);
		if (own != null)
			return read(own.global, wish);
		if (layout.of(path) != null)
			return read(constant('@$path', world.resolve(path)), wish);
		var native:HostType = nativeOf(path);
		return read(constant('@${native.name}', native.type), wish);
	}

	/** @return One of two values. */
	function either(e:Expr, test:Expr, yes:Expr, no:Expr, wish:Int):Int {
		var place:String = known(e);
		if (place == 'Void')
			place = 'Dynamic';

		var skips:Array<Int> = [];
		condition(test, false, skips);
		var made:Int = room(typeOf(place), wish);
		fitted(yes, place, made);
		var end:Int = code.jump(OJAlways, []);
		code.land(skips);
		fitted(no, place, made);
		code.land([end]);
		return made;
	}

	/** @return What an operator with two sides answers. */
	function binary(op:String, e:Expr, a:Expr, b:Expr, wish:Int):Int {
		switch (op) {
			case '&' | '|' | '^' | '<<' | '>>' | '>>>':
				var sides:Array<Int> = operands([a, b], ['Int', 'Int']);
				var made:Int = room(whole, wish);
				code.op(switch (op) {
					case '&': OAnd;
					case '|': OOr;
					case '^': OXor;
					case '<<': OShl;
					case '>>': OSShr;
					case _: OUShr;
				}, [made, sides[0], sides[1]]);
				return made;

			case '+' if (isText(e)):
				return foreign(SUPPORT, 'joined', operands([a, b], ['Dynamic', 'Dynamic']), wish);

			case '+' | '-' | '*' | '/' | '%':
				return arithmetic(op, known(e), pair(a, b), wish);

			case _:
				throw refusal('the operator $op');
		}
	}

	/** @return What a sum, a difference and so on of two numbers is. */
	function arithmetic(op:String, place:String, sides:Array<Int>, wish:Int):Int {
		var a:Int = sides[0];
		var b:Int = sides[1];
		var isWhole:Bool = code.regs[a] == whole && code.regs[b] == whole;
		if (op == '+' && (code.regs[a] == object || code.regs[b] == object))
			return foreign(HELPER, 'add', [a, b], wish);

		if (op == '/' || !isWhole || place == 'Float') {
			a = fit(a, 'Float');
			b = fit(b, 'Float');
		}
		var made:Int = room(code.regs[a], wish);
		code.op(switch (op) {
			case '+': OAdd;
			case '-': OSub;
			case '*': OMul;
			case '/': OSDiv;
			case _: OSMod;
		}, [made, a, b]);
		return made;
	}

	/** @return A value put into a place, which answers what the place holds then. */
	function assign(target:Expr, given:Expr, wish:Int):Int {
		var isDirect:Bool = false;
		var place:Expr = target;
		switch (target.e) {
			case EMeta(':bypassAccessor', _, inner):
				isDirect = true;
				place = inner;
			case _:
		}

		switch (place.e) {
			case EIdent(name):
				var home:Null<Home> = code.homes.get(name);
				if (home == null)
					return foreign(GLOBALS, 'set', [number(siteOf(name)), value(given)], wish);
				if (home.cell < 0)
					return fitted(given, home.place, home.reg);
				var held:Int = fitted(given, home.place);
				code.op(OSetField, [home.reg, 0, held]);
				return held;

			case EArray(owner, index):
				var regs:Array<Int> = operands([owner, index, given]);
				foreign(SUPPORT, 'put', regs);
				return regs[2];

			case EField(owner, name, _):
				if (isKept(owner, name))
					return store(owner, name, given);

				var type:Null<String> = typeNamed(owner);
				if (type != null && layout.of(type) == null && !isDirect) {
					var native:HostType = nativeOf(type);
					if (!hasStatic(native, name) && hasStatic(native, 'set_' + name))
						return hosted(type, 'set_' + name, [given], wish);
				}

				var regs:Array<Int> = operands([owner, given], ['Dynamic', 'Dynamic']);
				return foreign(isDirect ? FIELDS : HELPER, isDirect ? 'store' : 'assign', [regs[0], text(name), regs[1]], wish);

			case _:
				throw refusal('a value put into something that is no place');
		}
	}

	/** @return A register with a whole number. */
	function number(v:Int):Int {
		var made:Int = code.temp(whole);
		code.op(OInt, [made, module.intId(v)]);
		return made;
	}

	/** @return A new list. */
	function list(items:Array<Expr>, wish:Int):Int {
		if (items.length <= SINGLY)
			return foreign(SUPPORT, 'list' + items.length, operands(items, [for (_ in items) 'Dynamic']), wish);

		var made:Int = foreign(SUPPORT, 'list0', []);
		for (item in items) {
			var mark:Int = code.mark();
			foreign(SUPPORT, 'add', [made, value(item)]);
			code.release(mark);
		}
		return fit(made, 'Dynamic', wish);
	}

	/** @return The class of the batch that a value is known to be of, or null. */
	function formOf(owner:Expr):Null<Form> {
		return owner.e.match(EIdent('this')) ? form : forms.get(pathOf(owner.t) ?? '');
	}

	/** @return Whether `load` and `store` reach a variable, which a class of the batch declares. */
	function isKept(owner:Expr, name:String):Bool {
		var type:Null<String> = typeNamed(owner);
		if (type != null)
			return forms.exists(type) && layout.of(type).values.exists(name) && forms.get(type).staticPlaces.exists(name);
		var held:Null<Form> = formOf(owner);
		return held != null && layout.fieldOf(held.plan, name) != null && held.placeOf(name) >= 0;
	}

	/** @return A register with an object as one of its class, which it has to be. */
	function typed(owner:Expr, held:Form, name:String):Int {
		return owner.e.match(EIdent('this')) ? code.self : guarded(value(owner), held, name);
	}

	/** @return An object as one of its class. When there is none, the error says that `name` was asked of nothing. */
	function guarded(reg:Int, held:Form, name:String):Int {
		var skip:Int = code.jump(OJNotNull, [reg]);
		foreign(SUPPORT, 'missing', [text(name)]);
		code.land([skip]);
		var made:Int = code.temp(held.type);
		code.op(OUnsafeCast, [made, reg]);
		return made;
	}

	/** @return What a variable holds that `isKept` knows. */
	function load(owner:Expr, name:String, wish:Int):Int {
		var type:Null<String> = typeNamed(owner);
		if (type != null) {
			var held:Form = forms.get(type);
			var made:Int = room(typeOf(held.plan.values.get(name)), wish);
			var cls:Int = code.temp(held.holder);
			code.op(OGetGlobal, [cls, held.global]);
			code.op(OField, [made, cls, held.staticPlaces.get(name)]);
			return made;
		}

		var held:Form = formOf(owner);
		var object:Int = typed(owner, held, name);
		var made:Int = room(typeOf(layout.fieldOf(held.plan, name)), wish);
		code.op(OField, [made, object, held.placeOf(name)]);
		return made;
	}

	/** Puts a value into a variable that `isKept` knows, and answers it. */
	function store(owner:Expr, name:String, given:Expr):Int {
		var type:Null<String> = typeNamed(owner);
		if (type != null) {
			var held:Form = forms.get(type);
			var v:Int = fitted(given, held.plan.values.get(name));
			var cls:Int = code.temp(held.holder);
			code.op(OGetGlobal, [cls, held.global]);
			code.op(OSetField, [cls, held.staticPlaces.get(name), v]);
			return v;
		}

		var held:Form = formOf(owner);
		var place:String = layout.fieldOf(held.plan, name);
		if (owner.e.match(EIdent('this'))) {
			var v:Int = fitted(given, place);
			code.op(OSetField, [code.self, held.placeOf(name), v]);
			return v;
		}

		var regs:Array<Int> = operands([owner, given], ['Dynamic', place]);
		code.op(OSetField, [guarded(regs[0], held, name), held.placeOf(name), regs[1]]);
		return regs[1];
	}

	/** @return What is read from a type or a value. */
	function field(owner:Expr, name:String, wish:Int):Int {
		if (isKept(owner, name))
			return load(owner, name, wish);

		var type:Null<String> = typeNamed(owner);
		if (type != null)
			return ofType(type, name, wish);
		return foreign(FIELDS, 'get', [fitted(owner, 'Dynamic'), text(name)], wish);
	}

	/** @return What is read from a type: a function or a constructor of a script, or a static of the host. */
	function ofType(type:String, name:String, wish:Int):Int {
		var held:Null<Plan> = layout.of(type);
		if (held != null) {
			if (held.constructs != null)
				return read(constant('@$type.$name', constructor(world.resolve(type), name)), wish);
			if (!held.functions.exists(name))
				throw refusal('$type has no static field $name');
			var own:Form = forms.get(type);
			var cls:Int = code.temp(own.holder);
			code.op(OGetGlobal, [cls, own.global]);
			var made:Int = room(object, wish);
			code.op(OField, [made, cls, own.staticPlaces.get(name)]);
			return made;
		}

		var native:HostType = nativeOf(type);
		if (native.type is hl.BaseType.Enum)
			return read(constant('@${native.name}.$name', constructor(native.type, name)), wish);
		if (hasStatic(native, 'get_' + name) && !hasStatic(native, name))
			return hosted(type, 'get_' + name, [], wish);
		if (hasStatic(native, 'get_' + name))
			return foreign(FIELDS, 'get', [typeValue(type), text(name)], wish);
		if (isFunction(native, name))
			return read(constant('@${native.name}.$name', Reflect.field(native.type, name)), wish);
		return foreign(FIELDS, 'stored', [typeValue(type), text(name)], wish);
	}

	/** @return A constructor of an enum: its value when it takes nothing, otherwise the function that makes one. */
	function constructor(type:Dynamic, name:String):Dynamic {
		for (made in TypeProxy.allEnums(type))
			if (TypeProxy.enumConstructor(made) == name)
				return made;
		if (TypeProxy.getEnumConstructs(type).indexOf(name) < 0)
			throw refusal('$name, which its enum does not have');
		return hxscript.runtime.Fields.maker(type, name);
	}

	/** @return Whether a class of the host has a static of that name. */
	function hasStatic(native:HostType, name:String):Bool {
		var names:Null<Map<String, Bool>> = statics.get(native.name);
		if (names == null) {
			names = native.type is Class ? [for (member in Type.getClassFields(native.type)) member => true] : [];
			statics.set(native.name, names);
		}
		return names.exists(name);
	}

	/** @return Whether a static of the host is a function nobody can give another value. */
	function isFunction(native:HostType, name:String):Bool {
		return hasStatic(native, name) && !TypeCollection.isCallable(native.name, name) && Reflect.isFunction(Reflect.field(native.type, name));
	}

	/** @return A type of the host, or what stands in for it. */
	function nativeOf(path:String):HostType {
		var known:Null<HostType> = natives.get(path);
		if (known != null)
			return known;

		var stand:Null<Dynamic> = Config.typeProxy.get(path);
		var name:String = stand == null ? path : Type.getClassName(stand) ?? path;
		if (missing.exists(name)) {
			var why:Null<String> = missing.get(name);
			throw refusal('uses $name, which is interpreted' + (why == null ? '' : ' ($why)'));
		}

		var type:Dynamic = stand;
		if (type == null)
			type = Type.resolveClass(name);
		if (type == null)
			type = Type.resolveEnum(name);
		if (type == null)
			type = TypeTools.resolve(name, world);
		if (type == null || TypeCollection.main.fromCompilePath(name) == null && TypeCollection.main.fromPath(name) == null)
			throw refusal('uses $name, which nothing at runtime answers to');
		var made:HostType = {name: name, type: type};
		natives.set(path, made);
		return made;
	}

	/** @return Arguments for a function of a script, with nothing for those that are left out. */
	function handed(args:Array<Expr>, machine:Machine, name:String):Array<Int> {
		if (args.length > machine.args.length)
			throw refusal('$name called with ${args.length} arguments, where it takes ${machine.args.length}');

		var places:Array<String> = [for (place in machine.args) place.charCodeAt(place.length - 1) == '?'.code ? place.substr(0, place.length - 1) : place];
		var regs:Array<Int> = operands(args, places);
		for (i => place in machine.args)
			if (i >= args.length)
				regs.push(blank(place));
			else if (place != places[i]) {
				var held:Int = code.temp(typeOf(places[i]));
				code.op(OMov, [held, regs[i]]);
				regs[i] = code.temp(typeOf(place));
				code.op(ORef, [regs[i], held]);
			}
		return regs;
	}

	/** Calls a function of the batch. */
	function run(findex:Int, args:Array<Int>, gives:String, wish:Int = -1):Int {
		var made:Int = room(typeOf(gives), wish);
		switch (args.length) {
			case 0: code.op(OCall0, [made, findex]);
			case 1: code.op(OCall1, [made, findex, args[0]]);
			case 2: code.op(OCall2, [made, findex, args[0], args[1]]);
			case 3: code.op(OCall3, [made, findex, args[0], args[1], args[2]]);
			case 4: code.op(OCall4, [made, findex, args[0], args[1], args[2], args[3]]);
			case _: code.op(OCallN, [made, findex].concat(args));
		}
		return made;
	}

	/** @return A call. */
	function call(callee:Expr, args:Array<Expr>, wish:Int):Int {
		switch (callee.e) {
			case EIdent('super'):
				return base(args);
			case EField({e: EIdent('super')}, name, _):
				return inherited(name, args, wish);
			case EField(owner, name, _):
				var type:Null<String> = typeNamed(owner);
				return type == null ? invoke(owner, name, args, wish) : shared(type, name, args, wish);
			case ECall({e: EField(asked, 'method', _)}, [owner, {e: EConst(CString(name))}]) if (typeNamed(asked) == HELPER):
				return invokeLoosely(owner, name, args, wish);
			case _:
				var regs:Array<Int> = operands([callee].concat(args), [for (_ in 0...args.length + 1) 'Dynamic']);
				return apply(regs.shift(), regs, wish);
		}
	}

	/** @return What a function gives that is a value. */
	function apply(callee:Int, args:Array<Int>, wish:Int):Int {
		return singly('call', [callee], args, wish);
	}

	/** Calls a function of `Support` that takes what is left one by one, or in a list when it is too much for that. */
	function singly(name:String, first:Array<Int>, args:Array<Int>, wish:Int):Int {
		if (args.length <= SINGLY)
			return foreign(SUPPORT, name + args.length, first.concat(args), wish);

		var all:Int = foreign(SUPPORT, 'list0', []);
		for (arg in args)
			foreign(SUPPORT, 'add', [all, arg]);
		return foreign(SUPPORT, name + 'All', first.concat([all]), wish);
	}

	/** @return Values in a list. */
	function together(args:Array<Expr>):Int {
		return list(args, -1);
	}

	/** @return A call of a static function or a constructor of an enum. */
	function shared(type:String, name:String, args:Array<Expr>, wish:Int):Int {
		var held:Null<Plan> = layout.of(type);
		if (held == null)
			return hosted(type, name, args, wish);
		if (held.constructs != null)
			return apply(ofType(type, name, -1), operands(args, [for (_ in args) 'Dynamic']), wish);

		var machine:Null<Machine> = held.functions.get(name);
		if (machine == null || machine.isDynamic) {
			var callee:Int = field({e: EIdent('@$type'), pos: at}, name, -1);
			return apply(callee, operands(args, [for (_ in args) 'Dynamic']), wish);
		}
		return run(forms.get(type).functions.get(name), handed(args, machine, name), machine.gives, wish);
	}

	/** @return A call of a method. */
	function invoke(owner:Expr, name:String, args:Array<Expr>, wish:Int):Int {
		if (isKept(owner, name)) {
			var callee:Int = load(owner, name, -1);
			return apply(callee, operands(args, [for (_ in args) 'Dynamic']), wish);
		}

		var held:Null<Form> = formOf(owner);
		var machine:Null<Machine> = held == null ? null : layout.calledAs(held.plan, name);
		if (machine == null)
			return invokeLoosely(owner, name, args, wish);

		if (owner.e.match(EIdent('this')))
			return invokeOn(code.self, held, name, machine, handed(args, machine, name), wish);
		var self:Int = value(owner);
		var given:Array<Int> = handed(args, machine, name);
		return invokeOn(guarded(self, held, name), held, name, machine, given, wish);
	}

	/** @return A call of a method that is looked up by its name. */
	function invokeLoosely(owner:Expr, name:String, args:Array<Expr>, wish:Int):Int {
		var regs:Array<Int> = operands([owner].concat(args), [for (_ in 0...args.length + 1) 'Dynamic']);
		var self:Int = regs.shift();
		var at:Int = number(Loader.hash(name));
		var reader:Int = number(Loader.hash('get_' + name));
		if (name == 'push' && regs.length == 1)
			return foreign(SUPPORT, 'push', [self, regs[0], at, reader], wish);
		return singly('invoke', [self, text(name), at, reader], regs, wish);
	}

	/** @return What a method gives that is called by its seat. */
	function invokeOn(self:Int, held:Form, name:String, machine:Machine, args:Array<Int>, wish:Int):Int {
		var seat:Int = held.seatOf(name);
		if (seat < 0)
			return run(held.declaring(name).methods.get(name), [self].concat(args), machine.gives, wish);
		var made:Int = room(typeOf(machine.gives), wish);
		code.op(OCallMethod, [made, seat, self].concat(args));
		return made;
	}

	/** @return A call of the constructor of the base class. */
	function base(args:Array<Expr>):Int {
		if (form.base != null) {
			var made:Null<Form> = form.base.constructing();
			if (made != null) {
				var machine:Machine = made.plan.functions.get('new');
				return run(made.functions.get('new'), [code.self].concat(handed(args, machine, 'super')), 'Void');
			}
		}

		var host:Null<String> = layout.hostOf(form.plan);
		if (host == null)
			throw refusal('super, where there is no base class');
		var all:Int = together(args);
		return foreign(SUPPORT, 'begin', [fit(code.self, 'Dynamic'), typeValue(host), all]);
	}

	/** @return A call of a method of the base class. */
	function inherited(name:String, args:Array<Expr>, wish:Int):Int {
		var above:Null<Form> = form.base == null ? null : form.base.declaring(name);
		if (above != null) {
			var machine:Machine = above.plan.methods.get(name);
			if (machine.isDynamic)
				throw refusal('super.$name, where $name is given another value');
			return run(above.methods.get(name), [code.self].concat(handed(args, machine, 'super.$name')), machine.gives, wish);
		}

		var host:Null<String> = layout.hostOf(form.plan);
		if (host != null)
			nativeOf(host);
		if (host == null || !layout.isHosted(form.plan, name))
			throw refusal('super.$name, which no base class has');
		if (Loader.fieldKind(layout.typeOf(host), name) >= 0)
			throw refusal('super.$name, where $name is given another value');
		var all:Int = together(args);
		return foreign(SUPPORT, 'inherited', [fit(code.self, 'Dynamic'), typeValue(host), text(name), all], wish);
	}

	/** @return A new object. */
	function construct(path:String, args:Array<Expr>, wish:Int):Int {
		var held:Null<Form> = forms.get(path);
		if (held == null) {
			var all:Int = together(args);
			within(path, 'new');
			return foreign(SUPPORT, 'make', [typeValue(path), all], wish);
		}

		var made:Null<Form> = held.constructing();
		if (made == null)
			throw refusal('new of $path, which has no constructor');
		var given:Array<Int> = handed(args, made.plan.functions.get('new'), 'new');
		var object:Int = code.temp(held.type);
		code.op(ONew, [object]);
		run(made.functions.get('new'), [object].concat(given), 'Void');
		return fit(object, 'Dynamic', wish);
	}

	/** @return A call of a static function of the host. */
	function hosted(type:String, name:String, args:Array<Expr>, wish:Int):Int {
		var native:HostType = nativeOf(type);
		var letters:Null<String> = TypeCollection.signature(native.name, name);
		if (letters != null && isFitting(args, letters)) {
			var given:Array<Int> = operands(args);
			within(type, name);
			return foreign(native.name, name, given, wish);
		}

		var callee:Int;
		if (native.type is hl.BaseType.Enum || isFunction(native, name) || hasStatic(native, name))
			callee = ofType(type, name, -1);
		else {
			var shim:Null<(Dynamic, Array<Dynamic>) -> Dynamic> = @:privateAccess Interp.resolveCallShim(native.type, name);
			if (shim == null)
				throw refusal('${native.name} has no static function $name');
			callee = read(constant('@${native.name}.$name', Reflect.makeVarArgs((given:Array<Dynamic>) -> shim(native.type, given))));
		}
		var given:Array<Int> = operands(args, [for (_ in args) 'Dynamic']);
		within(type, name);
		return apply(callee, given, wish);
	}

	/** @return Whether arguments are what a function of this library takes, which it does not look at. */
	static function isFitting(args:Array<Expr>, letters:String):Bool {
		if (args.length > letters.length - 1)
			return false;
		for (i => arg in args)
			switch (letters.charCodeAt(i + 1)) {
				case 'o'.code | 'O'.code | 'i'.code | 'f'.code | 'b'.code:
				case 's'.code | 'S'.code if (isText(arg) || arg.e.match(EIdent('null'))):
				case 'l'.code | 'L'.code if (arg.e.match(EArrayDecl(_) | EIdent('null'))):
				case _:
					return false;
			}
		return true;
	}

	/** Says which world asks, in front of a call whose answer depends on it. */
	function within(type:String, name:String):Void {
		var names:Null<Array<String>> = WORLDLY.get(type);
		if (names != null && names.contains(name))
			foreign(GLOBALS, 'enter', [number(Globals.reserve(form.plan.path, '@world'))]);
	}

	/** @return A call of a function of this library, whose arguments and result go the way they are declared. */
	function foreign(type:String, name:String, args:Array<Int>, wish:Int = -1):Int {
		var letters:Null<String> = TypeCollection.signature(type, name);
		if (letters == null)
			throw refusal('$type has no function $name');
		if (args.length > letters.length - 1)
			throw refusal('$type.$name called with ${args.length} arguments');

		var places:Array<String> = [for (i in 0...letters.length) placeOfLetter(letters.charCodeAt(i))];
		var gives:String = places.shift();
		var as:Int = module.typeId(TFun([for (place in places) typeOf(place)], typeOf(gives)));
		var given:Array<Int> = [for (i => place in places) i < args.length ? fit(args[i], place) : blank(place)];
		var callee:Int = code.temp(as);
		code.op(OGetGlobal, [callee, functionOf(type, name, as)]);
		var made:Int = room(typeOf(gives), wish);
		code.op(OCallClosure, [made, callee].concat(given));
		return made;
	}

	/** @return The place of a letter of a function's signature. */
	static function placeOfLetter(letter:Null<Int>):String {
		return switch (letter) {
			case 'v'.code: 'Void';
			case 'i'.code: 'Int';
			case 'f'.code: 'Float';
			case 'b'.code: 'Bool';
			case _: 'Dynamic';
		}
	}

	/**
	 * @param args The arguments of a function that is a value.
	 * @param work What it does.
	 * @param ret What it gives.
	 * @param wish The register it should end in, or -1.
	 * @return The function, which has the local variables it uses with it.
	 */
	function closure(args:Array<Argument>, work:Expr, ret:Null<CType>, wish:Int):Int {
		var machine:Machine = {args: [for (arg in args) Layout.placeOfArgument(arg)], gives: Layout.placeOf(ret), isDynamic: false};
		var uses:{names:Array<String>, isSelf:Bool} = captures(args, work);
		var types:Array<Int> = [for (name in uses.names) code.regs[code.homes.get(name).reg]];
		if (uses.isSelf)
			types.push(form.type);

		var outer:Code = code;
		var around:Array<String> = locals;
		var owed:Int = given;
		var held:Int = types.length == 0 ? -1 : packOf(types);
		var findex:Int = module.reserve();
		code = new Code(machine.gives);
		locals = [];
		given = -1;

		var pack:Int = held < 0 ? -1 : code.add(held);
		var regs:Array<Int> = [for (place in machine.args) code.add(typeOf(place))];
		for (i => name in uses.names) {
			var home:Home = outer.homes.get(name);
			var reg:Int = code.take(types[i]);
			code.op(OField, [reg, pack, i]);
			code.homes.set(name, {reg: reg, place: home.place, cell: home.cell});
		}
		if (uses.isSelf) {
			code.self = code.take(form.type);
			code.op(OField, [code.self, pack, types.length - 1]);
		}
		body(args, machine, regs, work);
		module.add({type: functionType(held, machine), findex: findex, regs: code.regs, ops: code.ops});

		code = outer;
		locals = around;
		given = owed;
		if (held < 0) {
			var made:Int = room(object, wish);
			code.op(OStaticClosure, [made, findex]);
			return made;
		}

		var packed:Int = code.temp(held);
		code.op(ONew, [packed]);
		for (i => name in uses.names)
			code.op(OSetField, [packed, i, code.homes.get(name).reg]);
		if (uses.isSelf)
			code.op(OSetField, [packed, types.length - 1, code.self]);
		var made:Int = room(object, wish);
		code.op(OInstanceClosure, [made, findex, packed]);
		return made;
	}

	/** @return The type of an object that has what a closure takes along. */
	function packOf(types:Array<Int>):Int {
		return module.typeId(TObj(module.stringId('hxscript.Pack' + types.join('_')), [
			for (i => type in types)
				{name: module.stringId('v$i'), type: type}
		], [], -1, 0));
	}

	/** @return The local variables of the code around it that a function uses, and whether it uses the object as well. */
	function captures(args:Array<Argument>, work:Expr):{names:Array<String>, isSelf:Bool} {
		var names:Array<String> = [];
		var isSelf:Bool = false;

		function scan(e:Expr, own:Map<String, Bool>):Void {
			switch (e.e) {
				case EIdent('this' | 'super'):
					isSelf = true;
				case EIdent(name):
					if (!own.exists(name) && code.homes.exists(name) && !names.contains(name))
						names.push(name);
				case EVar(name, _, _, _, _, _) | ETry(_, name, _, _, _):
					own.set(name, true);
				case EFunction(inner, does, _, _, _):
					var next:Map<String, Bool> = own.copy();
					for (arg in inner)
						next.set(arg.name, true);
					scan(does, next);
					return;
				case _:
			}
			ExprTools.iter(e, inner -> scan(inner, own));
		}

		scan(work, [for (arg in args) arg.name => true]);
		return {names: names, isSelf: isSelf};
	}

	/** @return What a name holds that the host has put into reach. */
	function bound(name:String, wish:Int):Int {
		var pin:Null<String> = pins.get(name);
		return foreign(GLOBALS, 'get' + (TYPED.contains(pin) ? pin : ''), [number(siteOf(name))], wish);
	}

	/** @return The number a name of the host has at runtime. */
	function siteOf(name:String):Int {
		if (scope == null)
			throw refusal('Unknown identifier: $name');

		var isNew:Bool = true;
		for (use in globalUses)
			if (use.module == unit && use.name == name)
				isNew = false;
		if (isNew)
			globalUses.push({module: unit, name: name, spelling: TYPED.contains(pins.get(name)) ? pins.get(name) : 'Dynamic'});
		return Globals.reserve(form.plan.path, name);
	}
}
#end
