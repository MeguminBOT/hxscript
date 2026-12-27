package hxscript.cppia;

#if hxscript_cppia
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.types.TypeCollection;

/** How a function takes its arguments and gives its result, as the types of the places they are kept in. */
typedef Machine = {
	/** The place of each argument. */
	var args:Array<String>;

	/** The place of the result. */
	var gives:String;

	/** Whether it can be given another value, which makes it a variable that holds a function. */
	var isDynamic:Bool;
}

/** What one type of a batch offers to the code that uses it. */
@:structInit
class Plan {
	/** Its path. */
	public var path:String;

	/** Whether it is an interface. */
	public var isInterface:Bool;

	/** The path of its base class, of the batch or of the host, or null. */
	public var above:Null<String>;

	/** The paths of the interfaces it names, of the batch or of the host. */
	public var interfaces:Array<String>;

	/** Its own methods. */
	public var methods:Map<String, Machine> = [];

	/** Its own static functions, its constructor among them. */
	public var functions:Map<String, Machine> = [];

	/** The place of each instance variable of its own. */
	public var fields:Map<String, String> = [];

	/** The place of each static variable of its own. */
	public var values:Map<String, String> = [];

	/** For an enum, the place of each argument of its constructors. */
	public var constructs:Null<Map<String, Array<String>>> = null;
}

/**
 * What the types of a batch look like to each other once they are bytecode.
 *
 * The place of a value is written as the type cppia keeps it as: `Int`, `Float`, `Bool`, `String`, one of the typed lists
 * `Array.int`, `Array.Float`, `Array.bool` and `Array.String`, `Void` for no result, and `Dynamic` for everything else.
 */
class Layout {
	/** The types of the batch by path. */
	var plans:Map<String, Plan> = [];

	/** For each method and the class that declares it first, how it is called, or null when its overrides differ in that. */
	var families:Map<String, Null<Machine>> = [];

	/** The functions that are given another value somewhere, each by the class that declares it first and its name. */
	var rebound:Map<String, Bool> = [];

	/** The names of members that are given another value on something nobody knows the type of. */
	var assigned:Map<String, Bool> = [];

	/** The names of members that modules which stay interpreted give another value. */
	var apart:Map<String, Bool> = [];

	/** The names of methods that are called as those of a base class. */
	var inherited:Map<String, Bool> = [];

	/** The members each class of the host has, by its path. */
	var hosted:Map<String, Map<String, Bool>> = [];

	/**
	 * @param modules The declarations of every module of the batch, as they are written.
	 * @param left Those of the modules that stay interpreted, as they were read.
	 */
	public function new(modules:Array<Array<ModuleDecl>>, left:Array<Array<ModuleDecl>>) {
		var types:Array<{plan:Plan, fields:Array<FieldDecl>}> = [];
		for (decls in modules)
			collect(decls, types);

		for (type in types)
			for (field in type.fields)
				switch (field.kind) {
					case KFunction({expr: e}) | KVar({expr: e}) if (e != null): walk(e, type.plan);
					case _:
				}

		for (decls in left)
			for (decl in decls)
				switch (decl.d) {
					case DClass({fields: fields}) | DAbstract({fields: fields}):
						for (field in fields)
							written(field.kind);
					case DField(field):
						written(field.kind);
					case _:
				}

		for (type in types)
			for (field in type.fields)
				add(type.plan, field);
		for (type in types)
			for (name => machine in type.plan.methods)
				join(type.plan, name, machine);
	}

