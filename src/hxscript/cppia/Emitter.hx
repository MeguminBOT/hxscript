package hxscript.cppia;

#if hxscript_cppia
import haxe.io.Bytes;
import hxscript.compile.Built;
import hxscript.compile.GlobalUse;
import hxscript.compile.Result.Placed;
import hxscript.compile.Step;
import hxscript.compile.Unsupported;
import hxscript.compile.Layout.Machine;
import hxscript.compile.Layout.Plan;
import hxscript.compile.Layout.pathOf;
import hxscript.compile.Layout.typeNamed;
import hxscript.cppia.Node.Gives;
import hxscript.cppia.Node.Part;
import hxscript.runtime.Globals;
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.types.TypeCollection;

/** Where a local variable of a script is kept. */
typedef Slot = {
	/** Its number. */
	var id:Int;

	/** The place of its value, as `Layout` writes it. */
	var place:String;

	/** Whether it is a list of one element, which a closure and the code around it share. */
	var isCell:Bool;
}

/**
 * Writes what `compile.Lower` makes of a module as cppia bytecode.
 *
 * It reads the few forms that pass writes and refuses everything else. An expression's own type is only taken for true
 * where the pass has written one; everywhere else a value is an object and is handled as cppia handles one.
 */
class Emitter {
	/** The class compiled code asks for everything an instruction cannot answer. */
	static inline var HELPER:String = 'hxscript.runtime.Compiled';

	/** The class that reads and writes fields by their names. */
	static inline var FIELDS:String = 'hxscript.runtime.Fields';

	/** The functions that look a type up by its name, which depends on the world that asks. */
	static final WORLDLY:Map<String, Array<String>> = [
		'Type' => ['resolveClass', 'resolveEnum'],
		'haxe.rtti.Meta' => ['getType', 'getStatics', 'getFields'],
		'haxe.Unserializer' => ['run', 'new'],
		'Reflect' => ['hasField', 'fields'],
		HELPER => ['kept', 'failed', 'received', 'begun', 'make', 'constant']
	];

	/** The class that holds copies of names the host has put into reach. */
	static inline var COPIES:String = 'hxscript.runtime.GlobalSlots';

	/** A method to keep a readable copy of, as `Class.method`. */
	public var echoTarget:Null<String> = null;

	/** What `echoTarget` became. */
	public var echoed(default, null):Null<String> = null;

	/** The names of the host each module reads. */
	public var globalUses(default, null):Array<GlobalUse> = [];

	/** What is being written. */
	var w:Writer = new Writer();

	/** What the types of the batch look like. */
	var layout:Layout;

	/** Script types that are compiled already or stay interpreted, which this batch cannot name, with the reason where one is known. */
	var missing:Map<String, Null<String>>;

	/** The types the host has promised for names it puts into reach. */
	var pins:Map<String, String>;

	/** The types a name of the host may be read as, in the order of what copies its value. */
	static final TYPED:Array<String> = ['Int', 'Float', 'Bool', 'String'];

	/** The name each type of the host has for the loader, by its path. */
	var natives:Map<String, String> = [];

	/** The static fields each class of the host has, by the name the loader has for it. */
	var statics:Map<String, Map<String, Bool>> = [];

	/** How many types were written. */
	var count:Int = 0;

	/** The number of the next local variable. */
	var nextId:Int = 1;

	/** What the module being written is called. */
	var module:String = '';

	/** The names the host has put into the module's reach, or null. */
	var scope:Null<Interp> = null;

	/** The type being written. */
	var plan:Null<Plan> = null;

	/** The first values of the static variables, each with the place it has among them, where it is stored and what `compile.Step` calls it. */
	var firsts:Array<{rank:Int, at:Int, node:Node, path:String, name:String}> = [];

	/** Whether the bytecode gives them itself as it is loaded, rather than having a function for each. */
	public var isApart:Bool = true;

	/** Those functions. */
	public var steps(default, null):Array<Placed> = [];

	/** What a world is told that waits for these classes, before anything else runs, or null when none does. */
	public var awaited:Null<Int> = null;

	/** How many classes were made that hand out first values. */
	static var starters:Int = 0;

	/** Whether the first value of a static variable is being written, which is worked out while the module is loaded. */
	var isBooting:Bool = false;

	/** The place of the result of the function being written. */
	var gives:String = 'Void';

	/** The local variables in reach. */
	var slots:Map<String, Slot> = [];

	/** The local variables that are given a value while a closure has them. */
	var cells:Map<String, Bool> = [];

	/** The local variables that are given a value after they were made. */
	var changed:Map<String, Bool> = [];

	/** Where the expression being written stands. */
	var at:Null<Position> = null;

	/**
	 * @param layout What the types of the batch look like.
	 * @param missing The paths of script types that are not in the batch, with the reason where one is known.
	 * @param pins What the host has promised for names it puts into reach, each `name` or `name:Type`.
	 */
	public function new(layout:Layout, missing:Map<String, Null<String>>, pins:Array<String>) {
		this.layout = layout;
		this.missing = missing;
		this.pins = [for (entry in pins) entry.split(':')[0] => entry.split(':')[1] ?? 'Dynamic'];
	}

	/** @return Every text and type written, to tell which module a complaint of the loader is about. */
	public function mentions():Array<String> {
		start();
		return w.names();
	}

	/**
	 * Writes a class with a function for each first value of a static variable. In bytecode a host loads by itself it has
	 * variables in their place, whose own first values give all the others theirs while it is loaded, in the order Haxe
	 * has for them. The loader itself would do it class by class.
	 */
	function start():Void {
		firsts.sort((a, b) -> a.rank == b.rank ? a.at - b.at : a.rank - b.rank);
		if (awaited != null)
			firsts.unshift({rank: -1, at: -1, node: helper('arrive', [new Node('i', 0, GInt, [PNumber(awaited)])], 0), path: '', name: ''});
		if (firsts.length == 0)
			return;

		var holder:String = 'hxscript.compiled.Start' + starters++;
		w.newline();
		w.token('CLASS');
		w.type(holder);
		w.noBase();
		w.int(0);
		w.int(firsts.length);
		w.newline();
		for (i => first in firsts) {
			if (isApart) {
				w.token('VAR');
				w.bool(true);
				w.token('N');
				w.token('N');
				w.bool(false);
				w.str('first' + i);
				w.type('');
				w.int(1);
				new Node('BLOCK', 0, GObject, [PNumber(2), PNode(first.node), PNode(new Node('NULL', 0, GObject))]).write(w);
			} else {
				steps.push({path: first.path, name: first.name, holder: holder, fn: 'first' + i});
				w.token('FUNCTION');
				w.bool(true);
				w.bool(false);
				w.str('first' + i);
				w.type('Void');
				w.int(0);
				new Node('FUN', 0, GObject, [PType('Void'), PNumber(0), PNode(new Node('BLOCK', 0, GNothing, [PNumber(1), PNode(first.node)]))]).write(w);
			}
			w.newline();
		}
		count++;
		firsts = [];
	}