	/** Makes a plan for every type of a module, without its members. */
	function collect(decls:Array<ModuleDecl>, types:Array<{plan:Plan, fields:Array<FieldDecl>}>):Void {
		var pack:String = '';
		for (decl in decls)
			switch (decl.d) {
				case DPackage(path):
					pack = path.length == 0 ? '' : path.join('.') + '.';
				case DClass(c) | DInterface(c):
					var plan:Plan = {
						path: pack + c.name,
						isInterface: decl.d.match(DInterface(_)),
						above: pathOf(c.extend),
						interfaces: [for (one in c.implement) pathOf(one)]
					};
					for (field in c.fields)
						if (field.kind.match(KFunction(_)) && field.name != 'new' && !field.access.contains(AStatic))
							plan.methods.set(field.name, {args: [], gives: 'Void', isDynamic: false});
					plans.set(plan.path, plan);
					types.push({plan: plan, fields: c.fields});
				case DEnum(e):
					plans.set(pack + e.name, {
						path: pack + e.name,
						isInterface: false,
						above: null,
						interfaces: [],
						constructs: [
							for (name => construct in e.constructs)
								name => [for (arg in construct.arguments ?? []) arg.opt == true ? 'Dynamic' : boxedAs(placeOf(arg.t))]
						]
					});
				case _:
			}
	}

	/** @return The place of an argument of an enum constructor, which has none of its own for a condition. */
	static inline function boxedAs(place:String):String {
		return place == 'Bool' ? 'Dynamic' : place;
	}

	/** Adds a member to a plan. */
	function add(plan:Plan, field:FieldDecl):Void {
		var isStatic:Bool = field.access.contains(AStatic);
		switch (field.kind) {
			case KVar(v):
				var place:String = fieldOfType(v.type);
				(isStatic ? plan.values : plan.fields).set(field.name, place);
			case KFunction(fn):
				if (isStatic || field.name == 'new') {
					var isDynamic:Bool = field.access.contains(ADynamic) || rebound.exists(plan.path + '.' + field.name) || apart.exists(field.name);
					var machine:Machine = machineOf(fn, isDynamic, null);
					if (field.name == 'new' || field.name == '__init__')
						machine.gives = 'Void';
					plan.functions.set(field.name, machine);
				} else {
					var letters:Null<String> = lettersOf(plan, field.name);
					var isDynamic:Bool = !isHosted(plan, field.name) && (field.access.contains(ADynamic) || isRebound(plan, field.name));
					var machine:Machine = machineOf(fn, isDynamic, letters);
					if (field.name == 'toString' && fn.args.length == 0)
						machine.gives = 'String';
					plan.methods.set(field.name, machine);
				}
		}
	}

	/** Notes every name an interpreted module assigns to as a field. */
	function written(kind:FieldKind):Void {
		function search(e:Expr):Void {
			switch (e.e) {
				case EBinop('=', {e: EField(_, name, _)}, _):
					apart.set(name, true);
				case _:
			}
			ExprTools.iter(e, search);
		}

		switch (kind) {
			case KFunction({expr: e}) | KVar({expr: e}) if (e != null): search(e);
			case _:
		}
	}

	/** Notes every function that is given another value, and every method that is called as one of a base class. */
	function walk(e:Expr, plan:Plan):Void {
		switch (e.e) {
			case EBinop('=', {e: EField(owner, name, _)}, _):
				note(owner, name, plan);
			case ECall({e: EField({e: EIdent('@hxscript.runtime.Compiled')}, 'assign', _)}, [owner, {e: EConst(CString(name, _))}, _]):
				note(owner, name, plan);
			case ECall({e: EField({e: EIdent('super')}, name, _)}, _):
				inherited.set(name, true);
			case _:
		}
		ExprTools.iter(e, inner -> walk(inner, plan));
	}

	function note(owner:Expr, name:String, plan:Plan):Void {
		var type:Null<String> = typeNamed(owner);
		if (type != null) {
			rebound.set(type + '.' + name, true);
			return;
		}

		var holder:Null<Plan> = owner.e.match(EIdent('this')) ? plan : of(pathOf(owner.t));
		if (holder == null)
			assigned.set(name, true);
		else if (methodOf(holder, name) != null)
			rebound.set(root(holder, name).path + '.' + name, true);
	}

	/** @return Whether a method of a class is given another value anywhere in the batch. */
	function isRebound(plan:Plan, name:String):Bool {
		return rebound.exists(root(plan, name).path + '.' + name) || (assigned.exists(name) || apart.exists(name)) && !inherited.exists(name);
	}