	/** @return The finished bytecode. */
	public function finish():Bytes {
		start();
		w.token('NOMAIN');
		w.newline();
		w.token('RESOURCES');
		w.int(0);
		w.newline();
		return w.finish(count);
	}

	/**
	 * Writes the types of a module.
	 *
	 * @param decls Its declarations, as `compile.Lower` leaves them.
	 * @param name What the module is called.
	 * @param scope The interpreter that knows the names the host has put into its reach, or null.
	 */
	public function emit(decls:Array<ModuleDecl>, name:String, scope:Null<Interp>):Void {
		this.module = name;
		this.scope = scope;

		var pack:String = '';
		for (decl in decls) {
			at = decl.pos;
			switch (decl.d) {
				case DPackage(path):
					pack = path.length == 0 ? '' : path.join('.') + '.';
				case DClass(c):
					classOf(c, pack + c.name, false);
				case DInterface(c):
					classOf(c, pack + c.name, true);
				case DEnum(e):
					enumOf(e, pack + e.name);
				case _:
					throw refusal('a declaration that is not made ready');
			}
		}
	}

	function refusal(reason:String):Unsupported {
		return new Unsupported(reason, at);
	}

	/** Writes an enum. */
	function enumOf(e:EnumDecl, path:String):Void {
		var constructs:Map<String, Array<String>> = layout.of(path).constructs;
		w.newline();
		w.token('ENUM');
		w.type(Built.loadedAs(path));
		w.int(e.names.length);
		for (name in e.names) {
			var args:Array<Argument> = e.constructs.get(name).arguments ?? [];
			w.str(name);
			w.int(args.length);
			for (i => place in constructs.get(name)) {
				w.str(args[i].name);
				w.type(place);
			}
		}
		w.bool(false);
		w.newline();
		count++;
	}

	/** Writes a class or an interface. */
	function classOf(c:ClassDecl, path:String, isInterface:Bool):Void {
		plan = layout.of(path);
		w.newline();
		w.token(isInterface ? 'INTERFACE' : 'CLASS');
		w.type(Built.loadedAs(path));
		if (plan.above == null)
			w.noBase();
		else
			w.type(used(plan.above));
		w.int(plan.interfaces.length);
		for (one in plan.interfaces)
			w.type(used(one));

		w.int(c.fields.length);
		w.newline();
		for (field in c.fields) {
			switch (field.kind) {
				case KFunction(fn): method(field, fn, isInterface);
				case KVar(v): variable(field, v);
			}
			w.newline();
		}
		count++;
	}

	/** Writes a method, a static function or a constructor. */
	function method(field:FieldDecl, fn:FunctionDecl, isInterface:Bool):Void {
		var isShared:Bool = field.name == 'new' || field.access.contains(AStatic);
		var machine:Machine = (isShared ? plan.functions : plan.methods).get(field.name);
		if (!isShared && !isInterface)
			checkOverride(field, fn);

		var isEchoed:Bool = echoTarget != null && echoTarget == plan.path + '.' + field.name;
		if (isEchoed)
			w.echo = new StringBuf();

		isBooting = false;
		w.token('FUNCTION');
		w.bool(isShared);
		w.bool(machine.isDynamic);
		w.str(field.name);
		w.type(resultOf(machine));
		w.int(fn.args.length);
		for (i => arg in fn.args) {
			w.str(arg.name);
			w.bool(arg.opt == true || arg.value != null);
			w.type(machine.args[i]);
		}

		if (!isInterface) {
			settle(fn.args, fn.expr);
			slots = [];
			closure(fn.args, machine, fn.expr, lineOf(fn.expr)).write(w);
		}

		if (isEchoed) {
			echoed = w.echo.toString();
			w.echo = null;
		}
	}

	/** Refuses a method that the host could not call the way it calls its own. */
	function checkOverride(field:FieldDecl, fn:FunctionDecl):Void {
		if (!layout.isHosted(plan, field.name))
			return;
		if (field.access.contains(ADynamic))
			throw refusal('${field.name} of the host as a function that can be given another value');
		var letters:Null<String> = layout.lettersOf(plan, field.name);
		if (letters == null && (fn.ret == null || Lambda.exists(fn.args, arg -> arg.t == null)))
			throw refusal('${field.name} without the types its class of the host gives it');
		if (letters != null && fn.args.length > letters.length - 1)
			throw refusal('${field.name} with more arguments than the host hands over');
		if (letters != null)
			for (i => arg in fn.args)
				if (arg.opt != true && arg.value == null && letters.charCodeAt(i + 1) < 'a'.code)
					throw refusal('${field.name} without ${arg.name}, which the host may leave out');
	}

	/** Writes a variable of a class. A shared number is made 0 here: of eight bytes hxcpp only clears the first four. */
	function variable(field:FieldDecl, v:VarDecl):Void {
		var isShared:Bool = field.access.contains(AStatic);
		var place:String = (isShared ? plan.values : plan.fields).get(field.name);
		var isCleared:Bool = !isShared || place != 'Float' || !isStored(field, v);
		w.token('VAR');
		w.bool(isShared);
		w.token(accessOf(v.get));
		w.token(accessOf(v.set));
		w.bool(!isStored(field, v));
		w.str(field.name);
		w.type(place);
		w.int(isCleared ? 0 : 1);
		if (!isShared)
			return;

		if (!isCleared)
			blank(place, 0).write(w);
		if (v.kept != null)
			step(field, v.kept, place, field.name + Step.KEPT, v.rank);
		if (v.expr != null)
			step(field, v.expr, place, field.name, v.rank);
	}

	/** Notes what gives a static variable a value. */
	function step(field:FieldDecl, what:Expr, place:String, name:String, rank:Null<Int>):Void {
		isBooting = true;
		settle([], what);
		slots = [];
		var line:Int = lineOf(what);
		var into:Node = new Node('FSTATIC', line, givenBy(place), [PType(Built.loadedAs(plan.path)), PText(field.name)]);
		firsts.push({rank: rank ?? -1, at: firsts.length, node: set(into, place, value(what), line), path: plan.path, name: name});
		isBooting = false;
	}