	/** Compares a method with what its overrides and the method it overrides look like. */
	function join(plan:Plan, name:String, machine:Machine):Void {
		var key:String = root(plan, name).path + '.' + name;
		if (!families.exists(key))
			families.set(key, machine);
		else {
			var other:Null<Machine> = families.get(key);
			if (other != null && !isSame(other, machine))
				families.set(key, null);
		}
	}

	static function isSame(a:Machine, b:Machine):Bool {
		return a.gives == b.gives && a.isDynamic == b.isDynamic && a.args.join(' ') == b.args.join(' ');
	}

	/** @return The topmost class of a chain that declares a method. */
	function root(plan:Plan, name:String):Plan {
		var found:Plan = plan;
		var at:Null<Plan> = plan;
		while (at != null) {
			if (at.methods.exists(name))
				found = at;
			at = baseOf(at);
		}
		return found;
	}

	/** @return The type with this path, or null when it is not one of the batch. */
	public inline function of(path:Null<String>):Null<Plan> {
		return path == null ? null : plans.get(path);
	}

	/** @return The base class of a type where that is one of the batch. */
	public inline function baseOf(plan:Plan):Null<Plan> {
		return of(plan.above);
	}

	/** @return The path of the class of the host at the end of a type's chain, or null. */
	public function hostOf(plan:Plan):Null<String> {
		var at:Plan = plan;
		while (true) {
			var above:Null<Plan> = baseOf(at);
			if (above == null)
				return at.above;
			at = above;
		}
	}

	/** @return The place of an instance variable a script declares in a type's chain, or null. */
	public function fieldOf(plan:Plan, name:String):Null<String> {
		var at:Null<Plan> = plan;
		while (at != null) {
			var place:Null<String> = at.fields.get(name);
			if (place != null)
				return place;
			at = baseOf(at);
		}
		return null;
	}

	/** @return How the method a script declares nearest in a type's chain is called, or null. */
	public function methodOf(plan:Plan, name:String):Null<Machine> {
		var at:Null<Plan> = plan;
		while (at != null) {
			var machine:Null<Machine> = at.methods.get(name);
			if (machine != null)
				return machine;
			at = baseOf(at);
		}
		return null;
	}

	/** @return How a type's constructor is called, or null when no script declares one. */
	public function constructorOf(plan:Plan):Null<Machine> {
		var at:Null<Plan> = plan;
		while (at != null) {
			var machine:Null<Machine> = at.functions.get('new');
			if (machine != null)
				return machine;
			at = baseOf(at);
		}
		return null;
	}

	/**
	 * @return How a method can be called on a value known to be of a type, or null when it has to be called by its name:
	 *         an override may take its arguments in other places, it can be given another value, or it is the host's.
	 */
	public function calledAs(plan:Plan, name:String):Null<Machine> {
		if (plan.isInterface || methodOf(plan, name) == null || isHosted(plan, name))
			return null;
		var machine:Null<Machine> = families.get(root(plan, name).path + '.' + name);
		return machine == null || machine.isDynamic ? null : machine;
	}

	/** @return Whether the class of the host at the end of a type's chain has a member. */
	public function isHosted(plan:Plan, name:String):Bool {
		var host:Null<String> = hostOf(plan);
		if (host == null)
			return false;

		var members:Null<Map<String, Bool>> = hosted.get(host);
		if (members == null) {
			var type:Null<Class<Dynamic>> = Type.resolveClass(host);
			members = type == null ? [] : [for (member in Type.getInstanceFields(type)) member => true];
			hosted.set(host, members);
		}
		return members.exists(name);
	}

	/** @return How the host calls a method: one letter for the result and one for each argument, or null. */
	public function lettersOf(plan:Plan, name:String):Null<String> {
		var host:Null<String> = hostOf(plan);
		var letters:Null<String> = host == null ? null : TypeCollection.signature(host, name);
		return letters ?? lettersOfInterfaces(plan, name);
	}