	/** @return How a property is reached by its name: as it is, through its function, or never. */
	function accessOf(mode:Null<String>):String {
		return switch (mode) {
			case null | 'default' | 'null': 'N';
			case 'get' | 'set' | 'dynamic': 'V';
			case _: 'n';
		}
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

	/** @return The type of a function's result for the loader, which has none that keeps a condition one everywhere. */
	static function resultOf(machine:Machine):String {
		return switch (machine.gives) {
			case 'Bool': 'Dynamic';
			case Layout.FLAG: 'Bool';
			case place: place;
		}
	}

	/** Finds the local variables of a function that a closure shares with the code around it. */
	function settle(args:Array<Argument>, body:Expr):Void {
		var homes:Map<String, Int> = [for (arg in args) arg.name => 0];
		var captured:Map<String, Bool> = [];
		cells = [];
		changed = [];

		function scan(e:Expr, depth:Int):Void {
			switch (e.e) {
				case EIdent(name):
					if (homes.exists(name) && homes.get(name) < depth)
						captured.set(name, true);
				case EBinop('=', {e: EIdent(name)}, _):
					changed.set(name, true);
				case EVar(name, _, _, _, _, _):
					homes.set(name, depth);
				case EFunction(own, _, _, _, _):
					for (arg in own)
						homes.set(arg.name, depth + 1);
				case ETry(_, name, _, _, _):
					homes.set(name, depth);
				case _:
			}
			var below:Int = e.e.match(EFunction(_, _, _, _, _)) ? depth + 1 : depth;
			ExprTools.iter(e, inner -> scan(inner, below));
		}

		scan(body, 0);
		for (name in captured.keys())
			if (changed.exists(name))
				cells.set(name, true);
	}

	/**
	 * @param args The arguments of a function.
	 * @param machine Where they and the result are kept.
	 * @param body What it does.
	 * @param line Its line.
	 * @return The function as a value.
	 */
	function closure(args:Array<Argument>, machine:Machine, body:Expr, line:Int):Node {
		var held:String = gives;
		var hidden:Map<String, Null<Slot>> = [for (arg in args) arg.name => slots.get(arg.name)];
		gives = machine.gives;

		var parts:Array<Part> = [PType(resultOf(machine)), PNumber(args.length)];
		var work:Array<Node> = [];
		for (i => arg in args) {
			var slot:Slot = {id: nextId++, place: machine.args[i], isCell: false};
			slots.set(arg.name, slot);
			parts.push(PText(arg.name));
			parts.push(PNumber(slot.id));
			parts.push(PNumber(0));
			parts.push(PType(slot.place));
			parts.push(PNumber(0));

			var own:String = Layout.placeOfArgument(arg);
			var isCell:Bool = cells.exists(arg.name);
			if (isCell || slot.place != 'Dynamic' && slot.place != own && changed.exists(arg.name))
				work.push(declare(arg.name, own, isCell, read(slot, line), line));
		}

		for (e in listOf(body))
			work.push(statement(e));
		if (machine.gives != 'Void' && !isOver(body))
			work.push(new Node('RETVAL', line, GNothing, [PType(''), PNode(new Node('NULL', line, GObject))]));

		parts.push(PNode(work.length == 1 ? work[0] : block(work, line)));
		gives = held;
		for (name => slot in hidden)
			if (slot == null)
				slots.remove(name);
			else
				slots.set(name, slot);
		return new Node('FUN', line, GObject, parts);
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

	static inline function lineOf(e:Expr):Int {
		return e.pos == null ? 0 : e.pos.line;
	}

	static function block(list:Array<Node>, line:Int):Node {
		var parts:Array<Part> = [PNumber(list.length)];
		for (node in list)
			parts.push(PNode(node));
		return new Node('BLOCK', line, GNothing, parts);
	}

	/**
	 * Makes a local variable.
	 *
	 * @param name Its name.
	 * @param place The place of its value.
	 * @param isCell Whether a closure shares it.
	 * @param first Its first value, or null.
	 * @param line Its line.
	 */
	function declare(name:String, place:String, isCell:Bool, first:Null<Node>, line:Int):Node {
		var slot:Slot = {id: nextId++, place: place, isCell: isCell};
		slots.set(name, slot);

		var given:Null<Node> = first == null ? null : fitted(first, place);
		if (isCell)
			given = new Node('ADEF', line, GObject, [PType(cellOf(place)), PNumber(1), PNode(given ?? blank(place, line))]);

		var parts:Array<Part> = [
			PNumber(1),
			PWord(given == null ? 'VARDECL' : 'VARDECLI'),
			PText(name),
			PNumber(slot.id),
			PNumber(0),
			PType(isCell ? 'Dynamic' : place)
		];
		if (given != null) {
			parts.push(PType(''));
			parts.push(PNode(given));
		}
		return new Node('TVARS', line, GNothing, parts);
	}

	/** @return The list that keeps one value of a place the way it is. */
	static inline function cellOf(place:String):String {
		return Layout.listHolding(place) ?? 'Array.Object';
	}

	/** @return What stands in a place before anything is put there. */
	static function blank(place:String, line:Int):Node {
		return switch (place) {
			case 'Int': new Node('i', line, GInt, [PNumber(0)]);
			case 'Float': new Node('f', line, GFloat, [PText('0')]);
			case 'Bool': new Node('false', line, GBool);
			case _: new Node('NULL', line, GObject);
		}
	}

	/** @return What cppia takes a value from a place for. */
	static function givenBy(place:String):Gives {
		return switch (place) {
			case 'Int': GInt;
			case 'Float': GFloat;
			case 'Bool' | Layout.FLAG: GFlag;
			case 'String': GText;
			case _: GObject;
		}
	}

	/** @return What a local variable holds, which is also the place an assignment writes to. */
	static function read(slot:Slot, line:Int):Node {
		if (!slot.isCell)
			return new Node('VAR', line, givenBy(slot.place), [PNumber(slot.id)]);
		return new Node('ARRAYI', line, givenBy(slot.place), [
			PType(cellOf(slot.place)),
			PNode(new Node('VAR', line, GObject, [PNumber(slot.id)])),
			PNode(new Node('i', line, GInt, [PNumber(0)]))
		]);
	}

	/** @return A value as an object, with a condition staying one. */
	static function boxed(node:Node):Node {
		return node.gives == GFlag ? new Node('CASTBOOL', node.line, GBool, [PNode(node)]) : node;
	}

	/** @return A value the way it is put into a place. */
	static function fitted(node:Node, place:String):Node {
		return switch (place) {
			case 'Int' | 'Float' | 'Bool' | 'String' | Layout.FLAG: node;
			case _: boxed(node);
		}
	}

	/** @return A value known to be a whole number as one for an operator. */
	static function whole(node:Node):Node {
		return node.gives == GInt ? node : new Node('CASTINT', node.line, GInt, [PNode(node)]);
	}

	/** @return A value known to be a number as a broken one for an operator. */
	static function broken(node:Node):Node {
		return node.gives == GFloat ? node : new Node('*', node.line, GFloat, [PNode(node), PNode(new Node('f', node.line, GFloat, [PText('1')]))]);
	}

	/** @return The place a value is known to belong to, `Dynamic` when nothing is known. */
	static inline function known(e:Expr):String {
		return Layout.placeOf(e.t);
	}

	/** @return An operand the way what is known about it makes an operator treat it. */
	function operand(e:Expr):Node {
		var node:Node = value(e);
		return switch (known(e)) {
			case 'Int': whole(node);
			case 'Float': broken(node);
			case _: node;
		}
	}

	/** @return A statement. */
	function statement(e:Expr):Node {
		at = e.pos ?? at;
		var line:Int = lineOf(e);
		return switch (e.e) {
			case EBlock(list):
				block([for (one in list) statement(one)], line);

			case EVar(name, t, first, null, null, _):
				var given:Null<Node> = first == null ? null : value(first);
				declare(name, Layout.placeOf(t), cells.exists(name), given, line);

			case EIf(test, yes, null):
				new Node('IF', line, GNothing, [PNode(value(test)), PNode(statement(yes))]);

			case EIf(test, yes, no):
				new Node('IFELSE', line, GNothing, [PNode(value(test)), PNode(statement(yes)), PNode(statement(no))]);

			case EWhile(test, body):
				new Node('WHILE', line, GNothing, [PNumber(1), PNode(value(test)), PNode(statement(body))]);

			case EDoWhile(test, body) if (continues(body)):
				again(test, body, line);

			case EDoWhile(test, body):
				new Node('WHILE', line, GNothing, [PNumber(0), PNode(value(test)), PNode(statement(body))]);

			case EBreak:
				new Node('BREAK', line, GNothing);

			case EContinue:
				new Node('CONTINUE', line, GNothing);

			case EReturn(null):
				gives == 'Void' ? new Node('RETURN', line, GNothing) : new Node('RETVAL', line, GNothing, [PType(''), PNode(new Node('NULL', line, GObject))]);

			case EReturn(v):
				var given:Node = value(v);
				if (gives == 'Bool' || gives == Layout.FLAG)
					given = given.gives == GBool ? given : new Node('CASTBOOL', line, GBool, [PNode(given)]);
				new Node('RETVAL', line, GNothing, [PType(''), PNode(fitted(given, gives))]);

			case EThrow(v):
				new Node('THROW', line, GNothing, [PNode(boxed(value(v)))]);

			case ETry(body, name, _, handler, null):
				var tried:Node = statement(body);
				var hidden:Null<Slot> = slots.get(name);
				var slot:Slot = {id: nextId++, place: 'Dynamic', isCell: false};
				slots.set(name, slot);
				var caught:Node = statement(handler);
				if (hidden == null)
					slots.remove(name);
				else
					slots.set(name, hidden);
				new Node('TRY', line, GNothing, [
					PNumber(1),
					PNode(tried),
					PText(name),
					PNumber(slot.id),
					PNumber(0),
					PType(''),
					PNode(caught)
				]);

			case ESwitch(v, cases, other):
				choice(v, cases, other, line);

			case _:
				unused(value(e));
		}
	}

	/**
	 * What a statement leaves of a value. cppia's JIT looks for a place to put a sum with a broken number in even where
	 * nobody takes it, and fails as there is none, so the two sides stand alone.
	 *
	 * @param node The value.
	 */
	static function unused(node:Node):Node {
		return switch (node) {
			case {token: '+', gives: GFloat, parts: [PNode(left), PNode(right)]}:
				block([unused(left), unused(right)], node.line);
			case {token: 'IFELSE', parts: [PNode(test), PNode(yes), PNode(no)]}:
				new Node('IFELSE', node.line, GNothing, [PNode(test), PNode(unused(yes)), PNode(unused(no))]);
			case _:
				node;
		}
	}

	/** @return Whether what a loop repeats goes on with the next round somewhere. */
	static function continues(body:Expr):Bool {
		var found:Bool = false;
		function scan(e:Expr):Void {
			switch (e.e) {
				case EContinue:
					found = true;
				case EWhile(_, _) | EDoWhile(_, _) | EFunction(_, _, _, _, _):
				case _:
					ExprTools.iter(e, scan);
			}
		}
		scan(body);
		return found;
	}

	/**
	 * A loop that asks at its end and goes on with the next round somewhere in between. It asks at its start and leaves
	 * that out the first time: cppia's JIT goes on without asking at all.
	 *
	 * @param test What it asks.
	 * @param body What it repeats.
	 * @param line Its line.
	 */
	function again(test:Expr, body:Expr, line:Int):Node {
		var name:String = 'first@$nextId';
		var made:Node = declare(name, 'Bool', false, new Node('true', line, GBool), line);
		var asked:Node = new Node('||', line, GBool, [PNode(value({e: EIdent(name), pos: test.pos})), PNode(value(test))]);
		var done:Node = statement({e: EBinop('=', {e: EIdent(name), pos: test.pos}, {e: EIdent('false'), pos: test.pos}), pos: test.pos});
		var repeated:Node = block([done, statement(body)], line);
		return block([made, new Node('WHILE', line, GNothing, [PNumber(1), PNode(asked), PNode(repeated)])], line);
	}

	/** @return A choice between constants. */
	function choice(v:Expr, cases:Array<{values:Array<Expr>, expr:Expr, ?guard:Expr}>, other:Null<Expr>, line:Int):Node {
		var parts:Array<Part> = [PNumber(cases.length), PNumber(other == null ? 0 : 1), PNode(operand(v))];
		for (one in cases) {
			if (one.guard != null)
				throw refusal('a condition behind a pattern');
			parts.push(PNumber(one.values.length));
			for (constant in one.values)
				parts.push(PNode(value(constant)));
			parts.push(PNode(statement(one.expr)));
		}
		if (other != null)
			parts.push(PNode(statement(other)));
		return new Node('SWITCH', line, GNothing, parts);
	}

	/** @return A value. */
	function value(e:Expr):Node {
		at = e.pos ?? at;
		var line:Int = lineOf(e);
		return switch (e.e) {
			case EConst(CInt(v)):
				new Node('i', line, GInt, [PNumber(v)]);

			case EConst(CFloat(v)):
				number(v, line);

			case EConst(CString(v, _)):
				text(v, line);

			case EConst(CReg(pattern, flags)):
				new Node('NEW', line, GObject, [PType('EReg'), PNumber(2), PNode(text(pattern, line)), PNode(text(flags ?? '', line))]);

			case EIdent('null'):
				new Node('NULL', line, GObject);

			case EIdent(name = 'true' | 'false'):
				new Node(name, line, GBool);

			case EIdent('this'):
				new Node('THIS', line, GObject);

			case EIdent(name):
				named(e, name, line);

			case EParent(inner):
				value(inner);

			case EBinop('=', target, given):
				assign(target, given, line);

			case EBinop(op, a, b):
				binary(op, e, a, b, line);

			case EUnop('!', _, inner):
				new Node('!', line, GBool, [PNode(value(inner))]);

			case EUnop('-', _, inner):
				var node:Node = operand(inner);
				new Node('NEG', line, node.gives == GInt ? GInt : GFloat, [PNode(node)]);

			case EUnop('~', _, inner):
				new Node('~', line, GInt, [PNode(value(inner))]);

			case ETernary(test, yes, no):
				either(value(test), value(yes), value(no), line);

			case EArray(owner, index):
				element(owner, index, line);

			case EArrayDecl(items):
				list(e, items, line);

			case EObject(fields):
				var parts:Array<Part> = [PNumber(fields.length)];
				for (field in fields)
					parts.push(PText(field.name));
				for (field in fields)
					parts.push(PNode(boxed(value(field.e))));
				new Node('OBJDEF', line, GObject, parts);

			case ENew(name, args):
				construct(name.substr(1), args, line);

			case EFunction(args, body, _, ret, _):
				closure(args, {args: [for (arg in args) Layout.placeOfArgument(arg)], gives: Layout.placeOf(ret), isDynamic: false}, body, line);

			case ECall(callee, args):
				call(callee, args, line);

			case EField(owner, name, _):
				field(owner, name, line);

			case ECheckType(inner, t):
				converted(inner, t, line);

			case EMeta(':bypassAccessor', _, {e: EField(owner, name, _)}):
				stored(owner, name, line) ?? foreign(FIELDS, 'stored', [value(owner), text(name, line)], line);

			case _:
				throw refusal('an expression that is not made ready (${e.e.getName()})');
		}
	}

	static inline function text(v:String, line:Int):Node {
		return new Node('s', line, GText, [PText(v)]);
	}

	/** @return A number written out so that reading it gives the same one, which takes two where the text of one is cut short. */
	static function number(v:Float, line:Int):Node {
		var written:String = Std.string(v);
		var back:Float = Std.parseFloat(written);
		var node:Node = new Node('f', line, GFloat, [PText(written)]);
		if (back == v || !Math.isFinite(v))
			return node;
		return new Node('+', line, GFloat, [PNode(node), PNode(new Node('f', line, GFloat, [PText(Std.string(v - back))]))]);
	}

	/** @return What a name stands for: a local variable, a type or something of the host. */
	function named(e:Expr, name:String, line:Int):Node {
		var type:Null<String> = typeNamed(e);
		if (type != null)
			return new Node('CLASSOF', line, GObject, [PType(used(type))]);

		var slot:Null<Slot> = slots.get(name);
		return slot == null ? bound(name, line) : read(slot, line);
	}

	/** @return One of two values, as an object unless both are the same to cppia. */
	static function either(test:Node, yes:Node, no:Node, line:Int):Node {
		var isFlag:Bool = (yes.gives == GFlag || yes.gives == GBool) && (no.gives == GFlag || no.gives == GBool);
		var gives:Gives = yes.gives == no.gives ? yes.gives : isFlag ? GFlag : GObject;
		if (gives == GJoined)
			gives = GObject;
		if (gives == GObject) {
			yes = boxed(yes);
			no = boxed(no);
		}
		return new Node('IFELSE', line, gives, [PNode(test), PNode(yes), PNode(no)]);
	}

	/** @return What an operator with two sides answers. */
	function binary(op:String, e:Expr, a:Expr, b:Expr, line:Int):Node {
		switch (op) {
			case '&&' | '||':
				return new Node(op, line, GBool, [PNode(value(a)), PNode(value(b))]);

			case '==' | '!=' if (b.e.match(EIdent('null'))):
				return new Node(op == '==' ? 'ISNULL' : 'NOTNULL', line, GBool, [PNode(boxed(value(a)))]);

			case '&' | '|' | '^' | '<<' | '>>' | '>>>':
				return new Node(op, line, GInt, [PNode(value(a)), PNode(value(b))]);

			case '+' if (known(e) == 'String'):
				var left:Node = boxed(value(a));
				var right:Node = boxed(value(b));
				if (!isText(left) && !isText(right))
					left = new Node('+', line, GJoined, [PNode(text('', line)), PNode(left)]);
				return new Node('+', line, GJoined, [PNode(left), PNode(right)]);

			case '+' | '-' | '*' | '/' | '%':
				return arithmetic(op, e, operand(a), operand(b), line);

			case '==' | '!=':
				var left:Node = operand(a);
				var right:Node = operand(b);
				if (left.gives == GObject || right.gives == GObject) {
					left = boxed(left);
					right = boxed(right);
				}
				return new Node(op, line, GBool, [PNode(left), PNode(right)]);

			case '<' | '<=' | '>' | '>=':
				var left:Node = operand(a);
				var right:Node = operand(b);
				if (known(a) == 'String' && known(b) == 'String' && left.gives != GText && right.gives != GText)
					return helper(op == '<' ? 'less' : op == '<=' ? 'atMost' : op == '>' ? 'more' : 'atLeast', [left, right], line);
				return new Node(op, line, GBool, [PNode(left), PNode(right)]);

			case _:
				throw refusal('the operator $op');
		}
	}

	static inline function isText(node:Node):Bool {
		return node.gives == GText || node.gives == GJoined;
	}

	/** @return What a sum, a difference and so on of two numbers is. */
	function arithmetic(op:String, e:Expr, left:Node, right:Node, line:Int):Node {
		var isWhole:Bool = left.gives == GInt && right.gives == GInt;
		switch (op) {
			case '/':
				return new Node(op, line, GFloat, [PNode(left), PNode(right)]);

			case '%':
				var rest:Node = new Node(op, line, GFloat, [PNode(left), PNode(right)]);
				return isWhole && known(e) != 'Float' ? whole(rest) : rest;

			case '+' if (left.gives == GObject || right.gives == GObject):
				return new Node(op, line, GObject, [PNode(boxed(left)), PNode(boxed(right))]);

			case _:
				if (isWhole && known(e) == 'Float')
					left = broken(left);
				return new Node(op, line, left.gives == GInt && right.gives == GInt ? GInt : GFloat, [PNode(left), PNode(right)]);
		}
	}

	/** @return A value put into a place, which answers what the place holds then. */
	function assign(target:Expr, given:Expr, line:Int):Node {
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
				var slot:Null<Slot> = slots.get(name);
				if (slot == null)
					return written(name, value(given), line);
				return set(read(slot, line), slot.place, value(given), line);

			case EArray(owner, index):
				var into:Node = element(owner, index, line);
				return set(into, placeIn(owner), value(given), line);

			case EField(owner, name, _):
				var into:Null<Node> = stored(owner, name, line);
				if (into != null)
					return set(into, storedAs(owner, name), value(given), line);

				var type:Null<String> = typeNamed(owner);
				if (type != null && layout.of(type) == null && !isDirect) {
					var native:String = used(type);
					if (!hasStatic(native, name) && hasStatic(native, 'set_' + name))
						return hosted(type, 'set_' + name, [boxed(value(given))], line);
					return helper('assign', [new Node('CLASSOF', line, GObject, [PType(native)]), text(name, line), value(given)], line);
				}

				var put:Array<Node> = [boxed(value(owner)), text(name, line), value(given)];
				return isDirect ? foreign(FIELDS, 'store', put, line) : helper('assign', put, line);

			case _:
				throw refusal('a value put into something that is no place');
		}
	}

	static inline function set(into:Node, place:String, given:Node, line:Int):Node {
		return new Node('SET', line, into.gives, [PNode(into), PNode(fitted(given, place))]);
	}

	/** @return The place of the elements of a list. */
	static function placeIn(owner:Expr):String {
		return switch (Layout.listOf(owner.t)) {
			case 'Array.int': 'Int';
			case 'Array.Float': 'Float';
			case 'Array.bool': 'Bool';
			case 'Array.String': 'String';
			case _: 'Dynamic';
		}
	}

	/** @return An element of a list. */
	function element(owner:Expr, index:Expr, line:Int):Node {
		var place:String = placeIn(owner);
		var kind:String = Layout.listOf(owner.t) ?? 'Dynamic';
		return new Node('ARRAYI', line, givenBy(place), [PType(kind), PNode(value(owner)), PNode(value(index))]);
	}

	/** @return A new list. */
	function list(e:Expr, items:Array<Expr>, line:Int):Node {
		var kind:Null<String> = Layout.listOf(e.t);
		var parts:Array<Part> = [PType(kind ?? 'Array'), PNumber(items.length)];
		for (item in items) {
			var node:Node = value(item);
			parts.push(PNode(kind == null ? boxed(node) : node));
		}
		return new Node('ADEF', line, GObject, parts);
	}

	/** @return A value read as one of another type that is known to hold it. */
	function converted(inner:Expr, t:CType, line:Int):Node {
		var kind:Null<String> = Layout.listOf(t);
		if (kind == null)
			return switch (Layout.placeOf(t)) {
				case 'Float': broken(value(inner));
				case 'Int': whole(value(inner));
				case _: throw refusal('a value read as another type');
			}

		return foreign('hxscript.cppia.Arrays', switch (kind) {
			case 'Array.int': 'ints';
			case 'Array.Float': 'floats';
			case 'Array.bool': 'bools';
			case _: 'strings';
		}, [value(inner)], line);
	}

	/** @return The type of the batch that a value is known to be of, or null. */
	function planOf(owner:Expr):Null<Plan> {
		return owner.e.match(EIdent('this')) ? plan : layout.of(pathOf(owner.t));
	}

	/** @return The place of a variable that `stored` reaches. */
	function storedAs(owner:Expr, name:String):String {
		var type:Null<String> = typeNamed(owner);
		return type != null ? layout.of(type).values.get(name) : layout.fieldOf(planOf(owner), name);
	}

	/** @return A variable of a script's class where it is kept, or null when it is not one. */
	function stored(owner:Expr, name:String, line:Int):Null<Node> {
		var type:Null<String> = typeNamed(owner);
		if (type != null) {
			var held:Null<Plan> = layout.of(type);
			var place:Null<String> = held == null ? null : held.values.get(name);
			return place == null ? null : new Node('FSTATIC', line, givenBy(place), [PType(used(type)), PText(name)]);
		}

		var held:Null<Plan> = planOf(owner);
		var place:Null<String> = held == null || held.isInterface ? null : layout.fieldOf(held, name);
		if (place == null)
			return null;
		if (held == plan && owner.e.match(EIdent('this')))
			return new Node('FTHISINST', line, givenBy(place), [PType(Built.loadedAs(plan.path)), PText(name)]);
		return new Node('FLINK', line, givenBy(place), [PType(used(held.path)), PText(name), PNode(value(owner))]);
	}

	/** @return What is read from a type or a value. */
	function field(owner:Expr, name:String, line:Int):Node {
		var direct:Null<Node> = stored(owner, name, line);
		if (direct != null)
			return direct;

		var type:Null<String> = typeNamed(owner);
		if (type != null)
			return ofType(type, name, line);
		var held:Node = value(owner);
		if (name == 'length') {
			var kind:Null<String> = Layout.listOf(owner.t);
			if (kind != null || known(owner) == 'String' && held.gives == GText)
				return new Node('FLINK', line, GInt, [PType(kind ?? 'String'), PText(name), PNode(held)]);
		}
		return foreign(FIELDS, 'get', [held, text(name, line)], line);
	}

	/** @return What is read from a type: a function or a constructor of a script, or a static of the host. */
	function ofType(type:String, name:String, line:Int):Node {
		var held:Null<Plan> = layout.of(type);
		var native:String = used(type);
		if (held != null) {
			if (held.constructs != null)
				return new Node('FENUM', line, GObject, [PType(native), PText(name)]);
			if (!held.functions.exists(name))
				throw refusal('$type has no static field $name');
			return new Node('FSTATIC', line, GObject, [PType(native), PText(name)]);
		}

		var of:Null<Enum<Dynamic>> = Type.resolveEnum(native);
		if (of != null) {
			if (hxscript.compile.Access.isConstant(of, name))
				return new Node('FENUM', line, GObject, [PType(native), PText(name)]);
			return foreign(FIELDS, 'maker', [new Node('CLASSOF', line, GObject, [PType(native)]), text(name, line)], line);
		}
		if (hasStatic(native, 'get_' + name))
			return hasStatic(native, name) ? foreign(FIELDS, 'get', [new Node('CLASSOF', line, GObject, [PType(native)]), text(name, line)], line) : hosted(type, 'get_' + name, [], line);
		return new Node('FSTATIC', line, GObject, [PType(native), PText(name)]);
	}

	/** @return Whether a class of the host has a static of that name. */
	function hasStatic(native:String, name:String):Bool {
		var names:Null<Map<String, Bool>> = statics.get(native);
		if (names == null) {
			var type:Null<Class<Dynamic>> = Type.resolveClass(native);
			names = type == null ? [] : [for (member in Type.getClassFields(type)) member => true];
			statics.set(native, names);
		}
		return names.exists(name);
	}

	/** @return The name the loader finds a type under. */
	function used(path:String):String {
		if (layout.of(path) != null)
			return Built.loadedAs(path);

		var native:Null<String> = natives.get(path);
		if (native != null)
			return native;

		var stand:Null<Dynamic> = Config.typeProxy.get(path);
		native = stand == null ? path : Type.getClassName(stand) ?? path;
		if (missing.exists(native)) {
			var why:Null<String> = missing.get(native);
			throw refusal('uses $native, which is interpreted' + (why == null ? '' : ' ($why)'));
		}
		if (TypeCollection.main.fromCompilePath(native) == null && TypeCollection.main.fromPath(native) == null)
			throw refusal('uses $native, which nothing at runtime answers to');
		natives.set(path, native);
		return native;
	}

	/** @return Arguments for a function of a script, with null for those that are left out. */
	function handed(args:Array<Expr>, machine:Machine, name:String, line:Int):Array<Part> {
		if (args.length > machine.args.length)
			throw refusal('$name called with ${args.length} arguments, where it takes ${machine.args.length}');
		return [
			for (i => place in machine.args)
				PNode(i < args.length ? fitted(value(args[i]), place) : new Node('NULL', line, GObject))
		];
	}

	/** @return Arguments for a function nobody knows more about than that it takes objects. */
	function loose(args:Array<Expr>):Array<Part> {
		return [for (arg in args) PNode(boxed(value(arg)))];
	}

	/** @return A call. */
	function call(callee:Expr, args:Array<Expr>, line:Int):Node {
		switch (callee.e) {
			case EIdent('super'):
				return base(args, line);
			case EField({e: EIdent('super')}, name, _):
				return inherited(name, args, line);
			case EField(owner, name, _):
				var type:Null<String> = typeNamed(owner);
				return type == null ? invoke(owner, name, args, line) : shared(type, name, args, line);
			case _:
				return apply(value(callee), args, line);
		}
	}

	function apply(callee:Node, args:Array<Expr>, line:Int):Node {
		return new Node('CALL', line, GObject, [PNumber(args.length), PNode(callee)].concat(loose(args)));
	}

	/** @return A call of a static function or a constructor of an enum. */
	function shared(type:String, name:String, args:Array<Expr>, line:Int):Node {
		var held:Null<Plan> = layout.of(type);
		if (held == null) {
			if (Type.resolveEnum(type) != null)
				return new Node('CREATEENUM', line, GObject, [PType(used(type)), PText(name), PNumber(args.length)].concat(loose(args)));
			return hosted(type, name, [for (arg in args) value(arg)], line);
		}

		if (held.constructs != null) {
			var takes:Array<String> = held.constructs.get(name);
			var given:Array<Part> = handed(args, {args: takes, gives: 'Dynamic', isDynamic: false}, name, line);
			return new Node('CREATEENUM', line, GObject, [PType(used(type)), PText(name), PNumber(given.length)].concat(given));
		}

		var machine:Null<Machine> = held.functions.get(name);
		if (machine == null || machine.isDynamic)
			return apply(field({e: EIdent('@$type'), pos: at}, name, line), args, line);
		var given:Array<Part> = handed(args, machine, name, line);
		return new Node('CALLSTATIC', line, resultGives(machine), [PType(used(type)), PText(name), PNumber(given.length)].concat(given));
	}

	static inline function resultGives(machine:Machine):Gives {
		return machine.gives == 'Bool' ? GObject : givenBy(machine.gives);
	}

	/** @return A call of a method. */
	function invoke(owner:Expr, name:String, args:Array<Expr>, line:Int):Node {
		var variable:Null<Node> = stored(owner, name, line);
		if (variable != null)
			return apply(variable, args, line);

		var held:Null<Plan> = planOf(owner);
		var machine:Null<Machine> = held == null ? null : layout.calledAs(held, name);
		if (machine == null)
			return new Node('CALLMEMBER', line, GObject, [PType(''), PText(name), PNumber(args.length), PNode(boxed(value(owner)))].concat(loose(args)));

		var isSelf:Bool = owner.e.match(EIdent('this'));
		var parts:Array<Part> = [PType(used(held.path)), PText(name), PNumber(machine.args.length)];
		if (!isSelf)
			parts.push(PNode(value(owner)));
		return new Node(isSelf ? 'CALLTHIS' : 'CALLMEMBER', line, resultGives(machine), parts.concat(handed(args, machine, name, line)));
	}

	/** @return A call of the constructor of the base class. */
	function base(args:Array<Expr>, line:Int):Node {
		var above:Null<Plan> = layout.baseOf(plan);
		if (above != null) {
			var machine:Null<Machine> = layout.constructorOf(above);
			if (machine == null)
				throw refusal('super, where ${above.path} has no constructor');
			var given:Array<Part> = handed(args, machine, 'super', line);
			return new Node('CALLSUPERNEW', line, GNothing, [PType(used(above.path)), PNumber(given.length)].concat(given));
		}

		if (plan.above == null)
			throw refusal('super, where there is no base class');
		var native:String = used(plan.above);
		var infos:Null<Array<TypeInfo>> = TypeCollection.main.fromCompilePath(native);
		var takes:Null<Int> = infos == null || infos.length == 0 ? null : infos[0].ctorArgs;
		if (takes == null)
			throw refusal('extends $native, whose constructor shape is unknown');
		return new Node('CALLSUPERNEW', line, GNothing, [PType(native), PNumber(takes)].concat(filled(args, takes, 'super', line)));
	}

	/** @return Arguments for a function of the host that is called with exactly as many as it takes. */
	function filled(args:Array<Expr>, takes:Int, name:String, line:Int):Array<Part> {
		if (args.length > takes)
			throw refusal('$name called with ${args.length} arguments, where it takes $takes');
		var given:Array<Part> = loose(args);
		while (given.length < takes)
			given.push(PNode(new Node('NULL', line, GObject)));
		return given;
	}

	/** @return A call of a method of the base class. */
	function inherited(name:String, args:Array<Expr>, line:Int):Node {
		var above:Null<Plan> = layout.baseOf(plan);
		var machine:Null<Machine> = above == null ? null : layout.methodOf(above, name);
		if (machine != null) {
			if (machine.isDynamic)
				throw refusal('super.$name, where $name is given another value');
			var given:Array<Part> = handed(args, machine, 'super.$name', line);
			return new Node('CALLSUPER', line, resultGives(machine), [PType(used(above.path)), PText(name), PNumber(given.length)].concat(given));
		}

		var host:Null<String> = layout.hostOf(plan);
		if (host == null)
			throw refusal('super.$name, which no base class has');
		var letters:Null<String> = TypeCollection.signature(host, name);
		var takes:Int = letters == null ? args.length : letters.length - 1;
		return new Node('CALLSUPER', line, GObject, [PType(used(host)), PText(name), PNumber(takes)].concat(filled(args, takes, 'super.$name', line)));
	}

	/** @return A new object. */
	function construct(path:String, args:Array<Expr>, line:Int):Node {
		var held:Null<Plan> = layout.of(path);
		if (held == null)
			return within(path, 'new', new Node('NEW', line, GObject, [PType(used(path)), PNumber(args.length)].concat(loose(args))), line);

		var machine:Null<Machine> = layout.constructorOf(held);
		if (machine == null)
			throw refusal('new of $path, which has no constructor');
		var given:Array<Part> = handed(args, machine, 'new', line);
		return new Node('NEW', line, GObject, [PType(used(path)), PNumber(given.length)].concat(given));
	}

	/** @return A call of a static function of the host. */
	function hosted(type:String, name:String, args:Array<Node>, line:Int):Node {
		var native:String = used(type);
		if (TypeCollection.signature(native, name) != null)
			return within(type, name, foreign(native, name, args, line), line);

		var callee:Node = new Node('FSTATIC', line, GObject, [PType(native), PText(name)]);
		return new Node('CALL', line, GObject, [PNumber(args.length), PNode(callee)].concat([for (arg in args) PNode(boxed(arg))]));
	}

	/** Says which world asks, in front of a call whose answer depends on it. */
	function within(type:String, name:String, call:Node, line:Int):Node {
		var names:Null<Array<String>> = WORLDLY.get(type);
		if (names == null || !names.contains(name))
			return call;
		var enter:Node = foreign('hxscript.runtime.Globals', 'enter', [new Node('i', line, GInt, [PNumber(Globals.reserve(plan.path, '@world'))])], line);
		return new Node('BLOCK', line, call.gives, [PNumber(2), PNode(enter), PNode(call)]);
	}

	inline function helper(name:String, args:Array<Node>, line:Int):Node {
		return foreign(HELPER, name, args, line);
	}

	/** @return A call of a function made for compiled code, whose arguments and result go the way they are declared. */
	function foreign(type:String, name:String, args:Array<Node>, line:Int):Node {
		var letters:Null<String> = TypeCollection.signature(type, name);
		if (letters == null)
			throw refusal('$type has no function $name');
		if (args.length > letters.length - 1)
			throw refusal('$type.$name called with ${args.length} arguments');

		var parts:Array<Part> = [PType(used(type)), PText(name), PNumber(letters.length - 1)];
		for (i in 0...letters.length - 1)
			parts.push(PNode(i < args.length ? boxed(args[i]) : new Node('NULL', line, GObject)));
		return new Node('CALLSTATIC', line, switch (letters.charCodeAt(0)) {
			case 'i'.code: GInt;
			case 'f'.code: GFloat;
			case 's'.code: GText;
			case 'b'.code: GFlag;
			case _: GObject;
		}, parts);
	}

	/** @return What a name holds that the host has put into reach. */
	function bound(name:String, line:Int):Node {
		var site:Int = siteOf(name);
		var pin:Null<String> = pins.get(name);
		var pool:Int = pin == null ? -1 : TYPED.indexOf(pin);
		var isCopied:Bool = !isBooting && scope != null && scope.variables.exists(name);
		var copy:Null<String> = isCopied ? Globals.claim(site, pool < 0 ? 4 : pool) : null;
		if (copy != null)
			return new Node('FSTATIC', line, switch (copy.charCodeAt(0)) {
				case 'i'.code: GInt;
				case 'f'.code: GFloat;
				case 'b'.code: GFlag;
				case 's'.code: GText;
				case _: GObject;
			}, [PType(COPIES), PText(copy)]);
		return foreign('hxscript.runtime.Globals', 'get' + (pool < 0 ? '' : pin), [new Node('i', line, GInt, [PNumber(site)])], line);
	}

	/** @return A name of the host given another value. */
	function written(name:String, given:Node, line:Int):Node {
		return foreign('hxscript.runtime.Globals', 'set', [new Node('i', line, GInt, [PNumber(siteOf(name))]), given], line);
	}

	/** @return The number a name of the host has at runtime. */
	function siteOf(name:String):Int {
		if (scope == null)
			throw refusal('Unknown identifier: $name');

		var isNew:Bool = true;
		for (use in globalUses)
			if (use.module == module && use.name == name)
				isNew = false;
		if (isNew)
			globalUses.push({module: module, name: name, spelling: TYPED.contains(pins.get(name)) ? pins.get(name) : 'Dynamic'});
		return Globals.reserve(plan.path, name);
	}
}
#end