	function lettersOfInterfaces(plan:Plan, name:String):Null<String> {
		var at:Null<Plan> = plan;
		while (at != null) {
			for (path in at.interfaces) {
				var other:Null<Plan> = of(path);
				var letters:Null<String> = other == null ? TypeCollection.signature(path, name) : lettersOfInterfaces(other, name);
				if (letters != null)
					return letters;
			}
			at = baseOf(at);
		}
		return null;
	}

	/** @return How a function is called. */
	public static function machineOf(fn:FunctionDecl, isDynamic:Bool, letters:Null<String>):Machine {
		return {
			args: [
				for (i => arg in fn.args)
					letters != null && i + 1 < letters.length ? placeOfLetter(letters.charCodeAt(i + 1)) : placeOfArgument(arg)
			],
			gives: letters == null ? placeOf(fn.ret) : resultOfLetter(letters.charCodeAt(0), fn.ret),
			isDynamic: isDynamic
		};
	}

	/** @return The place of what an override gives, which the host reads by its own type. */
	static function resultOfLetter(letter:Null<Int>, ret:Null<CType>):String {
		return switch (letter) {
			case 'b'.code: FLAG;
			case 'v'.code if (placeOf(ret) == 'Void'): 'Void';
			case _: placeOfLetter(letter);
		}
	}

	/** The place of a condition for the host, which reads it as the number it is there. */
	public static inline var FLAG:String = 'Flag';

	/** @return The place of a letter of a host's method. */
	static function placeOfLetter(letter:Null<Int>):String {
		return switch (letter) {
			case 'i'.code: 'Int';
			case 'f'.code: 'Float';
			case 'b'.code: 'Bool';
			case 's'.code | 'S'.code: 'String';
			case _: 'Dynamic';
		}
	}

	/** @return The place of an argument, which has to be able to be null where it may be left out. */
	public static function placeOfArgument(arg:Argument):String {
		return arg.opt == true || arg.value != null ? 'Dynamic' : placeOf(arg.t);
	}

	/** @return The place of a value of a written type. */
	public static function placeOf(t:Null<CType>):String {
		return switch (t) {
			case CTPath([name = 'Int' | 'Float' | 'Bool' | 'String' | 'Void'], _): name;
			case _: 'Dynamic';
		}
	}

	/** @return The place of a variable of a class, where a typed list is kept as one so that whoever writes it by name fits it. */
	public static function fieldOfType(t:Null<CType>):String {
		var list:Null<String> = listOf(t);
		if (list != null)
			return list;
		var place:String = placeOf(t);
		return place == 'Bool' && !Config.nativeBoolSlots ? 'Dynamic' : place;
	}

	/** @return The name of the typed list a written type stands for, or null when it is none that is read in place. */
	public static function listOf(t:Null<CType>):Null<String> {
		return switch (t) {
			case CTPath(['Array'], [CTPath([name], _)]): listHolding(name);
			case _: null;
		}
	}

	/** @return The name of the list that holds nothing but values of a basic type, or null. */
	public static function listHolding(name:String):Null<String> {
		return switch (name) {
			case 'Int': 'Array.int';
			case 'Float': 'Array.Float';
			case 'Bool': 'Array.bool';
			case 'String': 'Array.String';
			case _: null;
		}
	}

	/** @return The path a written type names, or null for one that names none of the host or of a script. */
	public static function pathOf(t:Null<CType>):Null<String> {
		return switch (t) {
			case CTPath([name], _) if (name.charCodeAt(0) == '@'.code): name.substr(1);
			case _: null;
		}
	}

	/** @return The path of the type an expression names as a value, or null. */
	public static function typeNamed(e:Expr):Null<String> {
		return switch (e.e) {
			case EIdent(name) if (name.charCodeAt(0) == '@'.code): name.substr(1);
			case _: null;
		}
	}
}
#end
