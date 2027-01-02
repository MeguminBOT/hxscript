/*
 * Copyright (C)2008-2017 Haxe Foundation
 *
 * Permission is hereby granted, free of charge, to any person obtaining a
 * copy of this software and associated documentation files (the "Software"),
 * to deal in the Software without restriction, including without limitation
 * the rights to use, copy, modify, merge, publish, distribute, sublicense,
 * and/or sell copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
 * DEALINGS IN THE SOFTWARE.
 */

package hxscript.runtime;

import hxscript.syntax.Expr;
import hxscript.syntax.Outline;
import hxscript.syntax.Site;
import hxscript.syntax.Spot;
import hxscript.runtime.Reference;
import hxscript.types.Defer;
import hxscript.error.Blame;
import hxscript.error.InterpException;
import hxscript.error.ErrorKind;
import hxscript.runtime.ScriptStack;
import hxscript.types.*;
import hxscript.types.TypeParams.Told;
import haxe.PosInfos;
import haxe.Constraints.IMap;
import Type as HaxeType;
import Reflect as HaxeReflect;
import hxscript.proxy.TypeProxy.ICustomEnumValueType;
import hxscript.proxy.ReflectProxy as Reflect;
import hxscript.proxy.TypeProxy as Type;
import hxscript.proxy.StdProxy as Std;
import hxscript.runtime.Border.Crossing;
import hxscript.runtime.Gaps.Gap;

using StringTools;
using hxscript.syntax.ExprTools;
using hxscript.types.TypeTools;
using hxscript.types.TypeCollection;
using hxscript.types.AbstractValue;

/**
 * The tree-walking interpreter: it evaluates parsed expressions against a scope of variables, imports, and
 * `using`s. One interpreter backs each `Script`, `Module`, and scripted type; nested scopes (blocks, function
 * calls) push and pop frames on an internal `ScriptStack`.
 */
class Interp {
	/** Active `using` extension classes, searched for extension methods on field access. */
	public var usings:Array<Dynamic>;

	/**
	 * Imported names to the type, value, or `Reference` they resolve to.
	 *
	 * A `Bindings` for the same reason `variables` is one: an instance stands on its class's table
	 * rather than being handed a copy of it.
	 */
	public var imports:Bindings;

	/**
	 * Top-level (module/script) variables.
	 *
	 * A `Bindings` rather than a bare `Map` so that a write to one is seen: compiled code keeps a
	 * host-bound name in a real typed static, which is only sound while every write reaches the copy,
	 * and writing this table directly is an ordinary thing for a host to do. Reads, writes,
	 * `exists`, `remove`, `clear` and iteration all behave as a map's do.
	 */
	public var variables:Bindings;

	/**
	 * The module path compiled code reaches this interpreter's names under, or null.
	 *
	 * Set when a compiled module binds against it. A write arrives holding the table rather than the
	 * module it belongs to, so the table's owner is where the module has to be recorded.
	 */
	public var globalsKey:Null<String> = null;

	/** The owning object (script, module, or instance) bound as context. */
	public var parent(default, set):Dynamic;

	function set_parent(val:Dynamic):Dynamic {
		parent = val;

		if (val is IScriptedInstance) {
			var scripted:Dynamic = Type.getClass(val);
			if (scripted is ScriptedClass) {
				parentFields = (cast scripted : ScriptedClass).memberNames();
				return val;
			}
		}

		parentFields = new Map();

		if (val != null) {
			var names:Array<String> = null;
			var scripted:Dynamic = Type.getClass(val);

			if (scripted != null) {
				names = Type.getInstanceFields(scripted);
			} else {
				var native:Class<Dynamic> = HaxeType.getClass(val);
				if (native != null)
					names = HaxeType.getInstanceFields(native);
			}

			if (names == null) { // An anonymous structure
				for (field in Reflect.fields(val))
					parentFields.set(field, true);
			} else {
				for (field in names) {
					parentFields.set(field, true);

					if (field.length > 4) {
						var head:String = field.substr(0, 4);
						if (head == 'get_' || head == 'set_')
							parentFields.set(field.substr(4), true);
					}
				}
			}
		}

		return this.parent;
	}

	/** All of the instance fields the parent context has. If no parent is set, then this will be blank. */
	var parentFields:Map<String, Bool> = new Map();

	/** The world this interpreter resolves types against. */
	public var environment:Environment;

	/** Whether an assignment to an undeclared name defines a global (script mode) rather than erroring. */
	public var defineGlobals:Bool = false;

	/** Whether a `super(...)` call is currently permitted (only inside a constructor). */
	public var superConstructorAllowed:Bool = false;

	/** Pool of reusable local-variable maps, to avoid per-call allocation. */
	static var localsPool:Array<Map<String, Variable>> = [];

	/**
	 * Wildcard-import results for interpreters with no world, keyed by package path. A world keeps its
	 * own on the `Environment`, since its type index takes part in the resolution.
	 */
	static var globalImportCache:Map<String, Array<ImportEntry>> = new Map();

	/** The current frame's local variables. */
	var locals(get, never):Map<String, Variable>;

	/**
	 * How many script functions may be running at once, over all interpreters, before a call is refused.
	 *
	 * The platform's own stack usually ends before that, so hxcpp and HashLink are asked for the room left too.
	 */
	public var callStackDepth:Int = 10000;

	/** The interpreter's own call stack (frames with their locals). */
	var stack:ScriptStack;

	/**
	 * The innermost frame's scope, kept in step with `stack` rather than fetched from it.
	 */
	var frameLocals:Map<String, Variable> = null;

	/**
	 * The names of the class whose method the innermost frame runs, read where its locals have none. Null outside
	 * a class. Kept in step with `stack` like `frameLocals`.
	 */
	var frameMembers:Null<Map<String, Variable>> = null;

	/**
	 * The members of the instance this interpreter runs for, or the statics of its class, each as its most derived
	 * class has it. Null for a script and for a module.
	 */
	public var members:Null<Map<String, Variable>> = null;

	/** The members the compiled base of the instance has, asked for before anything imported. Null outside one. */
	public var hosted:Null<Map<String, Bool>> = null;

	/** Metadata gathered for the declaration currently being processed. */
	var metas:Metadata = [];

	/** Pending deferred field resolutions (see `Resolve`). */
	var resolveFields:Array<Resolve> = [];

	/**
	 * Names shadowed in the current scope, held as two parallel arrays rather than one array of
	 * `{n, old}` pairs.
	 */
	var declaredNames:Array<String>;

	/** What each shadowed name held before, restored when the scope closes. */
	var declaredOld:Array<Variable>;

	/** The value returned by the currently-returning function. */
	var returnValue:Dynamic;

	/**
	 * Set by `return` and cleared by `exprReturn` once the value has been collected. `return`
	 * propagates by unwinding statement sequences on this flag rather than by throwing, because a
	 * thrown `Stop` costs microseconds on static targets and dominated every script call.
	 */
	var returning:Bool = false;

	/** Set by `break`; consumed by the innermost loop. Same reasoning as `returning`. */
	var breaking:Bool = false;

	/** Set by `continue`; consumed by the innermost loop. Same reasoning as `returning`. */
	var continuing:Bool = false;

	/** Whether any of `return` / `break` / `continue` is pending, so statement sequences must stop. */
	var unwinding(get, never):Bool;

	/** @return Whether a `return`, `break` or `continue` is pending. */
	inline function get_unwinding():Bool
		return returning || breaking || continuing;

	/** The interpreter whose `private` access is currently being checked. */
	static var accessingInterp:Interp = null;

	/**
	 * Whether anything in the process declares a property with a `null` accessor.
	 */
	static var trackAccess:Bool = false;

	/** Turns on interpreter tracking if this accessor is one the access checks care about. */
	public static inline function noteAccessor(accessor:String):Void {
		if (accessor == 'null') {
			trackAccess = true;
		}
	}

	/**
	 * Counts how often evaluation crosses from one interpreter to another.
	 */
	#if hxscript_profile
	public static var interpSwitches:Int = 0;
	#end

	/**
	 * The package the running module declares, searched for a name nothing else in scope answers.
	 *
	 * Haxe resolves a type in the same package with no import at all, and this did not: `world/Sim.hx`
	 * naming `Player` from `world/Player.hx` resolved to nothing, and the failure surfaced at the
	 * first use rather than at the name. Every module of a packaged project had to import its own
	 * siblings, which is not a script anybody would write.
	 *
	 * Searched LAST, after imports, so an explicit import of another package's `Player` still wins:
	 * that is the order Haxe reads them in, and the import is the more deliberate of the two.
	 */
	public var packagePath:String = '';

	/** Names this package turned out not to hold, so a miss is not looked up again. */
	var packageMisses:Map<String, Bool> = new Map();

	/** The current source position, updated as expressions are evaluated. */
	var position:Position = {origin: 'hscript', line: 0};

	/** The current source origin. */
	var origin(get, never):String;

	/** The property whose getter is the function running, where reading it reaches its storage. Null outside one. */
	var reading:Null<String> = null;

	/** The property whose setter is the function running, where writing it reaches its storage. Null outside one. */
	var writing:Null<String> = null;

	/** The type the function running declares to return. */
	var returns:Null<CType> = null;

	/** The interpreter whose function is the last one entered, or null while the host is running. */
	static var running:Null<Interp> = null;

	/** Whether static initializers may defer (throw `Defer`) when a dependency isn't ready. */
	public var canDefer:Bool = false;

	/** Whether type initialization may be triggered during resolution. */
	public var canInit:Bool = false;

	/** The scripted class this interpreter runs on behalf of, used for `private` checks. */
	public var ownerClass:ScriptedClass = null;

	/** What is given for the type parameters of the class of the instance this runs for, with full paths, or null. */
	public var typeArgs(get, default):Null<Array<CType>> = null;

	inline function get_typeArgs():Null<Array<CType>> {
		return typeArgs != null && Shapes.waits && TypeParams.mentionsAny(typeArgs) ? typeArgs = [for (t in typeArgs) t == null ? null : Shapes.resolved(t)] : typeArgs;
	}

	/** Where the instance this runs for is made, as written, and what reads that, for a class with type parameters. */
	var builtAt:Null<Expr> = null;
	var builtBy:Null<Interp> = null;

	/**
	 * The scripted class whose names the running code sees, or null when they are this interpreter's own.
	 *
	 * An instance runs the methods of every class it extends on this one interpreter, and a method sees
	 * the names of the module that declares it, as in Haxe: its imports, package and `using`s.
	 */
	var viewed:ScriptedClass = null;

	/**
	 * The interpreter of the instance's own class while an ancestor's names are the ones seen, null otherwise.
	 *
	 * A name an ancestor's module does not know used to be answered by the subclass's, so it is still
	 * asked, last.
	 */
	var outer:Interp = null;

	/**
	 * Creates an interpreter with its operator table but WITHOUT the `Config` defaults.
	 *
	 * @param environment The world to resolve types against, if any.
	 * @param parent The owning object bound as context, if any.
	 */
	public function new(?environment:Environment, ?parent:Dynamic) {
		this.environment = environment;
		this.parent = parent;

		stack = new ScriptStack();

		imports = new Bindings();
		usings = new Array();
		variables = new Bindings();
		declaredNames = new Array();
		declaredOld = new Array();
	}

	/**
	 * Resets the interpreter's scope: optionally clears imports/usings/variables, seeds the global
	 * variables and imports from `Config`, and (re)installs `trace`.
	 *
	 * @param wipe Whether to clear existing imports, usings, and variables first.
	 * @param includeConfig Whether to seed the `Config` globals and imports.
	 */
	public function setDefaults(wipe:Bool = true, includeConfig:Bool = true) {
		heldBy = null;
		firmness = HLast;
		if (wipe) {
			imports.clear();
			usings.resize(0);
			usingsAt++;
			variables.clear();
		}

		if (includeConfig) {
			for (k => v in Config.globalVariables)
				variables.set(k, v);

			for (name => binding in Config.globalStatics) {
				if (Config.globalVariables.exists(name))
					continue;

				var owner:Int = binding.indexOf('::');
				if (owner < 0)
					continue;

				var cls:Dynamic = Type.resolveClass(binding.substr(0, owner));
				if (cls != null)
					variables.set(name, RProperty(cls, binding.substr(owner + 2)));
			}

			for (k => v in Config.globalImports)
				importPath(k.split('.'), v);
		}

		variables.set('trace', Reflect.makeVarArgs(function(el) {
			var inf:PosInfos = tracedAt ?? posInfos();
			tracedAt = null;
			if (passing != null) {
				el = rewrapped(el, passing).map(function(v:Dynamic):Dynamic {
					if (v is ScriptedAbstractValue)
						return (cast v : ScriptedAbstractValue).asString();
					return v;
				});
				passing = null;
			}
			var v = el.shift();
			if (el.length > 0)
				inf.customParams = el;
			haxe.Log.trace(Std.string(v), inf);
		}));
	}

	/**
	 * Discards the remembered wildcard-import results for world-less interpreters. Call this after
	 * changing `Config.blacklist` or `Config.typeProxy` once scripts have already run, since those
	 * decide what a package's types resolve to. A world's own cache is dropped when its type index is
	 * rebuilt.
	 */
	public static function clearImportCache():Void {
		globalImportCache.clear();
	}

	/**
	 * Makes the names of a scripted class the ones the running code sees, standing on its tables.
	 *
	 * @param t The class an instance is made for, or one of its ancestors.
	 */
	public function see(t:ScriptedClass):Void {
		var names:Interp = t.interp;
		viewed = t;
		outer = (t == ownerClass) ? null : ownerClass.interp;
		usings = names.usings;
		typedefs = names.typedefs;
		imports.fallback = names.imports;
		variables.fallback = names.variables;
	}

	/** @return A short debug string with the parent and origin. */
	public function toString():String {
		return '(parent: $parent | origin: $origin)';
	}

	/** Where the `trace` of a compiled script stands that is about to be written, which has no position of its own. */
	@:allow(hxscript.runtime.Compiled)
	static var tracedAt:Null<PosInfos> = null;

	/** @return Haxe `PosInfos` for the current source position, for use with `trace`. */
	public function posInfos():PosInfos {
		var owner:Null<String> = null;
		var method:Null<String> = null;

		switch (writtenAt()) {
			case SMethod(classname, name):
				var type:Dynamic = environment?.resolve(classname);
				owner = type is ScriptedAbstract ? (cast type : ScriptedAbstract).holder : classname;
				method = ScriptedAbstract.heldAs(name);
			case _:
		}

		return {
			fileName: position.origin,
			lineNumber: position.line,
			className: owner,
			methodName: method
		};
	}

	/** @return The class and the member that what runs is written in: a function, or a variable that gets its first value. Null outside of one. */
	function writtenAt():Null<StackItem> {
		var frame:Null<StackFrame> = stack.length == 0 ? null : stack.first();
		if (frame == null || frame.valued == null)
			return frame == null ? null : frame.within;
		return SMethod((viewed ?? ownerClass)?.path ?? position.origin, frame.valued);
	}

	/** @return The current frame's local variables. */
	inline function get_locals():Map<String, Variable> {
		return frameLocals;
	}

	/** @return The current source origin. */
	function get_origin():String {
		return position.origin;
	}

	/**
	 * @param id A name.
	 * @return What it is bound to in the innermost frame: a local, else a member of the class whose method runs.
	 */
	inline function slot(id:String):Null<Variable> {
		var own:Null<Variable> = frameLocals.get(id);
		return (own != null || frameMembers == null) ? own : frameMembers.get(id);
	}

	/**
	 * Binds a name in the innermost frame until the scope it is written in ends.
	 *
	 * @param name The name.
	 * @param bound What it is bound to.
	 */
	inline function declare(name:String, bound:Variable):Void {
		declaredNames.push(name);
		declaredOld.push(frameLocals.get(name));
		frameLocals.set(name, bound);
	}

	/** What `operate` answers when neither operand's abstract declares the operator for them. */
	static var undeclared(default, never):Dynamic = {};

	/**
	 * The abstract an operator declared without a body makes a value of, for whoever then works on the values underneath.
	 * Null when the last operator asked for is none of those.
	 */
	static var builtin:Null<ScriptedAbstract> = null;

	/** What the operands of the last operator asked for are to a function without a body, in the order it takes them. Null when it was served by none of those. */
	static var plainly:Null<Array<Dynamic>> = null;

	/** What the operands of the operator being looked for were written as, in the order they stand there. Null when nothing says so. */
	var writtenAs:Null<Array<Null<Expr>>> = null;

	/** Whether the abstract has several functions for the operator being looked for. */
	var isSeveral:Bool = false;

	/** The type of anything, which tells nothing of what goes there. */
	static final ANYTHING:CType = CTPath(['Dynamic'], null);

	/** What `served` answers where the function found only names the operator, which then works on the values underneath. */
	static var plain(default, never):Dynamic = {};

	/**
	 * Applies an operator an abstract among the operands declares: the first function taking the operands of that of the
	 * first one, then of that of the second.
	 *
	 * @param op The operator, named as `AbstractOperator.symbol` does.
	 * @param operands Its operands.
	 * @return The result, or `undeclared`.
	 */
	function operate(op:String, operands:Array<Dynamic>):Dynamic {
		var count:Int = operands.length > 2 ? 1 : operands.length;
		builtin = null;
		plainly = null;

		for (at in 0...count) {
			var declared:Null<Array<AbstractOperator>> = operatorsOf(operands[at], op);
			var result:Dynamic = declared == null ? undeclared : served((cast operands[at] : ScriptedAbstractValue).owner, declared, operands, at);
			if (result != undeclared)
				return result == plain ? undeclared : result;
		}

		if (lacking != 0)
			return undeclared;

		for (at in 0...count) {
			var declared:Null<Array<AbstractOperator>> = operatorsOf(operands[at], op);
			var result:Dynamic = declared == null ? undeclared : pressed((cast operands[at] : ScriptedAbstractValue).owner, declared[declared.length - 1], op, operands, at);
			if (result != undeclared)
				return result;
		}

		return undeclared;
	}

	/** @return The functions the abstract of a value declares for an operator, or null. */
	static function operatorsOf(v:Dynamic, op:String):Null<Array<AbstractOperator>> {
		return v is ScriptedAbstractValue ? (cast v : ScriptedAbstractValue).owner.operators.get(op) : null;
	}

	/**
	 * Applies an operator one abstract declares: the first function taking the operands.
	 *
	 * @param owner The abstract.
	 * @param declared Its functions for the operator.
	 * @param operands Its operands.
	 * @param at Which of them is a value of the abstract.
	 * @return The result, `undeclared` when none takes them, or `plain`.
	 */
	function served(owner:ScriptedAbstract, declared:Array<AbstractOperator>, operands:Array<Dynamic>, at:Int):Dynamic {
		isSeveral = declared.length > 1;
		for (o in declared) {
			var given:Null<Array<Dynamic>> = arranged(owner, o, operands, at);
			if (given == null)
				continue;

			if (o.isBuiltin) {
				plainly = asTaken(owner, o, given, given != operands);
				builtin = owner.isNamedBy(o.returns) ? owner : null;
				return plain;
			}

			return isOwnWork(owner, o, operands) ? plain : applyOperator(owner, o, given, given != operands);
		}

		return undeclared;
	}

	/** @return What lies underneath the operands of a function without a body, once each is what its parameter is declared as. */
	function asTaken(owner:ScriptedAbstract, o:AbstractOperator, given:Array<Dynamic>, isTurned:Bool):Array<Dynamic> {
		var first:Int = o.isStatic ? 0 : 1;
		var from:Null<Array<Null<Expr>>> = operandsWritten(isTurned);
		return [for (i => v in given) AbstractTools.underlying((i < first || owner.isNamedBy(o.takes[i - first]) && isValueOf(owner, v)) ? v : placedAs(v, o.takes[i - first], from == null ? null : from[i], owner.impl.interp))];
	}

	/**
	 * Ends the search for an operator.
	 *
	 * @param isTurned Whether the function found takes the two operands the other way round.
	 * @return What the operands were written as, in the order the function takes them, or null.
	 */
	function operandsWritten(isTurned:Bool):Null<Array<Null<Expr>>> {
		var from:Null<Array<Null<Expr>>> = writtenAs;
		broad = 0;
		lacking = 0;
		writtenAs = null;
		return isTurned && from != null ? [from[1], from[0]] : from;
	}

	/**
	 * Asks a function that does not take the operands of an operator, which Haxe would refuse: for a value on the left, so
	 * that what is wrong with the other operand is said, except beside a number the value can be reckoned with as what lies
	 * underneath, and where the two can be compared.
	 *
	 * @param owner The abstract.
	 * @param last The function.
	 * @param op The operator.
	 * @param operands Its operands.
	 * @param at Which of them is a value of the abstract.
	 * @return The result, or `undeclared`.
	 */
	function pressed(owner:ScriptedAbstract, last:AbstractOperator, op:String, operands:Array<Dynamic>, at:Int):Dynamic {
		if (last.isBuiltin || isOwnWork(owner, last, operands) || (op == '==' || op == '!=') && isComparable(operands))
			return undeclared;

		if (at == 0)
			return (operands.length == 2 && (operands[1] is String || (Numbers.kind(operands[1]) != Numbers.NONE && owner.opens()))) ? undeclared : applyOperator(owner, last, operands, false);

		if (last.isStatic || (op != '+' && op != '*') || operands[0] is String || owner.opens() || isInside(owner.impl))
			return undeclared;

		return applyOperator(owner, last, [operands[1], operands[0]], true);
	}

	/** @return Whether one of two values becomes what the other one is, so that Haxe compares them where no function does. */
	function isComparable(operands:Array<Dynamic>):Bool {
		for (i => v in operands)
			if (v is ScriptedAbstractValue) {
				var of:ScriptedAbstract = (cast v : ScriptedAbstractValue).owner;
				if (takesOperand(of, operands, 1 - i, of.ways.self))
					return true;
			}
		return false;
	}

	/**
	 * Puts operands in the order a function takes them. The value the function is looked for by has to stand where just its
	 * abstract is declared, only the other operand is converted.
	 *
	 * @param owner The abstract declaring it.
	 * @param o The function.
	 * @param operands The operands as written.
	 * @param at Which of them is that value.
	 * @return Them, or null when it does not take them.
	 */
	function arranged(owner:ScriptedAbstract, o:AbstractOperator, operands:Array<Dynamic>, at:Int):Null<Array<Dynamic>> {
		var first:Int = o.isStatic ? 0 : 1;
		if (o.takes.length + first != operands.length)
			return null;

		if (o.commutative && o.isStatic && operands.length == 2 && !isValueOf(owner, operands[0]) && isValueOf(owner, operands[1])
			&& takesOperand(owner, operands, 1, o.takes[0]) && takesOperand(owner, operands, 0, o.takes[1]))
			return [operands[1], operands[0]];

		if (o.isStatic ? operands.length != 2 || owner.isNamedBy(o.takes[at]) : isValueOf(owner, operands[0])) {
			var taken:Bool = true;
			for (i in 0...o.takes.length)
				taken = taken && takesOperand(owner, operands, i + first, o.takes[i]);
			if (taken)
				return operands;
		}

		if (!o.commutative || operands.length != 2)
			return null;

		var taken:Bool = o.isStatic
			? takesOperand(owner, operands, 1, o.takes[0]) && takesOperand(owner, operands, 0, o.takes[1])
			: isValueOf(owner, operands[1]) && takesOperand(owner, operands, 0, o.takes[0]);
		return taken ? [operands[1], operands[0]] : null;
	}

	/**
	 * @param owner An abstract.
	 * @param v A value.
	 * @return Whether it is one of the abstract's.
	 */
	static function isValueOf(owner:ScriptedAbstract, v:Dynamic):Bool {
		return v is ScriptedAbstractValue && (cast v : ScriptedAbstractValue).owner == owner;
	}

	/** Which operands of the operator being looked for are a `Float` that is stored as an `Int`: 1 the first, 2 the second. */
	var broad:Int = 0;

	/** Which operands of the comparison being looked for are a `null` that is written down: 1 the first, 2 the second. */
	var lacking:Int = 0;

	/** @return Whether an expression is `null` itself. */
	static function isNothing(e:Null<Expr>):Bool {
		return e != null && switch (e.e) {
			case EIdent('null'): true;
			case EParent(inner) | EMeta(_, _, inner): isNothing(inner);
			case _: false;
		}
	}

	/** @return Whether an operator may be that of an abstract: an operand is a value of one, or null and declared as one. */
	inline function isServed(a:Dynamic, b:Dynamic, e1:Null<Expr>, e2:Null<Expr>):Bool {
		return a is AbstractValue || b is AbstractValue || isAbsent(a, b, e1, e2);
	}

	/** @return Whether the same goes for a comparison, where a `null` written down counts only when a function says it takes one. */
	inline function isCompared(a:Dynamic, b:Dynamic, e1:Null<Expr>, e2:Null<Expr>):Bool {
		return a is AbstractValue || b is AbstractValue
			|| ((a == null || b == null) && (ScriptedAbstract.serving || ScriptedAbstract.converting)
				&& (ScriptedAbstract.comparing || !(isNothing(e1) || isNothing(e2)))
				&& (a == null && absentOf(e1) != null || b == null && absentOf(e2) != null));
	}

	/** @return Whether an operand is null and declared as an abstract. */
	inline function isAbsent(a:Dynamic, b:Dynamic, e1:Null<Expr>, e2:Null<Expr>):Bool {
		return (a == null || b == null) && ScriptedAbstract.serving && ((a == null && absentOf(e1) != null) || (b == null && absentOf(e2) != null));
	}

	/** @return The abstract an expression is declared as, or null when it is none or `null` itself. */
	function abstractOf(e:Null<Expr>):Null<ScriptedAbstract> {
		if (e == null || isNothing(e))
			return null;

		var t:Null<CType> = declaredType(e);
		return t == null ? null : writtenIn.abstractNamed(t);
	}

	/** @return The abstract that something is of which gave null, or null when it is of none or `null` itself. */
	function absentOf(e:Null<Expr>):Null<ScriptedAbstract> {
		var t:Null<CType> = e == null || isNothing(e) ? null : absentType(e);
		return t == null ? null : writtenIn.abstractNamed(t);
	}

	/** @return The type of something that gave null: as it is declared, or as Haxe finds it. `writtenIn` knows the names in that. */
	function absentType(e:Expr):Null<CType> {
		var t:Null<CType> = declaredType(e);
		if (t == null || TypeParams.isName(t)) {
			t = typeTold(e);
			writtenIn = this;
		}
		return t;
	}

	/** @return The abstract a type names, itself or by a typedef, or null. */
	function abstractNamed(t:CType):Null<ScriptedAbstract> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): abstractNamed(inner);
			case CTPath(['Dynamic'] | ['Array'] | ['Int'] | ['Float'] | ['Bool'] | ['String'], _): null;
			case CTPath(path, _):
				var named:Dynamic = typeNamed(path.join('.'));
				if (named is ScriptedTypedef && (cast named : ScriptedTypedef).stands != null)
					(cast named : ScriptedTypedef).checker.abstractNamed((cast named : ScriptedTypedef).stands);
				else
					named is ScriptedAbstract && isReady(cast named) ? cast named : null;
			case _: null;
		}
	}

	/** @return An operand, or what stands for it while an operator is looked for when it is null and declared as an abstract. */
	function standIn(v:Dynamic, e:Null<Expr>):Dynamic {
		var of:Null<ScriptedAbstract> = v == null ? absentOf(e) : null;
		if (of == null)
			return v;

		var made:ScriptedAbstractValue = new ScriptedAbstractValue(null, of);
		made.isAbsent = true;
		return made;
	}

	/** @return A value, or what stands for it where it is null and what gave it is declared as an abstract: a function of that takes null like any other value. */
	inline function orAbsent(v:Dynamic, from:Expr):Dynamic {
		return v == null && ScriptedAbstract.serving ? reboxed(from) : v;
	}

	/**
	 * What stands for null where a member of it is asked for.
	 *
	 * @param from What gave null.
	 * @param f The field, or null for an element.
	 * @param op The operator that serves it where the abstract has no such field.
	 * @return It, or null where what gave null is not declared as an abstract that has a function for this.
	 */
	function absentIn(from:Expr, f:Null<String>, op:String):Dynamic {
		var of:Null<ScriptedAbstract> = absentOf(from);
		return of != null && (f != null && of.hasField(f) || of.ops.exists(op)) ? reboxed(from) : null;
	}

	/**
	 * Finds an inline method for where there is no object, see `Inlined`.
	 *
	 * @param from What gave null.
	 * @param f The member that is asked for.
	 * @param name The method, which is an accessor of that for a property.
	 * @return It as a function that takes the object as its first argument, or null where `from` is not known to be of a class that has such
	 *         a method.
	 */
	function aloneIn(from:Expr, f:String, name:String):Dynamic {
		if (Inlined.methods == null || !Inlined.methods.exists(name))
			return null;

		var of:Null<ScriptedClass> = classMeant(declaredType(from), f);
		if (of == null) {
			var t:Null<CType> = typeTold(from);
			writtenIn = this;
			of = classMeant(t, f);
		}
		writtenIn = this;
		return of?.aloneOf(name);
	}

	/** @return The same for a method that an abstract hands on to what lies underneath a value of it, which is null. */
	function aloneUnder(box:ScriptedAbstractValue, f:String, name:String):Dynamic {
		if (box.boxed != null || Inlined.methods == null || !Inlined.methods.exists(name) || !box.owner.passesOn(f))
			return null;

		writtenIn = box.owner.impl.interp;
		var of:Null<ScriptedClass> = classMeant(box.owner.underlying, f);
		writtenIn = this;
		return of?.aloneOf(name);
	}

	/** Calls what `aloneIn` found, with the arguments a script gives. */
	function callAlone(fun:Dynamic, args:Array<Dynamic>):Dynamic {
		writeBehind(args.length);
		return ask(null, fun, unboxed([(null : Dynamic)].concat(args)));
	}

	/**
	 * @param t A type, as `writtenIn` reads it.
	 * @param f A member that is asked for.
	 * @return The class of a script it names, or the one that an abstract it names hands the member on to, or null.
	 */
	function classMeant(t:Null<CType>, f:String):Null<ScriptedClass> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner) | CTPath(['Dynamic'], [CTNamed(_, inner)]):
				classMeant(inner, f);
			case CTPath(path, _):
				var named:Dynamic = writtenIn.typeNamed(path.length == 1 ? path[0] : path.join('.'));
				if (named is ScriptedClass)
					return cast named;
				if (named is ScriptedTypedef)
					return classMeant(writtenIn.behind(t), f);
				if (!(named is ScriptedAbstract) || !isReady(cast named) || !(cast named : ScriptedAbstract).passesOn(f))
					return null;
				writtenIn = (cast named : ScriptedAbstract).impl.interp;
				classMeant((cast named : ScriptedAbstract).underlying, f);
			case _:
				null;
		}
	}

	/** @return Whether one of the names in a chain is that of a variable whose inline accessor may run without an object. */
	static function hasInlined(e:Expr, f:String):Bool {
		return Inlined.variables.exists(f) || switch (e.e) {
			case EField(owner, name, _): hasInlined(owner, name);
			case _: false;
		}
	}

	/** @return Whether an `Int` is what a small whole `Float` is stored as, see `Numbers.isUnsure`. */
	inline function isBroad(v:Dynamic, e:Expr):Bool {
		return Numbers.kind(v) == Numbers.INT && Numbers.isUnsure(v) && isFloat(e, false);
	}

	/**
	 * @param owner The abstract declaring an operator.
	 * @param operands The operands.
	 * @param at Which of them is meant.
	 * @param t The type its function takes there.
	 * @return Whether the operand is of that type, or becomes it by itself.
	 */
	function takesOperand(owner:ScriptedAbstract, operands:Array<Dynamic>, at:Int, t:Null<CType>):Bool {
		if (t == null)
			return true;

		var v:Dynamic = operands[at];
		var told:Null<CType> = operandTold(v, at);
		if (told != null)
			return Ways.isTaken(told, owner.impl.interp.absolute(t), owner.impl.interp);

		if ((Numbers.kind(v) == Numbers.FLOAT || (broad >> at) & 1 == 1) && isWhole(owner, t))
			return false;

		if ((lacking >> at) & 1 == 1)
			return AbstractOperator.isNullable(t);
		if (v is ScriptedAbstractValue && (cast v : ScriptedAbstractValue).isAbsent)
			return isDynamicType(t) || (cast v : ScriptedAbstractValue).owner.isNamedBy(t) || (cast v : ScriptedAbstractValue).owner.becomes(t);

		if (owner.isNamedBy(t))
			return isValueOf(owner, v) || owner.accepts(v) || (v is ScriptedAbstractValue && isLeading(cast v, t, owner));

		if (isOf(v, t))
			return true;

		return v is ScriptedAbstractValue
			&& (isLeading(cast v, t, owner) || AbstractTools.leave(cast v, owner.impl.interp.absolute(t), owner.impl.interp) != AbstractTools.NOWHERE);
	}

	/**
	 * @param v A value of an abstract.
	 * @param t The type a parameter of an operator is declared with.
	 * @param owner The abstract that declares the operator.
	 * @return Whether the value becomes that by itself, which is only looked up here.
	 */
	static function isLeading(v:ScriptedAbstractValue, t:CType, owner:ScriptedAbstract):Bool {
		var reader:Interp = owner.impl.interp;
		var into:Null<ScriptedAbstract> = owner.isNamedBy(t) ? owner : null;
		return v.owner != null && Ways.between(Shapes.ofBox(v), reader.absolute(t), v.owner, v.given, into, null, reader) != null;
	}

	/** @return Whether a number is taken as this type only when it is an `Int`: that is so for `Int`, and for the abstract itself where nothing makes it from another one. */
	static function isWhole(owner:ScriptedAbstract, t:CType):Bool {
		return owner.isNamedBy(t) ? !owner.takesParts() : owner.impl.interp.isIntType(t);
	}

	/**
	 * @param v An operand of the operator being looked for.
	 * @param at Which one it is.
	 * @return The type it is written as, with full paths, which Haxe chooses among several functions by. Null where the value
	 *         tells it: that of an abstract does, and for the only function of an operator any value but one out of `Dynamic`.
	 */
	function operandTold(v:Dynamic, at:Int):Null<CType> {
		var from:Null<Expr> = writtenAs == null || v is AbstractValue ? null : writtenAs[at];
		return from == null || isNothing(from) || !(isSeveral || isReleased(from)) ? null : shownAs(v, from);
	}

	/** @return The type something is written as, with full paths, and with what its value shows where that does not say all of it. Null when it says nothing. */
	function shownAs(v:Dynamic, from:Expr):Null<CType> {
		var t:Null<CType> = fullType(from, ANYTHING);
		if (t == null || Shapes.isPlain(t) || TypeParams.isName(t))
			return null;
		return TypeParams.mentions(t) ? TypeParams.completed(t, Ways.typeOf(v)) : t;
	}

	/**
	 * Whether an operator stands in the body of its own function, between the operands that was given. Haxe refuses that,
	 * since it would never end. Here it works on the values themselves.
	 *
	 * @param owner The abstract declaring it.
	 * @param o The function.
	 * @param operands The operands.
	 * @return Whether it does.
	 */
	function isOwnWork(owner:ScriptedAbstract, o:AbstractOperator, operands:Array<Dynamic>):Bool {
		if (ownerClass != owner.impl || stack.length == 0)
			return false;

		switch (stack.first().within) {
			case SMethod(_, name) if (name == o.name):
			case _: return false;
		}

		for (operand in operands) {
			if (!(operand is AbstractValue) || (operand is ScriptedAbstractValue && (cast operand : ScriptedAbstractValue).isAbsent))
				continue;

			var given:Bool = false;
			for (name in o.names) {
				var l:Null<Variable> = slot(name);
				given = given || (l != null && l.a == operand);
			}
			if (!given)
				return false;
		}

		return true;
	}

	/**
	 * @param owner The abstract declaring the operator.
	 * @param o The function serving it.
	 * @param operands Its operands, in the order it takes them.
	 * @param isTurned Whether that is not the order they are written in.
	 * @return What it answered.
	 */
	function applyOperator(owner:ScriptedAbstract, o:AbstractOperator, operands:Array<Dynamic>, isTurned:Bool):Dynamic {
		var from:Null<Array<Null<Expr>>> = operandsWritten(isTurned);
		var args:Array<Dynamic> = [for (operand in operands) (operand is ScriptedAbstractValue && (cast operand : ScriptedAbstractValue).isAbsent) ? null : operand];
		if (!o.isStatic)
			args[0] = AbstractTools.underlying(args[0]);

		written = from;
		writtenBy = this;
		return ask(null, owner.own(o.name), args);
	}

	/**
	 * @param impl The class an abstract's functions are on.
	 * @return Whether the code running is part of it.
	 */
	public function isInside(impl:ScriptedClass):Bool {
		return running != null && running.ownerClass == impl;
	}

	/**
	 * Runs the function an abstract has for an operator, which a whole number is given to as a `Float` where it is written
	 * as one, and a null as a value of the abstract it is declared as.
	 *
	 * @param op The operator symbol.
	 * @param a The left operand.
	 * @param b The right operand.
	 * @param e1 The expression `a` came from, or null.
	 * @param e2 The expression `b` came from, or null.
	 * @return What it answered, or `undeclared`.
	 */
	function operateAsWritten(op:String, a:Dynamic, b:Dynamic, e1:Null<Expr>, e2:Null<Expr>):Dynamic {
		broad = (!Numbers.VAGUE || e1 == null || e2 == null) ? 0 : (isBroad(a, e1) ? 1 : 0) | (isBroad(b, e2) ? 2 : 0);
		writtenAs = e1 == null && e2 == null ? null : [e1, e2];
		if (a != null && b != null || !ScriptedAbstract.serving) {
			var result:Dynamic = operate(op, [a, b]);
			broad = 0;
			writtenAs = null;
			return result;
		}

		var operands:Array<Dynamic> = [standIn(a, e1), standIn(b, e2)];
		lacking = op != '==' && op != '!=' ? 0 : (isNothing(e1) ? 1 : 0) | (isNothing(e2) ? 2 : 0);
		var result:Dynamic = operate(op, operands);
		broad = 0;
		lacking = 0;
		writtenAs = null;
		return result;
	}

	/**
	 * Evaluates `a op b` where an operand is a wrapped abstract: through the abstract's `@:op` method when it
	 * declares one for this operator, otherwise on the values the operands box, which matches what an
	 * abstract with an implicit cast to its underlying type does in Haxe.
	 *
	 * @param op The operator symbol.
	 * @param a The left operand.
	 * @param b The right operand.
	 * @param e1 The expression `a` came from, where that tells the kind of a number.
	 * @param e2 The expression `b` came from.
	 * @return The operator's result.
	 */
	function abstractArith(op:String, a:Dynamic, b:Dynamic, ?e1:Expr, ?e2:Expr):Dynamic {
		var result:Dynamic = operateAsWritten(op, a, b, e1, e2);
		if (result != undeclared)
			return result;

		if (plainly != null)
			return reckoned(op);
		if (op == '+' && (a is String || b is String))
			return joinedText(a, b, e1, e2);

		return reckon(op, AbstractTools.underlying(a), AbstractTools.underlying(b));
	}

	/** @return What an operator gives that a function without a body serves, as `plainly` and `builtin` tell. */
	function reckoned(op:String):Dynamic {
		var made:Null<ScriptedAbstract> = builtin;
		var raw:Dynamic = reckon(op, plainly[0], plainly[1]);
		return made == null ? raw : made.boxOf(raw);
	}

	/** @return What an operator that is no comparison gives for two values that are none of an abstract. */
	function reckon(op:String, l:Dynamic, r:Dynamic):Dynamic {
		return switch (op) {
			case "+": numAdd(l, r);
			case "-": numSub(l, r);
			case "*": numMul(l, r);
			case "/": numDiv(l, r);
			case "%": numMod(l, r);
			case "&": Numbers.toBits(l) & Numbers.toBits(r);
			case "|": Numbers.toBits(l) | Numbers.toBits(r);
			case "^": Numbers.toBits(l) ^ Numbers.toBits(r);
			case "<<": Numbers.toBits(l) << Numbers.toBits(r);
			case ">>": Numbers.toBits(l) >> Numbers.toBits(r);
			default: Numbers.toBits(l) >>> Numbers.toBits(r);
		}
	}

	/** @return What a value adds to a text. */
	static function textOf(v:Dynamic):String {
		return (v is ScriptedAbstractValue) ? (cast v : ScriptedAbstractValue).asText() : Std.string(v);
	}

	/**
	 * @param v A value.
	 * @param from What gave it, or null.
	 * @return What it adds to a text. Of null a conversion to `String` says that, where what gave it is declared as an
	 *         abstract that has one and no `toString`.
	 */
	function textFrom(v:Dynamic, from:Null<Expr>):String {
		if (v != null)
			return textOf(v);
		var of:Null<ScriptedAbstract> = ScriptedAbstract.converting ? absentOf(from) : null;
		var made:Dynamic = of == null || of.hasField('toString') ? null : AbstractTools.openTo(new ScriptedAbstractValue(null, of), 'String');
		return made ?? 'null';
	}

	/** @return What null becomes where `Dynamic` is wanted, which a function of the abstract that what gave it is declared as may say. */
	function asAnything(from:Expr):Dynamic {
		var of:Null<ScriptedAbstract> = ScriptedAbstract.converting ? absentOf(from) : null;
		var way:Null<Way> = of == null || of.hasField('toString') ? null : of.wayToAny();
		return way == null ? null : of.callField(null, way.by, []);
	}

	/** @return Two values joined to a text. Beside something declared `Dynamic` a value of an abstract is what lies underneath. */
	function joinedText(a:Dynamic, b:Dynamic, e1:Null<Expr>, e2:Null<Expr>):String {
		if (e1 != null && e2 != null && (a == null || b == null || a is AbstractValue || b is AbstractValue) && (isDynamic(e1) || isDynamic(e2)))
			return Std.string(AbstractTools.underlying(a)) + Std.string(AbstractTools.underlying(b));
		return textFrom(a, e1) + textFrom(b, e2);
	}

	/**
	 * Orders a wrapped abstract against another value, through the abstract's `@:op` method when it
	 * declares one for this operator and otherwise on the values the operands box. Comparing the
	 * wrappers themselves would order them by identity.
	 *
	 * @param op The operator symbol.
	 * @param a The left operand.
	 * @param b The right operand.
	 * @param e1 The expression `a` came from.
	 * @param e2 The expression `b` came from.
	 * @return The comparison's result, or whatever the abstract's method answers.
	 */
	function abstractCmp(op:String, a:Dynamic, b:Dynamic, e1:Expr, e2:Expr):Dynamic {
		var result:Dynamic = operateAsWritten(op, a, b, e1, e2);
		if (result != undeclared)
			return result;

		var l:Dynamic = plainly == null ? AbstractTools.underlying(a) : plainly[0];
		var r:Dynamic = plainly == null ? AbstractTools.underlying(b) : plainly[1];
		return switch (op) {
			case ">": isGreater(l, r);
			case "<": isLess(l, r);
			case ">=": isAtLeast(l, r);
			default: isAtMost(l, r);
		}
	}

	/**
	 * Whether two values are numbers to be compared as such: compared as they are, HashLink finds a NaN equal to itself
	 * and less than any number.
	 *
	 * @param a The left operand.
	 * @param b The right operand.
	 * @return Whether both are numbers, and never off HashLink.
	 */
	static inline function asNumbers(a:Dynamic, b:Dynamic):Bool {
		return #if hl Numbers.kind(a) != Numbers.NONE && Numbers.kind(b) != Numbers.NONE #else false #end;
	}

	/** @return The same for which of them comes first, where null is 0 beside a number on HashLink. */
	static inline function inOrder(a:Dynamic, b:Dynamic):Bool {
		return #if hl Numbers.areOrdered(a, b) #else false #end;
	}

	/** @return Whether two values are both whole numbers. */
	static inline function areWhole(a:Dynamic, b:Dynamic):Bool {
		return Numbers.kind(a) == Numbers.INT && Numbers.kind(b) == Numbers.INT;
	}

	/** @return Whether `a < b`. */
	static inline function isLess(a:Dynamic, b:Dynamic):Bool {
		return inOrder(a, b) ? (a : Float) < (b : Float) : a < b;
	}

	/** @return Whether `a > b`. */
	static inline function isGreater(a:Dynamic, b:Dynamic):Bool {
		return inOrder(a, b) ? (a : Float) > (b : Float) : a > b;
	}

	/** @return Whether `a <= b`. */
	static inline function isAtMost(a:Dynamic, b:Dynamic):Bool {
		return inOrder(a, b) ? (a : Float) <= (b : Float) : a <= b;
	}

	/** @return Whether `a >= b`. */
	static inline function isAtLeast(a:Dynamic, b:Dynamic):Bool {
		return inOrder(a, b) ? (a : Float) >= (b : Float) : a >= b;
	}

	/**
	 * Applies a unary operator to a wrapped abstract, through its `@:op` method when it declares one
	 * and otherwise to the value it boxes.
	 *
	 * @param op The operator symbol, prefixed with `u` to keep it apart from the binary operator
	 *           sharing the same symbol.
	 * @param v The operand.
	 * @return The operator's result.
	 */
	function abstractUnop(op:String, v:Dynamic):Dynamic {
		var result:Dynamic = operate(op, [v]);
		if (result != undeclared)
			return result;

		var made:Null<ScriptedAbstract> = builtin;
		var u:Dynamic = AbstractTools.underlying(v);
		var raw:Dynamic = switch (op) {
			case "u!": !Numbers.holds(u);
			case "u~": ~Numbers.toBits(u);
			default: Numbers.kind(u) == Numbers.INT ? (-(u : Int) : Dynamic) : (-(u : Float) : Dynamic);
		}

		return made == null ? raw : made.boxOf(raw);
	}

	/**
	 * Reads an element from a wrapped abstract through its `@:arrayAccess` getter.
	 *
	 * @param a The abstract.
	 * @param index The element key.
	 * @return The element, or null when the abstract declares no getter.
	 */
	function abstractGetIndex(a:Dynamic, index:Dynamic):Dynamic {
		var result:Dynamic = operate("[]", [a, index]);
		if (result != undeclared)
			return result;

		var under:Null<ScriptedAbstractValue> = a is ScriptedAbstractValue ? (cast a : ScriptedAbstractValue).below() : null;
		if (under != null)
			return abstractGetIndex(under, index);

		var held:Dynamic = AbstractTools.underlying(a);
		return (held is Array || isMap(held)) ? readElement(held, AbstractTools.underlying(index)) : null;
	}

	/**
	 * Writes an element into a wrapped abstract through its `@:arrayAccess` setter.
	 *
	 * @param a The abstract.
	 * @param index The element key.
	 * @param v The value to write.
	 * @return The written value.
	 */
	function abstractSetIndex(a:Dynamic, index:Dynamic, v:Dynamic):Dynamic {
		var result:Dynamic = operate("[]=", [a, index, v]);
		if (result != undeclared)
			return result == null ? v : result;

		var under:Null<ScriptedAbstractValue> = a is ScriptedAbstractValue ? (cast a : ScriptedAbstractValue).below() : null;
		if (under != null)
			return abstractSetIndex(under, index, v);

		var held:Dynamic = AbstractTools.underlying(a);
		return (held is Array || isMap(held)) ? writeElement(held, AbstractTools.underlying(index), v) : v;
	}

	/**
	 * Compares a wrapped abstract for equality, through its `@:op(A == B)` method when it declares
	 * one and otherwise on the values the operands box. Comparing the wrappers themselves would
	 * compare identity, which reports equal values as different.
	 *
	 * @param a The left operand.
	 * @param b The right operand.
	 * @param e1 The expression `a` came from, when they are written as such.
	 * @param e2 The expression `b` came from.
	 * @return Whether the operands are equal, or whatever the abstract's method answers.
	 */
	function abstractEq(a:Dynamic, b:Dynamic, ?e1:Expr, ?e2:Expr):Dynamic {
		a = asKnown(a, e1);
		b = asKnown(b, e2);
		if (a != null && b != null && !(a is AbstractValue || b is AbstractValue))
			return eqValues(a, b);

		plainly = null;
		var result:Dynamic = (e1 == null && (a == null || b == null)) ? undeclared : operateAsWritten("==", a, b, e1, e2);
		if (result != undeclared)
			return result;
		if (plainly != null)
			return eqValues(plainly[0], plainly[1]);

		return equalUnderneath(a, b, e1, e2);
	}

	/**
	 * @param a The left operand.
	 * @param b The right operand.
	 * @param e1 The expression `a` came from, or null.
	 * @param e2 The expression `b` came from, or null.
	 * @return Whether they are equal where no operator says so: the left one as what the right one is where it becomes that,
	 *         else the right one as what the left one is.
	 */
	function equalUnderneath(a:Dynamic, b:Dynamic, e1:Null<Expr>, e2:Null<Expr>):Bool {
		var isAlike:Bool = a is ScriptedAbstractValue && b is ScriptedAbstractValue && (cast a : ScriptedAbstractValue).owner == (cast b : ScriptedAbstractValue).owner;
		if (!isAlike && e1 != null && e2 != null && !isNothing(e1) && !isNothing(e2)) {
			var x:Null<CType> = operandType(a, e1);
			var y:Null<CType> = x == null ? null : operandType(b, e2);
			if (y != null) {
				var made:Dynamic = facing(a, x, y);
				if (made != AbstractTools.NOWHERE)
					return eqValues(AbstractTools.underlying(made), AbstractTools.underlying(b));
				made = facing(b, y, x);
				if (made != AbstractTools.NOWHERE)
					return eqValues(AbstractTools.underlying(a), AbstractTools.underlying(made));
			}
		}

		return eqValues(AbstractTools.underlying(a), AbstractTools.underlying(b));
	}

	/** @return The type an operand is declared as, or the one it shows where nothing says that. */
	function operandType(v:Dynamic, e:Expr):Null<CType> {
		if (v is AbstractValue)
			return Shapes.ofBox(v);
		return Ways.opened(shownAs(v, e) ?? literalType(e) ?? numbersIn(e) ?? Ways.typeOf(v), this);
	}

	/**
	 * @param v One side of a comparison.
	 * @param from Its type.
	 * @param to The type of the other side.
	 * @return What Haxe makes of it to compare it with the other, or `AbstractTools.NOWHERE` where it is not taken for that.
	 */
	function facing(v:Dynamic, from:CType, to:CType):Dynamic {
		var out:Null<ScriptedAbstract> = abstractNamed(from);
		var into:Null<ScriptedAbstract> = abstractNamed(to);
		if (out == into)
			return v;

		if (isAnyType(from) || isAnyType(to))
			return v;

		var isAny:Bool = isDynamicType(from) || isDynamicType(to);
		var way:Null<Way> = if (isAny) isDynamicType(from) ? into.wayFromAny() : out.wayToAny(); else
			Ways.between(from, to, out, givenBeside(from), into, givenBeside(to), this);
		if (way == null)
			return isAny ? v : (v is ScriptedAbstractValue && into == null ? AbstractTools.leave(cast v, to, this) : AbstractTools.NOWHERE);
		if (way.by == null)
			return v;
		return way.owner == into ? into.convert(way.by, v) : out.callField(AbstractTools.underlying(v), way.by, []);
	}

	/**
	 * Compares two values with `!=`, which an abstract declares on its own: in Haxe `@:op(A == B)` says nothing about it.
	 *
	 * @param a The left operand.
	 * @param b The right operand.
	 * @param e1 The expression `a` came from.
	 * @param e2 The expression `b` came from.
	 * @return Whether they differ, or whatever the abstract's method answers.
	 */
	function unequal(a:Dynamic, b:Dynamic, e1:Expr, e2:Expr):Dynamic {
		if (isCompared(a, b, e1, e2)) {
			a = asKnown(a, e1);
			b = asKnown(b, e2);
			if (a != null && b != null && !(a is AbstractValue || b is AbstractValue))
				return !eqValues(a, b);

			var result:Dynamic = operateAsWritten("!=", a, b, e1, e2);
			if (result != undeclared)
				return result;
			return plainly == null ? !equalUnderneath(a, b, e1, e2) : !eqValues(plainly[0], plainly[1]);
		}

		return !eqValues(a, b);
	}

	/**
	 * Adds two values with Haxe semantics: String concatenation when either side is a String,
	 * otherwise numeric addition promoted like `numArith` (`Int + Int` stays `Int`).
	 *
	 * **`Int + Int` wraps, which is what Haxe does.** It used to widen to `Float` when the sum did
	 * not fit, on the reasoning that a script which never wrote `Int` should not have a value quietly
	 * corrupted. Two things were wrong with that. It is not what the same source compiled by Haxe
	 * produces, so a script moved between the two changes answer; and it was not even consistent
	 * here, because the widening turns on a `Float` comparison that eval answers differently from
	 * hxcpp, so the interpreter wrapped on one target and widened on another. A script has to get one
	 * answer, and the only defensible one is Haxe's.
	 *
	 * @param a The left operand.
	 * @param b The right operand.
	 * @return The concatenated string or the promoted numeric sum.
	 */
	function numAdd(a:Dynamic, b:Dynamic, ?e1:Expr, ?e2:Expr):Dynamic {
		var left:Int = Numbers.kind(a);
		var right:Int = Numbers.kind(b);
		if (left == Numbers.INT && right == Numbers.INT)
			return (a : Int) + (b : Int);
		if (left == Numbers.NONE || right == Numbers.NONE) {
			if (a is AbstractValue || b is AbstractValue)
				return abstractArith("+", a, b, e1, e2);
			if (a is String || b is String)
				return Std.string(a) + Std.string(b);
		}
		var sum:Float = (a : Float) + (b : Float);
		return Numbers.isBeyond(sum) && e1 != null && isHashed(e1) ? Numbers.addBits(a, b) : sum;
	}

	/**
	 * Whether adding two `Int`s carried past the width.
	 *
	 * @param x The left operand.
	 * @param y The right operand.
	 * @param sum What the wrapped operation produced.
	 * @return Whether the true result is outside `Int`.
	 */
	inline function overflowed(x:Int, y:Int, sum:Int):Bool {
		return ((x ^ sum) & (y ^ sum)) < 0;
	}

	/**
	 * Subtracts with Haxe numeric promotion, wrapping on overflow for the reasons `numAdd` gives.
	 *
	 * @param a The left operand.
	 * @param b The right operand.
	 * @return `Int` when both operands are `Int`, otherwise `Float`.
	 */
	function numSub(a:Dynamic, b:Dynamic, ?e1:Expr, ?e2:Expr):Dynamic {
		var left:Int = Numbers.kind(a);
		var right:Int = Numbers.kind(b);
		if (left == Numbers.INT && right == Numbers.INT)
			return (a : Int) - (b : Int);
		if ((left == Numbers.NONE || right == Numbers.NONE) && (a is AbstractValue || b is AbstractValue))
			return abstractArith("-", a, b, e1, e2);
		var gap:Float = (a : Float) - (b : Float);
		return Numbers.isBeyond(gap) && e1 != null && isHashed(e1) ? Numbers.subBits(a, b) : gap;
	}

	/**
	 * Adds, asking what the operands were declared as only when the result carried.
	 *
	 * The annotations are what decide whether an overflow wraps or promotes, and reading them costs a
	 * lookup per operand. Doing that on every addition to answer a question that almost never comes
	 * up would be paying for the exception in the common case, so the wrapped result is computed
	 * first and the declarations are consulted only when it is not the whole answer.
	 *
	 * @param e1 The left operand's expression.
	 * @param e2 The right operand's expression.
	 * @param by What is wanted of both, or null.
	 * @return The sum.
	 */
	function addExpr(e1:Expr, e2:Expr, by:Null<CType>):Dynamic {
		var a:Dynamic = expr(e1, by);
		return addValues(a, expr(e2, by), e1, e2);
	}

	/**
	 * Adds two values already in hand, promoting a carry when either side is not known to be an `Int`.
	 *
	 * @param a The left value.
	 * @param b The right value.
	 * @param e1 The expression `a` came from, asked only on a carry.
	 * @param e2 The expression `b` came from, asked only on a carry.
	 * @return The sum.
	 */
	function addValues(a:Dynamic, b:Dynamic, e1:Expr, e2:Expr):Dynamic {
		if (Numbers.kind(a) == Numbers.INT && Numbers.kind(b) == Numbers.INT) {
			var x:Int = a;
			var y:Int = b;
			var sum:Int = x + y;

			if (overflowed(x, y, sum) && isEitherFloat(e1, e2, x, y))
				return x * 1.0 + y * 1.0;

			return sum;
		}

		a = asKnown(a, e1);
		b = asKnown(b, e2);
		if (a == null || b == null) {
			if (isServed(a, b, e1, e2)) {
				var made:Dynamic = operateAsWritten("+", a, b, e1, e2);
				if (made != undeclared)
					return made;
				if (plainly != null)
					return reckoned('+');
			}
			if (a is String || b is String || isText(e1) || isText(e2))
				return joinedText(a, b, e1, e2);
		}

		return numAdd(a, b, e1, e2);
	}

	/** @return Whether an abstract is computed with something whose kind only the source text can tell. */
	inline function isVague(a:Dynamic, b:Dynamic):Bool {
		return Numbers.VAGUE && (a is AbstractValue || b is AbstractValue);
	}

	/**
	 * Subtracts, on the same terms `addExpr` gives.
	 *
	 * @param e1 The left operand's expression.
	 * @param e2 The right operand's expression.
	 * @param by What is wanted of both, or null.
	 * @return The difference.
	 */
	function subExpr(e1:Expr, e2:Expr, by:Null<CType>):Dynamic {
		var a:Dynamic = expr(e1, by);
		return subValues(a, expr(e2, by), e1, e2);
	}

	/**
	 * Subtracts two values already in hand, on the same terms `addValues` gives.
	 *
	 * @param a The left value.
	 * @param b The right value.
	 * @param e1 The expression `a` came from, asked only on a carry.
	 * @param e2 The expression `b` came from, asked only on a carry.
	 * @return The difference.
	 */
	function subValues(a:Dynamic, b:Dynamic, e1:Expr, e2:Expr):Dynamic {
		if (Numbers.kind(a) == Numbers.INT && Numbers.kind(b) == Numbers.INT) {
			var x:Int = a;
			var y:Int = b;
			var diff:Int = x - y;

			if (((x ^ y) & (x ^ diff)) < 0 && isEitherFloat(e1, e2, x, y))
				return x * 1.0 - y * 1.0;

			return diff;
		}

		return (isVague(a, b) || isAbsent(a, b, e1, e2)) ? abstractArith("-", a, b, e1, e2) : numSub(a, b, e1, e2);
	}

	/**
	 * Multiplies two values already in hand, on the same terms `addValues` gives.
	 *
	 * @param a The left value.
	 * @param b The right value.
	 * @param e1 The expression `a` came from, asked only on a carry.
	 * @param e2 The expression `b` came from, asked only on a carry.
	 * @return The product.
	 */
	function multiplyValues(a:Dynamic, b:Dynamic, e1:Expr, e2:Expr):Dynamic {
		if (Numbers.kind(a) == Numbers.INT && Numbers.kind(b) == Numbers.INT) {
			var x:Int = a;
			var y:Int = b;
			var product:Int = x * y;
			var whole:Float = x * 1.0 * y;

			if (whole != product && isEitherFloat(e1, e2, x, y))
				return whole;
			if (product == 0 && (x < 0 || y < 0) && isAnyFloat(e1, e2))
				return whole;

			return product;
		}

		return (isVague(a, b) || isAbsent(a, b, e1, e2)) ? abstractArith("*", a, b, e1, e2) : numMul(a, b, e1, e2);
	}

	/**
	 * Whether one of two numbers stored as an `Int` is a `Float` to Haxe, so that their result does not wrap.
	 *
	 * Asked only when an operation carried past `Int`: the values do not tell on every target, see `Numbers.isUnsure`,
	 * and what the operands were written as costs a look at the variables they name.
	 *
	 * @param e1 The left operand's expression.
	 * @param e2 The right operand's expression.
	 * @param x The left value.
	 * @param y The right value.
	 * @return Whether to compute in `Float`.
	 */
	function isEitherFloat(e1:Expr, e2:Expr, x:Int, y:Int):Bool {
		return isAnyFloat(e1, e2)
			|| Numbers.VAGUE && (Numbers.isUnsure(x) && isFloat(e1, true) || Numbers.isUnsure(y) && isFloat(e2, true)) && !isKeptWhole(e1);
	}

	/** @return Whether one of two numbers is a `Float` to Haxe. */
	function isAnyFloat(e1:Expr, e2:Expr):Bool {
		return (isFloat(e1, false) || isFloat(e2, false)) && !isHashed(e1) || goesPast(e1);
	}

	/** What `Environment.wrapping` is for a script that is in none. */
	var wrapped:Null<Wrapping> = null;

	/** @return What tells which calculations wrap that Haxe makes a `Float` of. */
	inline function wrapping():Wrapping {
		return environment != null ? environment.wrapping() : (wrapped ??= new Wrapping(null));
	}

	/**
	 * Whether Haxe makes a `Float` of a calculation by all that is written, though it is one of whole numbers: an `Int` was put where a
	 * `Float` is declared, or it comes out of `Dynamic`. That is worked out once.
	 *
	 * @param e What is calculated with, the first of two.
	 * @param at Where that is written, when it is known.
	 * @return It.
	 */
	public function goesPast(e:Expr, ?at:Spot):Bool {
		var by:Wrapping = wrapping();
		return by.past.get(e) ?? by.find(e, at ?? placeOf(e), this, viewed ?? ownerClass);
	}

	/**
	 * Whether a calculation with a declared `Float` goes between bits, by its first operand. Haxe refuses that, so a script that does it means
	 * whole numbers, which wrap. That is worked out once.
	 */
	public function isHashed(e:Expr, ?at:Spot):Bool {
		var by:Wrapping = wrapping();
		return by.hashed.get(e) ?? by.detect(e, at ?? placeOf(e), this, viewed ?? ownerClass);
	}

	/** @return Whether a calculation goes where Haxe takes whole numbers alone, so that a script that does it with something else means one that wraps. */
	function isKeptWhole(e:Expr):Bool {
		var by:Wrapping = wrapping();
		return by.kept.get(e) ?? by.seek(e, placeOf(e), this, viewed ?? ownerClass);
	}

	/**
	 * Counts a number up or down, which goes past what an `Int` holds where Haxe has a `Float`.
	 *
	 * @param v The number.
	 * @param by What is added to it, 1 or -1.
	 * @param from Where it was read.
	 * @return The next one.
	 */
	function stepped(v:Dynamic, by:Int, from:Expr):Dynamic {
		if (Numbers.kind(v) != Numbers.INT)
			return Numbers.kind(v) == Numbers.FLOAT ? numAdd(v, by, from) : numAdd(v, by);

		var x:Int = v;
		var next:Int = x + by;
		return overflowed(x, by, next) && isAnyFloat(from, from) ? (x * 1.0 + by : Dynamic) : next;
	}

	/** @return A number the other way around as a `Float`, or its bits where these alone are wanted, see `isHashed`. */
	function negated(v:Float, from:Expr):Float {
		return Numbers.isBeyond(-v) && isHashed(from) ? Numbers.subBits(0, v) : -v;
	}

	/**
	 * Whether Haxe types an expression as `Float`, as far as that shows without evaluating it.
	 *
	 * @param e The expression.
	 * @param unknown What to answer for a field nothing here knows the type of.
	 * @return Whether it does.
	 */
	function isFloat(e:Expr, unknown:Bool):Bool {
		return switch (e.e) {
			case EConst(CFloat(_)) | EBinop('/', _, _): true;
			case EParent(inner) | EMeta(_, _, inner) | EUnop(_, _, inner): isFloat(inner, unknown);
			case ECheckType(_, t): isFloatType(t);
			case ECast(inner, t): t == null ? isFloat(inner, unknown) : isFloatType(t);
			case EBinop('+' | '-' | '*' | '%' | '=' | '??', left, right): isFloat(left, unknown) || isFloat(right, unknown);
			case ETernary(_, left, right): isFloat(left, unknown) || isFloat(right, unknown);
			case EIf(_, left, right): isFloat(left, unknown) || (right != null && isFloat(right, unknown));
			case EBlock(list): list.length > 0 && isFloat(list[list.length - 1], unknown);
			case EIdent(id): isFloatName(id, unknown);
			case EField(owner, f, _): fieldWidens(e, owner, f, unknown);
			case EArray(_, _):
				var t:Null<CType> = countedType(e);
				writtenIn.isFloatType(t);
			case ECall(callee, _): isFloatResult(callee);
			case _: false;
		}
	}

	/**
	 * @param id A bare name.
	 * @param unknown What to answer for a field of the compiled base, whose type nothing here knows.
	 * @return Whether Haxe types it as `Float`.
	 */
	function isFloatName(id:String, unknown:Bool):Bool {
		var l:Null<Variable> = slot(id);
		if (l != null)
			return promoting(l);

		return unknown && hosted != null && hosted.exists(id);
	}

	/**
	 * @param callee What is called.
	 * @return Whether it is declared to answer a `Float`.
	 */
	function isFloatResult(callee:Expr):Bool {
		return switch (ExprTools.expr(callee)) {
			case EField({e: EIdent('Math')}, f):
				switch (f) {
					case 'floor' | 'ceil' | 'round' | 'isNaN' | 'isFinite': false;
					case _: true;
				}

			case _:
				var t:Null<CType> = countedType(callee, true);
				writtenIn.isFloatType(t);
		}
	}

	/** @return Whether a type is `Float`, one that may be null and a typedef of it included. */
	inline function isFloatType(t:Null<CType>):Bool {
		return isNumberType(t, 'Float');
	}

	/** @return Whether a type is `Int`, one that may be null and a typedef of it included. */
	inline function isIntType(t:Null<CType>):Bool {
		return isNumberType(t, 'Int');
	}

	/** @return Whether a type is one of the two of numbers, one that may be null and a typedef of it included. */
	function isNumberType(t:Null<CType>, name:String):Bool {
		return switch (t) {
			case null | CTPath(['Bool'] | ['String'] | ['Dynamic'] | ['Array'] | ['Map'], _): false;
			case CTPath(['Int'], _): name == 'Int';
			case CTPath(['Float'], _): name == 'Float' && !Origin.isPart(t);
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner): isNumberType(inner, name);
			case CTPath(path, _):
				var named:Dynamic = typeNamed(path.length == 1 ? path[0] : path.join('.'));
				var meant:Null<ScriptedTypedef> = named is ScriptedTypedef ? cast named : null;
				meant != null && meant.stands != null && meant.checker.isNumberType(meant.stands, name);
			case _: false;
		}
	}

	/**
	 * The type of what a literal makes, as far as it says which numbers are in it.
	 *
	 * @param e The literal.
	 * @return The type, with only the fields known of a structure, or null when it says nothing.
	 */
	function literalType(e:Expr):Null<CType> {
		switch (ExprTools.expr(e)) {
			case EObject(fields):
				var known:Array<{name:String, t:CType, ?meta:Metadata}> = [];
				for (field in fields) {
					var t:Null<CType> = literalType(field.e);
					if (t != null)
						known.push({name: field.name, t: t});
				}
				return known.length == 0 ? null : CTAnon(known);

			case EArrayDecl(items):
				var isMap:Bool = false;
				var held:Null<CType> = null;
				for (item in items) {
					var value:Expr = switch (ExprTools.expr(item)) {
						case EBinop('=>', _, given):
							isMap = true;
							given;
						case _: item;
					}
					var t:Null<CType> = literalType(value);
					if (held == null || isFloatType(t))
						held = t;
				}
				return held == null ? null : (isMap ? CTPath(['Map'], [CTPath(['Dynamic'], null), held]) : CTPath(['Array'], [held]));

			case EFunction(params, _, _, ret, _):
				return ret == null ? null : CTFun([for (p in params) p.t ?? CTPath(['Dynamic'], null)], ret);

			case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body) | EIf(_, body, null):
				return literalType(body);

			case EConst(CInt(_)):
				return CTPath(['Int'], null);

			case EConst(CString(_)):
				return null;

			case _:
				if (isFloat(e, false))
					return CTPath(['Float'], null);
				return switch (countedType(e)) {
					case CTPath(['Int'], _): CTPath(['Int'], null);
					case _: null;
				}
		}
	}

	/**
	 * @param e An expression.
	 * @param isCalled Whether that is called, and what it gives is asked about.
	 * @return The type `declaredType` or `resultType` tells, with what the literals say that variables began with of the numbers in them. That
	 *         tells how these are calculated with and nothing else.
	 */
	function countedType(e:Expr, isCalled:Bool = false):Null<CType> {
		if (!Numbers.VAGUE)
			return isCalled ? resultType(e) : declaredType(e);

		var was:Bool = Shapes.isCounting;
		Shapes.isCounting = true;
		var t:Null<CType> = try isCalled ? resultType(e) : declaredType(e) catch (failure:Dynamic) {
			Shapes.isCounting = was;
			throw failure;
		}
		Shapes.isCounting = was;
		return t;
	}

	/** @return What the literal a variable began with says of the numbers in it, with full paths, where nothing else tells the type of that, else null. */
	function numbersIn(e:Expr):Null<CType> {
		if (!Numbers.VAGUE || declaredType(e) != null)
			return null;
		var t:Null<CType> = countedType(e);
		return t == null ? null : writtenIn.absolute(t);
	}

	/** @return Whether what something holds that is walked is a `Float` by the literal it began with. */
	function isHoldingFloats(e:Expr):Bool {
		if (!Numbers.VAGUE)
			return false;
		var t:Null<CType> = countedType(e);
		return writtenIn.isFloatType(writtenIn.elementBehind(t));
	}

	/** What a variable is noted as that starts with what a literal of this module makes, by the literal. */
	var literals:Null<haxe.ds.ObjectMap<Expr, Int>> = null;

	/**
	 * Notes on a variable what `literalType` says of the literal it starts with.
	 *
	 * @param l The variable.
	 * @param e The literal.
	 * @param key What it is known by, the literal itself where there is one.
	 */
	function noteLiteral(l:Variable, e:Expr, key:Expr):Void {
		literals ??= new haxe.ds.ObjectMap();
		var state:Null<Int> = literals.get(key);
		if (state == null) {
			var t:Null<CType> = literalType(e);
			state = t == null ? -1 : Shapes.stateOfNumbers(t);
			literals.set(key, state);
		}

		if (l.t == null && l.castState == -1)
			l.castState = state;
		else if (l.t == null && state != -1)
			Shapes.join(l, state);
	}

	/**
	 * @param e An expression.
	 * @return Whether it is a `String` by what is written, which a null one keeps being: `null + 1` is then a text.
	 */
	function isText(e:Expr):Bool {
		return isTextType(declaredType(e)) || isTextType(typeTold(e));
	}

	static function isTextType(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['String'], _) | CTPath(['Null'], [CTPath(['String'], _)]): true;
			case _: false;
		}
	}

	/** What the value being converted to a declared type was written as, for `isUnchecked`. Null when nothing says so. */
	static var converting:Null<Expr> = null;

	/** The interpreter whose code wrote it. */
	static var convertingFrom:Null<Interp> = null;

	/** The arguments of the call being made as they were written, until the function called takes them. Null for one that is not. */
	static var written:Null<Array<Null<Expr>>> = null;

	/** The interpreter whose code wrote them. */
	static var writtenBy:Null<Interp> = null;

	/** The written arguments of the function whose parameters are being bound, null outside that. */
	var arriving:Null<Array<Null<Expr>>> = null;

	/** Which of them is being bound. */
	var arrivingAt:Int = 0;

	/** The interpreter whose code wrote them. */
	var arrivingFrom:Null<Interp> = null;

	/** Whether what is converted comes out of `Dynamic` in any case, see `releasedAs`. */
	var isReleasing:Bool = false;

	/**
	 * Whether the value being converted comes from something declared `Dynamic`, which Haxe takes for a value of any
	 * type. Asked only of a value that does not fit.
	 */
	function isUnchecked():Bool {
		return isReleasing || (converting != null ? convertingFrom.isReleased(converting) : arriving != null && isArgumentUnchecked(arrivingAt));
	}

	/** @return Whether the value being converted was given by something that is of a type parameter where that is written, whatever it stands for. */
	function isBareGiven():Bool {
		var given:Null<Expr> = converting != null || arriving == null ? null : arriving[arrivingAt];
		return given != null && arrivingFrom != null && arrivingFrom.isOpenThere(given);
	}

	/** @return Whether something is of a type parameter where it is written, whatever that stands for. */
	function isOpenThere(e:Expr):Bool {
		var at:Null<Spot> = TypeParams.any ? placeOf(e) : null;
		return at != null && TypeParams.isName(Origin.solid(telling(at).of(at)));
	}

	/** @return Whether an expression is declared as `Dynamic`, or is that by all that is written, or reads what may hold such a value. */
	function isFromDynamic(e:Expr):Bool {
		return isDynamic(e) || isDynamicType(typeTold(e)) || isGivenAnything(e);
	}

	/** @return Whether a value out of `Dynamic` may be read there that is not of the type Haxe has for it, see `Origin.isGivenAnything`. */
	function isGivenAnything(e:Expr):Bool {
		var at:Null<Spot> = Origin.isBrought(e) ? placeOf(e) : null;
		return at != null && telling(at).isGivenAnything(at);
	}

	/**
	 * @param v A value out of `Dynamic`.
	 * @param t What it has to be, as it is written in this module.
	 * @return It as that. A number or a truth value becomes another one, and anything else a text.
	 */
	public function releasedAs(v:Dynamic, t:CType):Dynamic {
		var was:Bool = isReleasing;
		isReleasing = true;
		var made:Dynamic = try tryCast(v, t) catch (e:Dynamic) {
			isReleasing = was;
			throw e;
		}
		isReleasing = was;
		return made;
	}

	/**
	 * @param from What `sourceType` says of the value being converted.
	 * @return Whether it comes from something of the type `Any`, by that or by all that is written.
	 */
	function isFromAny(from:Null<CType>):Bool {
		if (isAnyType(from))
			return true;
		#if target.static
		if (from == null || isShown || TypeParams.mentions(from)) {
			var given:Null<Expr> = converting ?? (arriving == null ? null : arriving[arrivingAt]);
			var reader:Null<Interp> = converting == null ? arrivingFrom : convertingFrom;
			return given != null && reader != null && isAnyType(reader.typeTold(given));
		}
		#end
		return false;
	}

	/** @return Whether the value being converted was written as a `cast` that names no type. */
	function isBareCast():Bool {
		var given:Null<Expr> = converting ?? (arriving == null ? null : arriving[arrivingAt]);
		return given != null && ExprTools.expr(given).match(ECast(_, null));
	}

	/** Whether the type of a variable that was asked for last is one that only its value tells. */
	static var isShown:Bool = false;

	/** @return Whether nothing declares the type `sourceType` found: that of a structure that is written there or in a variable without a type. */
	function isLiteral():Bool {
		var given:Null<Expr> = converting ?? (arriving == null ? null : arriving[arrivingAt]);
		return isShown || given != null && ExprTools.expr(given).match(EObject(_));
	}

	/**
	 * @param v The value being converted.
	 * @param t What `sourceType` says of it.
	 * @return That with what the value shows of it, or null where it is not of such a type.
	 */
	function shownBy(v:Dynamic, t:Null<CType>):Null<CType> {
		if (t == null || !isOf(v, t))
			return null;
		return TypeParams.mentions(t) ? TypeParams.completed(t, Ways.typeOf(v)) : t;
	}

	/**
	 * @param wanted What it is converted to, for a function that is written there.
	 * @return The type the value being converted is declared with where it was written, with full paths, or null.
	 */
	function sourceType(?wanted:CType):Null<CType> {
		isShown = false;
		if (converting != null)
			return convertingFrom.fullType(converting, wanted == null ? null : absolute(wanted));

		var given:Null<Expr> = (arriving == null) ? null : arriving[arrivingAt];
		if (given == null || arrivingFrom == null)
			return null;
		if (wanted != null)
			wanted = absolute(wanted);
		if (arrivingFrom != this)
			return arrivingFrom.fullType(given, wanted);

		var below:Null<StackFrame> = stack.stack[1];
		if (below == null)
			return null;

		frameLocals = below.locals;
		frameMembers = below.members;
		var t:Null<CType> = fullType(given, wanted);
		frameLocals = stack.stack[0].locals;
		frameMembers = stack.stack[0].members;
		return t;
	}

	/**
	 * @param e An expression.
	 * @param wanted The abstract it is converted to, with full paths, or null. A function that is written there is of the only
	 *               type of one that takes, as far as it says nothing itself.
	 * @return The type it is declared with, with full paths, or null when nothing tells it before it runs. What is left out
	 *         where a structure or a function is written is a type parameter in it.
	 */
	function fullType(e:Expr, ?wanted:CType):Null<CType> {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner):
				fullType(inner, wanted);

			case EObject(fields):
				var meant:Map<String, CType> = switch (wanted == null ? null : meantFor(e, wanted)) {
					case CTAnon(list): [for (field in list) field.name => field.t];
					case _: [];
				}
				var known:Array<{name:String, t:CType, ?meta:Metadata}> = [for (field in fields) {name: field.name, t: meant.get(field.name) ?? fullType(field.e) ?? openAs(field.name)}];
				#if target.static
				if (wanted != null && Lambda.exists(known, field -> TypeParams.mentions(field.t)))
					switch (typeTold(e)) {
						case CTAnon(told):
							for (i => field in known)
								if (TypeParams.mentions(field.t) && !TypeParams.isName(told[i].t))
									field.t = told[i].t;
						case _:
					}
				#end
				CTAnon(known);

			case EFunction(params, body, _, ret, _):
				var takes:Array<CType> = [for (param in params) param.t == null ? openAs(param.name) : absolute(param.t)];
				var gives:Null<CType> = ret == null ? null : absolute(ret);
				switch (wanted == null ? null : meantFor(e, wanted)) {
					case CTFun(args, answer):
						for (i => param in params)
							if (param.t == null && i < args.length)
								takes[i] = args[i];
						if (!isDynamicType(answer))
							gives ??= answer;
					#if target.static
					case t if (t != null && (ret == null || Lambda.exists(params, param -> param.t == null))):
						var written:Null<CType> = typeTold(e);
						if (written != null)
							return written;
					#end
					case _:
				}
				CTFun([for (i => param in params) param.opt ? CTOpt(takes[i]) : takes[i]], gives ?? givenBy(body, params, takes));

			case EIdent(id) if (frameLocals.get(id) == null && !variables.exists(id) && (viewed ?? ownerClass) != null && (viewed ?? ownerClass).methodType(id) != null):
				toldMore(e, (viewed ?? ownerClass).methodType(id), wanted);

			case EIdent(id) if (slot(id) is LocalFunction):
				toldMore(e, absolute((cast slot(id) : LocalFunction).type()), wanted);

			case _:
				var t:Null<CType> = declaredType(e);
				if (t == null && e.e.match(EField(_, _, _)))
					t = functionNamed(e);
				toldMore(e, t == null || TypeParams.isOpen(t) ? null : writtenIn.absolute(t), wanted);
		}
	}

	/**
	 * @param e Something as it is written.
	 * @param t The type it is declared with, or null when nothing declares one.
	 * @param wanted The abstract it is converted to, or null.
	 * @return The type. Where an abstract has to choose by it, what is not declared is what all that is written tells.
	 */
	function toldMore(e:Expr, t:Null<CType>, wanted:Null<CType>):Null<CType> {
		#if target.static
		if (wanted != null && Origin.speaksFor(e)
			&& (t == null || ExprTools.isChoice(e) || Origin.isLoose(t) || Shapes.isPlain(t) || TypeParams.mentions(t)
				|| t.match(CTPath(['Map'], [CTPath(['Dynamic'], null), _])))
			&& (!e.e.match(EArrayDecl(_)) || meantFor(e, wanted) == wanted))
			return typeTold(e) ?? t;
		#end
		return t;
	}

	/** @return The type of a method that is named after what it belongs to, as `writtenIn` reads it, or null. */
	function functionNamed(e:Expr):Null<CType> {
		return switch (e.e) {
			case EField(owner, f, _): methodValue(owner, null, f);
			case _: null;
		}
	}

	/** @return What stands for a type that nothing tells. */
	static inline function openAs(name:String):CType {
		return CTPath(['Dynamic'], [CTNamed(name, CTPath(['Dynamic'], null))]);
	}

	/**
	 * @param body What a function does that does not say what it gives.
	 * @param params Its parameters.
	 * @param takes Their types.
	 * @return The type of what it gives, as far as what is written tells.
	 */
	function givenBy(body:Expr, params:Array<Argument>, takes:Array<CType>):CType {
		return switch (body.e) {
			case EParent(inner) | EMeta(_, _, inner): givenBy(inner, params, takes);
			case EReturn(inner) if (inner != null): givenBy(inner, params, takes);
			case EBlock([]): CTPath(['Void'], null);
			case EBlock(parts):
				switch (parts[parts.length - 1].e) {
					case EReturn(inner) if (inner != null):
						var from:Null<Expr> = switch (inner.e) {
							case EIdent(id): Lambda.find(parts, part -> part.e.match(EVar(_ == id => true, _, _)));
							case _: null;
						}
						switch (from?.e) {
							case EVar(_, t, _) if (t != null): absolute(t);
							case EVar(_, _, value) if (value != null): givenBy(value, params, takes);
							case _: givenBy(inner, params, takes);
						}
					case _: openAs('');
				}
			case ENew(path, _) if (path != 'Dynamic'): absolute(CTPath(path.split('.'), null));
			case ECheckType(_, t): absolute(t);
			case ECast(_, t) if (t != null): absolute(t);
			case EConst(CInt(_)): CTPath(['Int'], null);
			case EConst(CFloat(_)): CTPath(['Float'], null);
			case EConst(CString(_)): CTPath(['String'], null);
			case EIdent('true' | 'false'): CTPath(['Bool'], null);
			case EIdent(id):
				for (i => param in params)
					if (param.name == id)
						return takes[i];
				openAs('');
			case _: openAs('');
		}
	}

	/**
	 * What null becomes on its way to a type. Haxe looks for the function of an abstract that converts it by the types that
	 * are declared, whatever the value is.
	 *
	 * @param t The type.
	 * @return What the function made, or null where there is none or nothing says what the null was declared as.
	 */
	function ofNothing(t:CType):Dynamic {
		var given:Null<Expr> = converting ?? (arriving == null ? null : arriving[arrivingAt]);
		if (given == null || isNothing(given) || isBareCast() || isSettled(given))
			return null;

		if (t.match(CTPath(['Dynamic'], [CTNamed(_, _)])))
			return null;

		var from:Null<CType> = Ways.opened(sourceType(t), this);
		var wanted:Null<CType> = from == null ? null : Ways.opened(absolute(t), this);
		if (from != null && (TypeParams.mentions(from) || TypeParams.mentions(wanted)) || isAnyType(from) || isAnyType(wanted))
			return null;
		var out:Null<ScriptedAbstract> = wanted == null ? null : abstractNamed(from);
		var into:Null<ScriptedAbstract> = wanted == null ? null : abstractNamed(wanted);
		if (out == into)
			return null;

		var way:Null<Way> = if (isDynamicType(wanted)) out.wayToAny(); else if (isDynamicType(from)) into.wayFromAny(); else
			Ways.between(from, wanted, out, givenBeside(from), into, givenBeside(wanted), this);
		if (way == null || way.by == null)
			return null;
		if (way.owner == into)
			return into.convert(way.by, null);

		var made:Dynamic = out.callField(null, way.by, []);
		return made == null ? null : tryCast(made, t);
	}

	/** @return Whether something is a choice of which a branch gave null that was taken for what is wanted by itself, see `branchAs`. */
	static function isSettled(e:Expr):Bool {
		inline function isOne(branch:Null<Expr>):Bool {
			return branch != null && (branch.site?.isSettled == true || isSettled(branch));
		}

		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isOne(inner);
			case EBlock(list): list.length > 0 && isOne(list[list.length - 1]);
			case ETernary(_, a, b) | EIf(_, a, b): isOne(a) || isOne(b);
			case EBinop(op, a, b) if (fillsIn(op)): isOne(a) || isOne(b);
			case ESwitch(_, cases, other): isOne(other) || Lambda.exists(cases, one -> isOne(one.expr));
			case ETry(body, _, _, caught, more): isOne(body) || isOne(caught) || more != null && Lambda.exists(more, one -> isOne(one.expr));
			case _: false;
		}
	}

	/** @return What is given for the type parameters of a type. */
	static function givenBeside(t:CType):Null<Array<CType>> {
		return switch (t) {
			case CTPath(_, params) if (params != null && params.length > 0): params;
			case _: null;
		}
	}

	/** @return Whether the value being converted is declared where it was written with a type that Haxe takes for another one. */
	function isDeclaredAs(v:Dynamic, t:CType):Bool {
		var from:Null<CType> = sourceType();
		return from != null && Ways.unifies(TypeParams.mentions(from) ? TypeParams.completed(from, Ways.typeOf(v)) : from, absolute(t), this);
	}

	/**
	 * Has a method of an abstract convert the value being converted.
	 *
	 * @param f The method.
	 * @param v The value.
	 * @return What it made.
	 */
	public static function convertBy(f:Dynamic, v:Dynamic):Dynamic {
		writeConverting();
		return ask(null, f, [v]);
	}

	/**
	 * Has the call being made know the value being converted as its last argument.
	 *
	 * @param isSecond Whether a name comes before it.
	 */
	public static function writeConverting(isSecond:Bool = false):Void {
		written = converting == null ? null : isSecond ? [null, converting] : [converting];
		writtenBy = convertingFrom;
	}

	/**
	 * Notes that the function called gets a value in front of the arguments that are written.
	 *
	 * @param count How many of those there are.
	 */
	public static function writeBehind(count:Int):Void {
		if (written != null)
			written = written.length == count ? [(null : Null<Expr>)].concat(written) : null;
	}

	/**
	 * @param at Which argument of the call being taken.
	 * @return Whether it was written as something declared `Dynamic`, where the call was written.
	 */
	function isArgumentUnchecked(at:Int):Bool {
		var given:Null<Expr> = (arriving == null) ? null : arriving[at];
		if (given == null || arrivingFrom == null)
			return false;
		if (arrivingFrom != this || given.site?.isReleased != null)
			return arrivingFrom.isReleased(given);

		var below:Null<StackFrame> = stack.stack[1];
		if (below == null)
			return false;

		frameLocals = below.locals;
		frameMembers = below.members;
		var unchecked:Bool = isReleased(given);
		frameLocals = stack.stack[0].locals;
		frameMembers = stack.stack[0].members;
		return unchecked;
	}

	/**
	 * @param e An expression.
	 * @return Whether it is declared as `Dynamic`, a field or an element of something that is, or a `cast` naming no type.
	 *         One that gives what one of several gives is, when one of these is.
	 */
	function isDynamic(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isDynamic(inner);
			case ECast(_, null): true;
			case ETernary(_, a, b) | EIf(_, a, b): isDynamic(a) || b != null && isDynamic(b);
			case EBinop('??', a, b): isDynamic(a) || isDynamic(b);
			case EBlock(parts): parts.length > 0 && isDynamic(parts[parts.length - 1]);
			case ESwitch(_, cases, def): Lambda.exists(cases, one -> one.expr != null && isDynamic(one.expr)) || def != null && isDynamic(def);
			case ETry(body, _, _, handler, more): isDynamic(body) || isDynamic(handler) || more != null && Lambda.exists(more, one -> isDynamic(one.expr));
			case ECall({e: EField(owner, _, _)}, _): isDynamic(owner);
			case ECall({e: EIdent(id)}, _): isDynamicType((viewed ?? ownerClass)?.returnType(id));
			case ECheckType(inner, t): isDynamicType(t) || isDynamic(inner);
			case EIdent(_) | ECast(_, _): isDynamicType(declaredType(e));
			case EField(owner, _, _) | EArray(owner, _): isDynamicType(declaredType(e)) || isDynamic(owner);
			case _: false;
		}
	}

	/** @return Whether a type is `Dynamic` or `Any`. A type parameter and `Shapes.PLAIN` are written like the first one and are not. */
	static function isDynamicType(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(_, _)] | []): false;
			case CTPath(['Dynamic'], _) | CTPath(['Any'], _): true;
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner): isDynamicType(inner);
			case _: false;
		}
	}

	/** @return Whether a type is `Any`, into and out of which Haxe converts nothing. */
	public static function isAnyType(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Any'], _): true;
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner): isAnyType(inner);
			case _: false;
		}
	}

	/**
	 * The type an expression is declared with, as far as that shows without evaluating it.
	 *
	 * The names in it are those of the module `writtenIn` belongs to.
	 *
	 * @param e The expression: a variable, a field, an element, a call, or one that names a type.
	 * @return The type, or null when nothing here declares one.
	 */
	function declaredType(e:Expr):Null<CType> {
		writtenIn = this;

		switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner):
				return declaredType(inner);

			case ECheckType(_, t):
				return t;

			case ECast(_, t):
				return t ?? CTPath(['Dynamic'], null);

			case ETernary(_, a, b) | EIf(_, a, b) | EBinop('??', a, b) | ETry(a, _, _, b, _):
				return typeOfBoth(e, a, b);

			case EBinop(op, a, b) if (op == '=' || fillsIn(op)):
				return declaredType(a) ?? declaredType(b);

			case EArrayDecl([]) if (Shapes.any):
				return openAt(e, () -> CTPath(['Array'], [Shapes.unknown()]));

			case EArrayDecl([one]) if (Shapes.any && isComprehension(one) && yieldsOpen(one)):
				var part:Expr = yielded(one);
				var held:Null<CType> = part.e.match(EIdent('null')) ? openAt(part, Shapes.unknown) : declaredType(part);
				return held == null ? null : CTPath(['Array'], [held]);

			case EArrayDecl(parts):
				return listType(parts);

			case EObject(fields):
				return structureType(fields);

			case EFunction(params, _, _, ret, _) if (ret != null):
				return CTFun([for (param in params) param.t ?? CTPath(['Dynamic'], null)], ret);

			case ENew(path, args):
				if (Shapes.any && args.length == 0)
					switch (path) {
						case 'Array' | 'List' | 'haxe.ds.List':
							return openAt(e, () -> CTPath(path.split('.'), [Shapes.unknown()]));
						case 'Map' | 'haxe.ds.Map' | 'ObjectMap' | 'haxe.ds.ObjectMap':
							return openAt(e, () -> CTPath(path.split('.'), [Shapes.unknown(), Shapes.unknown()]));
						case 'StringMap' | 'haxe.ds.StringMap' | 'IntMap' | 'haxe.ds.IntMap':
							return openAt(e, () -> CTPath(path.split('.'), [Shapes.unknown()]));
						case _:
					}
				return CTPath(path.split('.'), null);

			case EIdent(id):
				var l:Null<Variable> = slot(id);
				return l == null ? importedType(id) ?? inheritedType(id) : asMine(typeHeld(l), id);

			case EField(owner, f, _):
				return passedOver(e, declaredField(owner, f));

			case EArray(owner, _):
				return passedOver(e, heldType(owner));

			case ECall(callee, _):
				return passedOver(e, resultType(callee));

			case _:
				return null;
		}
	}

	/** @return The type a field is declared with, in the same way. */
	function declaredField(owner:Expr, f:String):Null<CType> {
		switch (ExprTools.expr(owner)) {
			case EIdent('this'):
				if (members != null && members.exists(f))
					return asMine(typeHeld(members.get(f)), f);
				return fieldType(typeHeld(slot('this')), f) ?? inheritedType(f);

			case EIdent(id):
				var l:Null<Variable> = slot(id);
				var held:Dynamic = l == null ? imports.kept(id) : l.r;
				var own:Null<CType> = scriptedType(owner, held, f);
				if (own != null)
					return own;
				writtenIn = this;
				return fieldType(l == null ? importedType(id) ?? inheritedType(id) : typeHeld(l), f) ?? hostedType(owner, held, f);

			case _:
				return fieldType(declaredType(owner), f);
		}
	}

	/** @return A type, with null beside that of a number or a truth value where a `?.` on the way to an expression may leave it out. */
	inline function passedOver(e:Expr, t:Null<CType>):Null<CType> {
		return t != null && Origin.isPassing(e) && writtenIn.unsetHere(t) != null ? CTPath(['Null'], [t]) : t;
	}

	/**
	 * @param e Something that gives what one of two others does.
	 * @param a One of these.
	 * @param b The other one, or null for none.
	 * @return The type both are declared with, or what Haxe makes of two that are not alike. Where nothing tells that, the one
	 *         that is declared. Null when neither declares any.
	 */
	function typeOfBoth(e:Expr, a:Expr, b:Null<Expr>):Null<CType> {
		var one:Null<CType> = declaredType(a);
		var by:Interp = writtenIn;
		if (b == null)
			return one;

		var other:Null<CType> = declaredType(b);
		if (one != null && other != null && by == writtenIn && Ways.isAlike(one, other))
			return other.match(CTPath(['Null'], _)) ? other : one;

		var t:Null<CType> = one == null && other == null ? null : typeTold(e);
		if (t != null)
			writtenIn = this;
		else if (one != null)
			writtenIn = by;
		return t ?? one ?? other;
	}

	/** @return The type of a list or a map as it is written, where one of the things in it tells its own, or left open where all it has is null. Else null. */
	function listType(parts:Array<Expr>):Null<CType> {
		inline function holding(part:Expr, t:CType):CType {
			return part.e.match(EBinop('=>', _, _)) ? CTPath(['Map'], [CTPath(['Dynamic'], null), t]) : CTPath(['Array'], [t]);
		}

		var hasMore:Bool = parts.length > 1;
		var nothing:Null<Expr> = null;
		var hasValue:Bool = !Shapes.any;
		for (part in parts) {
			var held:Expr = switch (part.e) {
				case EBinop('=>', _, value): value;
				case _: part;
			};
			if (Spot.isNothing(held)) {
				nothing ??= held;
				continue;
			}

			hasValue = true;
			var t:Null<CType> = declaredType(held);
			if (t == null || hasMore && isDynamicType(t))
				continue;

			t = writtenIn.absolute(t);
			writtenIn = this;
			return holding(part, t);
		}
		return nothing == null || hasValue ? null : holding(parts[0], openAt(nothing, Shapes.unknown));
	}

	/** @return The type of a structure as it is written, with the fields that tell their own, or null when none does. */
	function structureType(fields:Array<{name:String, e:Expr}>):Null<CType> {
		var known:Array<{name:String, t:CType, ?meta:Metadata}> = [];
		for (field in fields) {
			var t:Null<CType> = Shapes.any && field.e.e.match(EIdent('null')) ? openAt(field.e, Shapes.unknown) : declaredType(field.e);
			if (t != null)
				known.push({name: field.name, t: writtenIn.absolute(t)});
		}
		writtenIn = this;
		return known.length == 0 ? null : CTAnon(known);
	}

	/**
	 * @param e An expression.
	 * @param v What it gave.
	 * @return The type of that, as `writtenIn` reads it: the one the expression is declared with, else the one noted for the
	 *         value, which also tells what a type parameter in the first one stands for, or null.
	 */
	function valueType(e:Expr, v:Dynamic):Null<CType> {
		if (v is ScriptedAbstractValue && (cast v : ScriptedAbstractValue).given != null)
			return givenTo(cast v, e);

		var t:Null<CType> = settled(declaredType(e));
		if (t != null && !TypeParams.mentions(t)) {
			var made:Null<CType> = Shapes.any && t.match(CTPath(_, null | [])) && isHolding(v) ? Shapes.of(v) : null;
			if (made == null || made.match(CTPath(_, null | [])) || !isSameName(t, made))
				return t;
			writtenIn = this;
			return made;
		}

		var noted:Null<CType> = Shapes.of(v) ?? (AbstractTools.nested && v is Array ? boxedIn(v) : null);
		if (noted == null && Shapes.waits && isHolding(v))
			switch (e.e) {
				case ECall(callee, args): noted = openResult(e, callee, args);
				case _:
			}
		if (t != null) {
			if (noted == null)
				return isHolding(v) ? toldFully(e, t) : t;
			var full:CType = TypeParams.completed(writtenIn.absolute(t), noted);
			if (!TypeParams.mentions(full))
				noted = full;
		}
		writtenIn = this;
		return noted;
	}

	/**
	 * @param v A value of an abstract that says what is given for its type parameters.
	 * @param e What gave it, as it is written.
	 * @return Its type. One that generic code made says that null may be there, which it may not for who takes it for the type
	 *         itself.
	 */
	function givenTo(v:ScriptedAbstractValue, e:Expr):CType {
		var made:CType = Shapes.ofBox(v);
		#if target.static
		for (one in v.given)
			if (Origin.isNullable(one)) {
				var told:Null<CType> = typeTold(e);
				if (told != null && Origin.isSame(told, CTPath(AbstractTools.resolveName(v).split('.'), [for (one in v.given) Origin.solid(one)])))
					made = told;
				break;
			}
		#end
		writtenIn = this;
		return made;
	}

	/**
	 * @param e An expression.
	 * @param t The type it is declared with, as `writtenIn` reads it, or null.
	 * @return The type. Where that is left with a type parameter of a function of the host, all that is written tells what
	 *         stands for it.
	 */
	function toldFully(e:Expr, t:Null<CType>):Null<CType> {
		#if target.static
		if (t != null && TypeParams.mentions(t) && !Lambda.exists(namesIn(t), Shapes.isUnknown)) {
			var written:Null<CType> = typeTold(e);
			if (written != null && !TypeParams.mentions(written)) {
				writtenIn = this;
				return written;
			}
		}
		#end
		return t;
	}

	/** @return The type of something that is declared with a type parameter of a function of the host, when all that is written tells what stands for it. */
	function toldWhole(e:Expr):Null<CType> {
		var t:Null<CType> = declaredType(e);
		if (!TypeParams.mentions(t))
			return null;

		t = toldFully(e, t);
		return TypeParams.mentions(t) ? null : writtenIn.absolute(t);
	}

	/** @return Whether two types name one of the same name, whatever is given for its type parameters. */
	static function isSameName(a:CType, b:CType):Bool {
		return switch [a, b] {
			case [CTPath(one, _), CTPath(other, _)]: one[one.length - 1] == other[other.length - 1];
			case _: false;
		}
	}

	/** @return The type of a list whose first element is a value of an abstract, or null. */
	static function boxedIn(list:Array<Dynamic>):Null<CType> {
		return list.length > 0 && list[0] is AbstractValue ? CTPath(['Array'], [Shapes.ofBox(list[0])]) : null;
	}

	/** @return Whether a value may hold others. */
	static inline function isHolding(v:Dynamic):Bool {
		return v != null && Numbers.kind(v) == Numbers.NONE && !(v is AbstractValue || v is String || v is Bool);
	}

	/**
	 * @param v A value that was read.
	 * @param t The type it is declared with where it was, as `writtenIn` reads it, or null.
	 * @return It as a script has it: in its box when the type is an abstract. Of what holds such values it is noted what it is.
	 */
	function asRead(v:Dynamic, t:Null<CType>):Dynamic {
		if (t == null || v == null || v is AbstractValue)
			return v;

		var reader:Interp = writtenIn;
		if (reader.isAbstractType(t))
			return reader.asKept(v, t);
		if (!Shapes.any || !isHolding(v))
			return v;

		#if (hxscript_cppia || hxscript_hl)
		if (environment != null && environment.substituting && Reflect.isFunction(v))
			return Crossing.ofVariable(reader, t)?.back(v) ?? v;
		#end
		if (reader.holdsAbstracts(t))
			Shapes.note(v, reader.absolute(t));
		return v;
	}

	/**
	 * @param v What was read from a place or put there.
	 * @param place That place as it is written.
	 * @param o What it is a part of. An interpreted object keeps its values in their boxes itself.
	 * @return It in its box, where the place is declared as an abstract.
	 */
	function placed(v:Dynamic, place:Expr, o:Dynamic):Dynamic {
		if (v == null || v is AbstractValue || !Shapes.any || o is IScriptedInstance && !isInherited(place, o))
			return v;

		var t:Null<CType> = placeType(o, place);
		if (t == null || !writtenIn.isAbstractType(t))
			return v;
		return writtenIn.asKept(ExprTools.expr(place).match(EField(_, _, _)) ? writtenIn.lying(v, t) : v, t);
	}

	/**
	 * @param v What a field holds.
	 * @param t The type that is declared for it, or null.
	 * @return A number or a truth value, where an abstract is declared, as the one that lies underneath that, and anything else as it is.
	 */
	public function lying(v:Dynamic, t:Null<CType>):Dynamic {
		#if target.static
		if (t != null && Numbers.isConvertible(v)) {
			var of:Null<ScriptedAbstract> = abstractNamed(t);
			return of == null ? asBasic(v, t) : of.lying(v, givenIn(t, of));
		}
		#end
		return v;
	}

	/** @return Whether a field of an object of a script's class is one the host declares. */
	function isInherited(place:Expr, o:Dynamic):Bool {
		return switch (ExprTools.expr(place)) {
			case EField(_, f, _): slotOf(o, f) == null;
			case _: false;
		}
	}

	/**
	 * @param o What a field or an element is of.
	 * @param place That as it is written.
	 * @return Its type, as `writtenIn` reads it: the one it is declared with, or where that is missing or mentions a type
	 *         parameter the one noted for `o`, or null.
	 */
	function placeType(o:Dynamic, place:Expr):Null<CType> {
		var t:Null<CType> = settled(declaredType(place));
		if (t != null && !TypeParams.mentions(t))
			return t;

		switch (ExprTools.expr(place)) {
			case EField(owner, f, _) if (t == null):
				t = settled(ownType(owner, o, f));
				if (t != null && !TypeParams.mentions(t))
					return t;
			case _:
		}

		var reader:Interp = writtenIn;
		var noted:Null<CType> = partType(o, place);
		if (noted == null)
			writtenIn = reader;
		return noted ?? t;
	}

	/** @return The type of a field or an element of a value, by what is noted for that, or null. */
	function partType(o:Dynamic, place:Expr):Null<CType> {
		writtenIn = this;
		var t:Null<CType> = Shapes.of(o);
		return t == null ? null : switch (place.e) {
			case EField(_, f, _): fieldType(t, f);
			case EArray(_, _): elementBehind(t);
			case _: null;
		}
	}

	/**
	 * Notes of what type a value is that leaves the scope it was worked out in, whose names are gone then.
	 *
	 * @param v The value.
	 * @param e What gave it.
	 * @param t The type it is declared to have, or null.
	 */
	function leaving(v:Dynamic, e:Expr, ?t:CType):Void {
		if (!isHolding(v) || Shapes.of(v) != null)
			return;

		writtenIn = this;
		var known:Null<CType> = t == null || TypeParams.isOpen(t) ? declaredType(e) : t;
		if (known != null && writtenIn.holdsAbstracts(known))
			Shapes.note(v, writtenIn.absolute(known));
	}

	/**
	 * Notes of what type the null is that a function gives.
	 *
	 * @param e What gave it.
	 * @param t What the function is declared to answer, or null.
	 */
	function leavingEmpty(e:Expr, t:Null<CType>):Void {
		var known:Null<CType> = t == null ? declaredType(e) : null;
		if (known != null)
			Shapes.absent = writtenIn.isAbstractType(known) || writtenIn.holdsAbstracts(known) ? writtenIn.absolute(known) : null;
		else if (t != null || !ExprTools.expr(e).match(ECall(_, _)))
			Shapes.absent = null;
	}

	/**
	 * @param t The type a member is declared with, as `writtenIn` reads it.
	 * @param f The member.
	 * @param from The class it is asked of, which declares it or extends one that does, or null.
	 * @param given What is given for the type parameters of that class, with full paths, or null.
	 * @return The type as it is there, as `writtenIn` reads it then.
	 */
	function asSeen(t:Null<CType>, f:String, from:Null<ScriptedClass>, given:Null<Array<CType>>):Null<CType> {
		if (from == null || !TypeParams.isOpen(t))
			return t;

		var full:CType = writtenIn.absolute(t);
		writtenIn = this;
		return TypeParams.seen(full, TypeParams.home(from, f), from, given);
	}

	/**
	 * @param t The type a member of the class this runs for is declared with, or a local of one of its methods, as
	 *          `writtenIn` reads it.
	 * @param f The name of that.
	 * @return The type as it is for the instance this runs for, as `writtenIn` reads it then. Null stays null where a type
	 *         parameter of the class that is written in stands, whatever is given for that, so it is among those.
	 */
	@:access(hxscript.types.ScriptedClass)
	function asMine(t:Null<CType>, f:String):Null<CType> {
		if (ownerClass == null || !TypeParams.isOpen(t))
			return t;

		var full:CType = writtenIn.absolute(t);
		writtenIn = this;
		var around:ScriptedClass = viewed ?? ownerClass;
		if (tellsBare || around.decl.params == null || around.decl.params.length == 0 || !ownerClass.isOrExtends(around))
			return TypeParams.seen(full, TypeParams.home(around, f), ownerClass, typeArgs);

		var given:Null<Array<CType>> = typeArgs;
		var at:ScriptedClass = ownerClass;
		while (at != around) {
			given = TypeParams.above(at, given);
			at = cast at.extending;
		}
		full = TypeParams.seen(full, TypeParams.home(around, f), around, null);
		return given == null ? full : TypeParams.filled(full, around.decl.params, [for (one in given) unsetHere(one) == null ? one : CTPath(['Null'], [one])]);
	}

	/** Whether `asMine` tells just what is given for type parameters. */
	var tellsBare:Bool = false;

	/**
	 * @param owner What a member is asked of, as it is written.
	 * @param t The type the member is declared with, as `writtenIn` reads it.
	 * @param f The member.
	 * @param from The class of that.
	 * @param on That itself, where it is known.
	 * @return The type as it is there, as `writtenIn` reads it then.
	 */
	function through(owner:Expr, t:Null<CType>, f:String, from:ScriptedClass, ?on:Dynamic):Null<CType> {
		if (!TypeParams.isOpen(t))
			return t;

		var full:CType = writtenIn.absolute(t);
		var known:Null<CType> = valueType(owner, on);
		if (known != null)
			known = writtenIn.absolute(known);
		writtenIn = this;

		var home:ScriptedClass = TypeParams.home(from, f);
		for (_ in 0...4)
			switch (known) {
				case CTPath(['Null'], [CTPath(path, params)]) | CTPath(path, params):
					var named:Dynamic = typeNamed(path.join('.'));
					var of:Null<ScriptedAbstract> = named is ScriptedAbstract && isReady(cast named) ? cast named : null;
					if (of != null)
						named = of.impl;
					if (params != null && params.length > 0 && named is ScriptedClass && from.isOrExtends(cast named) && (cast named : ScriptedClass).isOrExtends(home))
						return TypeParams.seen(full, home, cast named, params);
					if (of == null)
						break;
					known = of.beneath(params);
				case _:
					break;
			}

		on ??= namedBy(owner, f);
		return TypeParams.seen(full, home, from, on is IScriptedInstance ? @:privateAccess (cast on : IScriptedInstance).__interp?.typeArgs : null);
	}

	/** @return The type of what a variable holds: the one it is declared with or noted for, else the abstract its value is of. */
	static function typeHeld(l:Null<Variable>):Null<CType> {
		isShown = l != null && l.t == null;
		return l == null ? null : (Shapes.typeOf(l) ?? (l.a == null ? Shapes.of(l.r) : Shapes.ofBox(l.a)));
	}

	/**
	 * @return Whether a type says that what is inside its values is of an abstract, or of a class whose objects are written
	 *         as structures.
	 */
	function holdsAbstracts(t:Null<CType>):Bool {
		var inner:Null<CType> = elementBehind(t);
		if (inner != null)
			return isAbstractType(inner) || holdsAbstracts(inner) || StructInit.wanted(inner, this) != null;

		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): holdsAbstracts(inner);
			case CTAnon(fields): Lambda.exists(fields, field -> isAbstractType(field.t) || holdsAbstracts(field.t));
			case CTFun(args, ret): Lambda.exists(args.concat([ret]), one -> isAbstractType(one) || holdsAbstracts(one));
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Void'] | ['Any'], _): false;
			case CTPath(path, params):
				if (params != null && Lambda.exists(params, one -> isAbstractType(one) || holdsAbstracts(one) || StructInit.wanted(one, this) != null)) {
					true;
				} else {
					var alias:Null<ScriptedTypedef> = typedefNamed(path.length == 1 ? path[0] : path.join('.'));
					alias != null && alias.holds();
				}
			case _: false;
		}
	}

	/** The interpreter of the module the type `declaredType` answered last is written in. */
	var writtenIn:Interp;

	/**
	 * @param holder An object or a class of a script.
	 * @param f The name of a variable of it.
	 * @return The type the variable is declared with, or the one noted for its value, or null.
	 */
	function memberType(holder:Dynamic, f:String):Null<CType> {
		var held:Null<Variable> = holder is ScriptedClass ? @:privateAccess (cast holder : ScriptedClass).__vars?.get(f) : slotOf(holder, f);
		if (held == null)
			return null;

		var above:Dynamic = holder is ScriptedClass ? holder : @:privateAccess (cast holder : IScriptedInstance).__base;
		while (above is ScriptedClass && !(cast above : ScriptedClass).declares(f))
			above = (cast above : ScriptedClass).extending;
		if (above is ScriptedClass)
			writtenIn = (cast above : ScriptedClass).interp;

		return Shapes.typeOf(held);
	}

	/** @return The type of a field of a structure, which can be null where the field may be left out. */
	static function typeIn(field:{name:String, t:CType, ?meta:Metadata}):Null<CType> {
		if (!ExprTools.isOptionalField(field))
			return field.t;
		return switch (field.t) {
			case null | CTPath(['Null'] | ['Dynamic'] | ['Any'], _) | CTOpt(_): field.t;
			case t: CTPath(['Null'], [t]);
		}
	}

	/**
	 * @param t A type, as `writtenIn` reads it.
	 * @param f The name of a field.
	 * @return The type the field has there, or null when it does not say.
	 */
	function fieldType(t:Null<CType>, f:String):Null<CType> {
		switch (t) {
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner) | CTNamed(_, inner) | CTPath(['Dynamic'], [CTNamed(_, inner)]):
				return fieldType(inner, f);

			case CTAnon(fields):
				for (field in fields)
					if (field.name == f)
						return typeIn(field);
				return null;

			case CTIntersect(types):
				for (part in types) {
					var found:Null<CType> = fieldType(part, f);
					if (found != null)
						return found;
				}
				return null;

			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'], _):
				return null;

			case CTPath([name = 'Array' | 'Map' | 'Iterator' | 'Iterable' | 'KeyValueIterator' | 'KeyValueIterable'], params):
				return params == null ? null : lentType(name, f, params);

			case CTPath(path, params):
				var named:Dynamic = (writtenIn ?? this).typeNamed(path.length == 1 ? path[0] : path.join('.'));
				if (named is Class) {
					var name:String = HaxeType.getClassName(named);
					return (params == null ? null : lentBy(name, f, params)) ?? Members.member(name, f, false, params == null ? null : params.map((writtenIn ?? this).absolute));
				}
				if (named is ScriptedTypedef && params != null && params.length > 0) {
					var full:Null<CType> = (cast named : ScriptedTypedef).meaning(params.map((writtenIn ?? this).absolute));
					return full == null ? null : fieldType(full, f);
				} else if (named is ScriptedTypedef && (cast named : ScriptedTypedef).stands != null) {
					writtenIn = (cast named : ScriptedTypedef).checker;
					return fieldType((cast named : ScriptedTypedef).stands, f);
				} else if (named is ScriptedTypedef) {
					var structure:ScriptedTypedef = cast named;
					for (field in structure.structFieldTypes ?? [])
						if (field.name == f) {
							writtenIn = structure.checker ?? writtenIn;
							return typeIn(field);
						}
				} else if (named is ScriptedClass) {
					var above:Dynamic = named;
					while (above is ScriptedClass && !(cast above : ScriptedClass).declares(f))
						above = (cast above : ScriptedClass).extending;

					if (above is ScriptedClass) {
						var declared:Null<CType> = (cast above : ScriptedClass).variableType(f) ?? (cast above : ScriptedClass).methodType(f);
						var given:Null<Array<CType>> = params == null || !TypeParams.isOpen(declared) ? null : params.map((writtenIn ?? this).absolute);
						writtenIn = (cast above : ScriptedClass).interp;
						return asSeen(declared, f, cast named, given);
					}
					return hostedIn(cast named, f, params == null ? null : params.map((writtenIn ?? this).absolute));
				} else if (named is ScriptedAbstract && isReady(cast named)) {
					var of:ScriptedAbstract = cast named;
					var meant:Null<CType> = params == null && of.params().length > 0 ? (writtenIn ?? this).behind(t) : null;
					if (meant != null)
						return fieldType(meant, f);
					var given:Null<Array<CType>> = params == null ? null : params.map((writtenIn ?? this).absolute);
					var declared:Null<CType> = of.memberType(f) ?? of.methodType(f);
					var home:Interp = of.impl.interp;
					writtenIn = home;
					if (declared != null)
						return given == null || !TypeParams.mentions(declared) ? declared : TypeParams.filled(home.absolute(declared), of.params(), given);
					if (of.underlying != null && of.forwards(f))
						return fieldType(given == null ? of.underlying : TypeParams.filled(home.absolute(of.underlying), of.params(), given), f);
				}
				return null;

			case _:
				return null;
		}
	}

	/**
	 * @param path A type of the library, see `Externs`.
	 * @param f One of its members.
	 * @param given What is given for its type parameters.
	 * @param isStatic Whether the member is a static.
	 * @return The type of the member there, or null when it is not known or mentions no type parameter.
	 */
	static function lentType(path:String, f:String, given:Array<CType>, isStatic:Bool = false):Null<CType> {
		var t:Null<CType> = Externs.openType(path, f, isStatic);
		return t == null || given.length == 0 ? t : TypeParams.filled(t, Externs.find(path).params, given);
	}

	/** @return The type of a member of a class of the host, where that is one of the library's. */
	static function lentBy(name:String, f:String, params:Array<CType>):Null<CType> {
		var lent:Null<{path:String, given:Array<CType>}> = Externs.named(name.split('.'), params);
		return lent == null ? null : lentType(lent.path, f, lent.given);
	}

	/**
	 * @param owner What a function is called on, as it is written.
	 * @param on That itself, which is of no class of a script.
	 * @param f The function.
	 * @return Its type, as `writtenIn` reads it: a member's, a static's of the library, or that of one a `using` brings,
	 *         which has its first argument already. Null when nothing here knows it.
	 */
	function calledType(owner:Expr, on:Dynamic, f:String):Null<CType> {
		if (on is Class) {
			writtenIn = this;
			var place:Site = siteOf(owner, on);
			if (!place.isAsked) {
				place.called = lentType(HaxeType.getClassName(on), f, [], true) ?? Members.of(cast on, f, true);
				place.isAsked = true;
			}
			return place.called;
		}
		if (on is ScriptedAbstract) {
			if (!isReady(cast on))
				return null;
			writtenIn = (cast on : ScriptedAbstract).impl.interp;
			return (cast on : ScriptedAbstract).methodType(f);
		}

		var known:Null<CType> = valueType(owner, on) ?? (on is AbstractValue ? Shapes.ofBox(on) : null);
		var place:Null<Site> = known == null || writtenIn != this || on is AbstractValue ? null : siteOf(owner, known);
		if (place != null && place.isAsked)
			return place.called;
		if (known != null)
			known = (writtenIn ?? this).absolute(known);
		writtenIn = this;
		var t:Null<CType> = fieldType(known, f) ?? Members.on(on, f);
		if (place != null && writtenIn == this && (t != null || !(on is Array || on is IMap || on is List)) && isOfHost(known)) {
			place.called = t;
			place.isAsked = true;
		}
		if (t != null)
			return t;

		writtenIn = this;
		return Shapes.any && (on is Array || on is IMap || on is List) && !isListed(on, f) ? broughtType(owner, on, known, f) : null;
	}

	/**
	 * @param e Something as it is written.
	 * @param from What its type is told by: the type it is declared with, or itself where it is a class.
	 * @return What is worked out for that place, which is nothing yet when it came from another one.
	 */
	function siteOf(e:Expr, from:Dynamic):Site {
		var names:Bindings = imports.fallback ?? imports;
		var stamp:Int = imports.stamp();
		var revision:Int = environment == null ? 0 : environment.revision;
		var known:Null<Site> = e.site;
		if (known != null && known.stamp == stamp && known.revision == revision && Shapes.isOne(known.from, from) && Shapes.isOne(known.names, names)
			&& Shapes.isOne(known.outer, outer))
			return known;

		var made:Site = new Site(from, names, outer, stamp, revision);
		if (known != null)
			made.open = known.open;
		return e.site = made;
	}

	/** @return Whether a type with a full path is one of the host or of the library, whose members stay as they are. */
	function isOfHost(t:CType):Bool {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner): isOfHost(inner);
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Array'] | ['Map'], _): true;
			case CTPath(path, _): typeNamed(path.join('.')) is Class;
			case _: false;
		}
	}

	/** @return Whether a list or a map has a member of its own. */
	static function isListed(on:Dynamic, f:String):Bool {
		return Lambda.exists(Externs.find(on is Array ? 'Array' : on is List ? 'haxe.ds.List' : 'Map').fields, field -> field.name == f);
	}

	/**
	 * @param owner What a function is called on, as it is written.
	 * @param on That itself.
	 * @param known The type it is declared with, or null when nothing declares one.
	 * @param f The function.
	 * @return The type of the one a `using` brings for it, without its first parameter, or null.
	 */
	function broughtType(owner:Expr, on:Dynamic, known:Null<CType>, f:String):Null<CType> {
		known ??= shownAs(on, owner);
		var holders:Null<Array<Dynamic>> = extensionsOf(on, f, null, known);
		if (holders == null)
			return null;

		var t:Null<CType> = holders[0] is ScriptedClass ? (cast holders[0] : ScriptedClass).methodType(f) : lentType(HaxeType.getClassName(holders[0]), f, [], true);
		return switch (t) {
			case CTFun(args, ret) if (args.length > 0):
				writtenIn = this;
				var left:CType = CTFun(args.slice(1), ret);
				var names:Array<String> = [];
				TypeParams.name(args[0], names);
				var given:Array<Null<CType>> = [for (_ in names) null];
				known != null && TypeParams.compare(args[0], known, names, given) ? TypeParams.filled(left, names, given) : left;
			case _: null;
		}
	}

	/**
	 * @param callee What is called.
	 * @param on What a method is called on, once that is known.
	 * @return The type it is declared to answer, or null when nothing here declares one.
	 */
	function resultType(callee:Expr, ?on:Dynamic):Null<CType> {
		writtenIn = this;

		switch (ExprTools.expr(callee)) {
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				if (l is LocalFunction && (cast l : LocalFunction).gives != null)
					return (cast l : LocalFunction).gives;
				switch (l == null ? imported(id) : null) {
					case RProperty(holder, f) if (holder is ScriptedClass):
						return resultOf(cast holder, f);
					case RProperty(holder, f) if (holder is Class):
						return switch (lentType(HaxeType.getClassName(holder), f, [], true) ?? Members.of(cast holder, f, true)) {
							case CTFun(_, ret): ret;
							case _: null;
						}
					case _:
				}
				return asMine(switch (l == null ? null : Shapes.typeOf(l)) {
					case CTFun(_, ret): ret;
					case _: resultOf(viewed ?? ownerClass, id);
				}, id) ?? answerOf(inheritedType(id));

			case EField({e: EIdent('this')}, f):
				return asMine(resultOf(viewed ?? ownerClass, f), f) ?? answerOf(inheritedType(f));

			case EField(owner, f):
				var named:Dynamic = on ?? namedBy(owner, f);
				var holder:Dynamic = isHanded(named, f) ? named : declaring(named);
				if (holder is ScriptedClass)
					return through(owner, resultOf(cast holder, f), f, cast holder, on) ?? answerOf(hostedOn(owner, f, cast holder, on));

				switch (calledType(owner, on ?? holder, f)) {
					case CTFun(_, CTPath(['Dynamic'], null)): return null;
					case CTFun(_, ret): return ret;
					case _:
				}
				if (!TypeParams.any)
					return null;

				var known:Null<CType> = valueType(owner, on);
				return resultIn(known, f);

			case EParent(inner):
				return resultType(inner, on);

			case EFunction(_, _, _, ret, _):
				return ret;

			case _:
				return switch (declaredType(callee)) {
					case CTFun(_, ret): ret;
					case _: null;
				}
		}
	}

	/** @return What a function answers whose type this is, or null when it is that of none. */
	static function answerOf(t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTFun(_, ret): ret;
			case _: null;
		}
	}

	/**
	 * The type of an expression by what is declared where it is written, and by that alone: a type parameter of the
	 * function or the class running is still one, whatever is given for it.
	 *
	 * @param e The expression.
	 * @return The type, as `writtenIn` reads it, or null when nothing there tells.
	 */
	function bareType(e:Expr):Null<CType> {
		writtenIn = this;

		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner) | ETry(inner, _, _, _, _): bareType(inner);
			case ECheckType(_, t) | ECast(_, t): t;
			case ETernary(_, a, b) | EIf(_, a, b): bareType(a) ?? (b == null ? null : bareType(b));
			case EBinop(op, a, b) if (op == '??' || op == '=' || fillsIn(op)): bareType(a) ?? bareType(b);
			case ESwitch(_, cases, _) if (cases.length > 0): bareType(cases[0].expr);
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				l == null ? null : asWritten(Shapes.typeOf(l), id);
			case EField({e: EIdent('this')}, f, _) if (members != null && members.exists(f)): asWritten(Shapes.typeOf(members.get(f)), f);
			case EField(owner, f, _): bareField(bareType(owner), f);
			case EArray(owner, _):
				var held:Null<CType> = bareType(owner);
				writtenIn.elementBehind(held);
			case ECall(callee, args): bareResult(callee, args);
			case ENew(path, args): bareMade(path, args);
			case _: null;
		}
	}

	/** @return The type of a new object of a class with type parameters, of which what it is given says what they are, or null. */
	function bareMade(path:String, args:Array<Expr>):Null<CType> {
		var named:Dynamic = TypeParams.any ? typeNamed(path) : null;
		if (!(named is ScriptedClass) || !(cast named : ScriptedClass).hasParams())
			return null;

		var names:Array<String> = @:privateAccess (cast named : ScriptedClass).decl.params;
		var given:Array<Null<CType>> = [for (_ in names) null];
		switch ((cast named : ScriptedClass).methodType('new')) {
			case CTFun(takes, _):
				for (i => arg in args) {
					var t:Null<CType> = i < takes.length ? bareType(arg) : null;
					if (t != null)
						TypeParams.compare(takes[i], t, names, given, true);
				}
			case _:
		}
		writtenIn = this;
		return given.contains(null) ? null : CTPath(path.split('.'), given);
	}

	/** @return Whether only a type parameter tells of what type an expression is where it is written, see `bareType`. */
	inline function isBare(e:Null<Expr>):Bool {
		return e != null && TypeParams.isName(bareType(e));
	}

	/**
	 * @param v A value.
	 * @param e Where it came from.
	 * @return It, or what lies underneath when `e` does not tell that it is of an abstract, as to Haxe it has neither a text
	 *         nor a comparison of its own there.
	 */
	inline function asKnown(v:Dynamic, e:Null<Expr>):Dynamic {
		return v is AbstractValue && isBare(e) ? AbstractTools.underlying(v) : v;
	}

	/**
	 * @param t The type a member of the class running is declared with, or a local of one of its methods, or null.
	 * @param f The name of that.
	 * @return The type as it is written there: the same, or with what the class gives for the type parameters of the one it
	 *         extends.
	 */
	function asWritten(t:Null<CType>, f:String):Null<CType> {
		var around:Null<ScriptedClass> = viewed ?? ownerClass;
		if (around == null || !TypeParams.isOpen(t))
			return t;

		var home:ScriptedClass = TypeParams.home(around, f);
		return home == around ? t : TypeParams.seen(home.interp.absolute(t), home, around, null);
	}

	/** @return The type of a field of something of a type `bareType` told, or null. */
	function bareField(t:Null<CType>, f:String):Null<CType> {
		return switch (t) {
			case null: null;
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): bareField(inner, f);
			case CTPath(path, params):
				var reader:Interp = writtenIn;
				var named:Dynamic = reader.typeNamed(path.join('.'));
				if (!(named is ScriptedClass))
					fieldType(t, f);
				else {
					var from:ScriptedClass = cast named;
					bareSeen(from.variableType(f) ?? from.methodType(f), f, from, params == null ? null : params.map(reader.absolute));
				}
			case _: fieldType(t, f);
		}
	}

	/** @return The type of a member of a class as it is seen by what is given for the type parameters of that, or null when it takes one that is not known. */
	function bareSeen(t:Null<CType>, f:String, from:ScriptedClass, given:Null<Array<CType>>):Null<CType> {
		var home:ScriptedClass = TypeParams.home(from, f);
		if (!TypeParams.isOpen(t)) {
			writtenIn = home.interp;
			return t;
		}

		writtenIn = this;
		return given == null && from.hasParams() ? null : TypeParams.seen(home.interp.absolute(t), home, from, given);
	}

	/**
	 * @param callee What is called.
	 * @return The type of it by what is declared where it is written, and the type parameters it has of its own.
	 */
	function bareCallee(callee:Expr):Null<{t:Null<CType>, own:Array<String>}> {
		writtenIn = this;
		var around:Null<ScriptedClass> = viewed ?? ownerClass;

		switch (ExprTools.expr(callee)) {
			case EIdent(f) | EField({e: EIdent('this')}, f):
				var l:Null<Variable> = slot(f);
				if (l is LocalFunction)
					return {t: (cast l : LocalFunction).type(), own: []};
				if (around != null && around.methodType(f) != null)
					return {t: asWritten(around.methodType(f), f), own: around.ownParams(f)};
				return l == null ? null : {t: asWritten(Shapes.typeOf(l), f), own: []};

			case EField(owner, f):
				var named:Dynamic = namedBy(owner, f);
				if (named is ScriptedClass)
					return {t: (cast named : ScriptedClass).methodType(f), own: (cast named : ScriptedClass).ownParams(f)};

				var on:Null<CType> = bareType(owner);
				var own:Array<String> = switch (on) {
					case CTPath(['Null'], [CTPath(path, _)]) | CTPath(path, _):
						var of:Dynamic = writtenIn.typeNamed(path.join('.'));
						if (of is ScriptedClass)
							(cast of : ScriptedClass).ownParams(f);
						else
							Externs.ownParams(of is Class && path.length == 1 ? HaxeType.getClassName(of).split('.') : path, f);
					case _: [];
				}
				return {t: bareField(TypeParams.apart(on, own), f), own: own};

			case _:
				return null;
		}
	}

	/** @return The type a call gives by what is declared where it is written, or null when nothing there tells. */
	function bareResult(callee:Expr, args:Array<Expr>):Null<CType> {
		var called:Null<{t:Null<CType>, own:Array<String>}> = bareCallee(callee);
		return switch (called?.t) {
			case CTFun(takes, gives):
				if (called.own.length == 0 || !TypeParams.mentions(gives))
					gives;
				else {
					var given:Array<Null<CType>> = [for (_ in called.own) null];
					for (i => arg in args) {
						var t:Null<CType> = i < takes.length ? bareHanded(arg, takes[i]) : null;
						if (t != null)
							TypeParams.compare(takes[i], t, called.own, given, true);
					}
					writtenIn = this;
					var left:Array<String> = [for (i => name in called.own) if (given[i] == null) name];
					var names:Array<String> = [];
					TypeParams.name(gives, names);
					Lambda.exists(names, name -> left.contains(name)) ? null : TypeParams.filled(gives, called.own, given);
				}
			case _: null;
		}
	}

	/**
	 * @param e An argument as it is written.
	 * @param t What is taken there.
	 * @return Its type as `bareType` tells it. What a function answers that is written there is told by its parameters too.
	 */
	function bareHanded(e:Expr, t:CType):Null<CType> {
		return switch ([e.e, t]) {
			case [EFunction(_, _, _, _, _), CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner)]:
				bareHanded(e, inner);
			case [EFunction(args, body, _, ret, _), CTFun(takes, _)]:
				var answer:Null<CType> = ret;
				if (answer == null)
					switch (answeredBy(body).e) {
						case EReturn(given) | EBlock(_[_.length - 1] => {e: EReturn(given)}) if (given != null):
							var old:Int = declaredNames.length;
							for (i => arg in args) {
								var held:Variable = {ref: null};
								held.t = arg.t ?? (switch (takes[i]) {
									case CTNamed(_, inner): inner;
									case one: one;
								});
								declare(arg.name, held);
							}
							switch (answeredBy(body).e) {
								case EBlock(parts):
									for (part in parts)
										declareTold(part);
								case _:
							}
							answer = bareType(given) ?? madeThere(given);
							restore(old);
						case _:
					}
				writtenIn = this;
				answer == null ? null : CTFun(takes, answer);
			case _:
				bareType(e);
		}
	}

	/** @return The body of a function, without the `return` an arrow puts in front of a block. */
	static function answeredBy(body:Expr):Expr {
		return switch (body.e) {
			case EReturn(inner) if (inner != null && inner.e.match(EBlock(_))): inner;
			case _: body;
		}
	}

	/** Declares a variable without a value, for what is written behind it to be told by its type. */
	function declareTold(e:Expr):Void {
		switch (e.e) {
			case EVar(name, t, init, _, _, _, _):
				var held:Variable = {ref: null};
				held.t = t ?? (init == null ? null : bareType(init) ?? madeThere(init));
				writtenIn = this;
				declare(name, held);
			case _:
		}
	}

	/** @return The type of an expression with full paths when it holds something of an abstract and no type parameter, else null. */
	function madeThere(e:Expr):Null<CType> {
		var t:Null<CType> = declaredType(e);
		return t == null || TypeParams.mentions(t) || !(writtenIn.isAbstractType(t) || writtenIn.holdsAbstracts(t)) ? null : writtenIn.absolute(t);
	}

	/** @return What the import table has for the name of a value, also where a type is called the same. */
	function valueImported(id:String):Dynamic {
		var held:Dynamic = imports.kept(id);
		return besideType && isTypeValue(held) ? imports.kept(id + BESIDE_TYPE) ?? held : held;
	}

	/** @return The static function of another type a bare name is imported as, unless the class this runs for has a member of that name. */
	function imported(id:String):Null<Reference> {
		var named:Dynamic = valueImported(id);
		if (!(named is Reference))
			return null;

		var around:Null<ScriptedClass> = viewed ?? ownerClass;
		return switch ((cast named : Reference)) {
			case RProperty(of, _) if (of == around): cast named;
			case RProperty(_, _) if (around == null || !(around.declares(id) || around.hasMember(id))): cast named;
			case _: null;
		}
	}

	/**
	 * @param owner An object or a class as it is written.
	 * @param o It.
	 * @param f A variable of it.
	 * @return The type of that as the class of a script or of the host declares it, as `writtenIn` reads it, or null.
	 */
	function ownType(owner:Expr, o:Dynamic, f:String):Null<CType> {
		return scriptedType(owner, o, f) ?? hostedType(owner, o, f);
	}

	/** @return Like `ownType` for a class of a script. */
	function scriptedType(owner:Expr, o:Dynamic, f:String):Null<CType> {
		writtenIn = this;
		#if (hxscript_cppia || hxscript_hl)
		var source:Null<ScriptedClass> = o is IScriptedInstance ? null : sourceOf(staticHost(o));
		if (source != null)
			return through(owner, source.border.typeOf(f), f, source, o);
		#end
		if (o is ScriptedClass)
			return through(owner, memberType(o, f), f, declaring(o), o);
		return o is IScriptedInstance ? through(owner, memberType(o, f), f, declaring(o), o) : null;
	}

	/** @return Like `ownType` for a class of the host. */
	function hostedType(owner:Expr, o:Dynamic, f:String):Null<CType> {
		if (o is ScriptedClass)
			return null;
		writtenIn = this;
		var t:Null<CType> = Members.on(o, f);
		if (t == null || !TypeParams.mentions(t) || o is Class)
			return t;
		var full:Null<CType> = fieldType(valueType(owner, o), f);
		return full == null || TypeParams.mentions(full) ? t : full;
	}

	/** @return The type of a member that the class this runs for has from the class of the host it extends, or null. */
	function inheritedType(name:String):Null<CType> {
		writtenIn = this;
		return viewed == null || ownerClass != null && ownerClass.isOrExtends(viewed) ? hostedIn(ownerClass, name, typeArgs) : hostedIn(viewed, name, null);
	}

	/**
	 * @param from A class of a script, or null.
	 * @param name A member it has from the class of the host it extends, directly or not, or `new`.
	 * @param given What is given for the type parameters of `from`, with full paths, or null.
	 * @return The type of the member there, with full paths, or null when nothing is known of it.
	 */
	static function hostedIn(from:Null<ScriptedClass>, name:String, given:Null<Array<CType>>):Null<CType> {
		var t:Null<CType> = Members.of(hostBase(from), name);
		return TypeParams.mentions(t) ? TypeParams.hosted(t, from, given) : t;
	}

	/**
	 * @param owner What a member is asked of, as it is written.
	 * @param name The member.
	 * @param from The class of that.
	 * @param on That itself, where it is known.
	 * @return The same for what `owner` is declared to be, or is.
	 */
	function hostedOn(owner:Expr, name:String, from:ScriptedClass, ?on:Dynamic):Null<CType> {
		var t:Null<CType> = Members.of(hostBase(from), name);
		if (!TypeParams.mentions(t)) {
			writtenIn = this;
			return t;
		}

		var known:Null<CType> = valueType(owner, on);
		if (known != null)
			known = writtenIn.absolute(known);
		writtenIn = this;

		switch (known) {
			case CTPath(['Null'], [CTPath(path, params)]) | CTPath(path, params) if (params != null && params.length > 0):
				var named:Dynamic = typeNamed(path.join('.'));
				if (named is ScriptedClass && from.isOrExtends(cast named))
					return TypeParams.hosted(t, cast named, params);
				if (named is Class)
					return Members.member(path.join('.'), name, false, params) ?? t;
			case _:
		}

		on ??= namedBy(owner, name);
		return TypeParams.hosted(t, from, on is IScriptedInstance ? @:privateAccess (cast on : IScriptedInstance).__interp?.typeArgs : null);
	}

	/** @return The class of the host that a class of a script extends, directly or not, or null. */
	static function hostBase(type:Null<ScriptedClass>):Null<Class<Dynamic>> {
		var above:Dynamic = type;
		while (above is ScriptedClass)
			above = (cast above : ScriptedClass).extending;
		return above is Class ? cast above : null;
	}

	/** @return The type of a static variable that a bare name is imported as, as `writtenIn` reads it, or null. */
	function importedType(id:String):Null<CType> {
		return switch (imported(id)) {
			case RProperty(holder, f) if (holder is ScriptedClass || holder is Class): ownType({e: EIdent(id), pos: position}, holder, f);
			case _: null;
		}
	}

	/** @return The type a method answers that is called on something of a class of a script, by the type of that. */
	function resultIn(t:Null<CType>, method:String):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): resultIn(inner, method);
			case CTPath(['Array'] | ['Map'] | ['String'] | ['Dynamic'] | ['Int'] | ['Float'] | ['Bool'], _): null;
			case CTPath(path, params):
				var reader:Interp = writtenIn;
				var named:Dynamic = reader.typeNamed(path.length == 1 ? path[0] : path.join('.'));
				var given:Null<Array<CType>> = params == null ? null : params.map(reader.absolute);
				named is ScriptedClass ? asSeen(resultOf(cast named, method), method, cast named, given) ?? answerOf(hostedIn(cast named, method, given)) : null;
			case _: null;
		}
	}

	/** @return The type a method of a class, or of one it extends, is declared to answer. */
	function resultOf(t:Null<ScriptedClass>, method:String):Null<CType> {
		var above:Dynamic = t;
		while (above is ScriptedClass && !(cast above : ScriptedClass).declares(method))
			above = (cast above : ScriptedClass).extending;
		if (!(above is ScriptedClass))
			return null;

		writtenIn = (cast above : ScriptedClass).interp;
		return (cast above : ScriptedClass).returnType(method);
	}

	/**
	 * @param t The type of something walked or indexed.
	 * @return The type of what it holds, or null when it does not say.
	 */
	static function elementType(t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner): elementType(inner);
			case CTPath(['Array'] | ['List'] | ['Iterable'] | ['Iterator'], [inner]): inner;
			case CTPath(['haxe', 'ds', 'List' | 'Vector' | 'GenericStack'] | ['haxe', 'Rest'] | ['Rest'], [inner]): inner;
			case CTPath(['Map'] | ['haxe', 'ds', 'Map' | 'ObjectMap' | 'EnumValueMap' | 'BalancedTree'], [_, inner]): inner;
			case CTPath(['haxe', 'ds', 'StringMap'] | ['haxe', 'ds', 'IntMap'] | ['StringMap'] | ['IntMap'], [inner]): inner;
			case _: null;
		}
	}

	/** @return The type of the keys of a map, as `writtenIn` reads it, or null when it does not say. */
	function keyBehind(t:Null<CType>):Null<CType> {
		return switch (t) {
			case null: null;
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner): keyBehind(inner);
			case CTPath(['Map'] | ['haxe', 'ds', 'Map'], [key, _]): key;
			case CTPath(['haxe', 'ds', 'IntMap'] | ['IntMap'], [_]): CTPath(['Int'], null);
			case CTPath(['haxe', 'ds', 'StringMap'] | ['StringMap'], [_]): CTPath(['String'], null);
			case _:
				var meant:Null<CType> = behind(t);
				meant == null ? null : keyBehind(meant);
		}
	}

	/** @return Like `elementType`, also where a typedef of a script says so. */
	function elementBehind(t:Null<CType>):Null<CType> {
		return elementType(t) ?? elementType(behind(t));
	}

	/** @return What something walked or indexed is declared to hold or is noted for, as `writtenIn` reads it, or null. */
	function heldType(e:Expr, ?v:Dynamic):Null<CType> {
		var t:Null<CType> = valueType(e, v) ?? (v is ScriptedAbstractValue ? Shapes.ofBox(v) : null);
		return writtenIn.elementBehind(t) ?? (Shapes.any ? writtenIn.elementBeneath(t) : null);
	}

	/** @return What a value holds that lies underneath one of an abstract, where the abstract has no functions for its elements, or null. */
	function elementBeneath(t:Null<CType>):Null<CType> {
		switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner):
				return elementBeneath(inner);
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Array'] | ['Map'] | ['Void'] | ['Any'], _):
				return null;
			case CTPath(path, params):
				var named:Dynamic = typeNamed(path.length == 1 ? path[0] : path.join('.'));
				if (named is ScriptedTypedef)
					return elementBeneath(behind(t));
				if (!(named is ScriptedAbstract) || !isReady(cast named))
					return null;

				var of:ScriptedAbstract = cast named;
				if (of.ops.exists('[]') || of.ops.exists('[]='))
					return null;
				var under:Null<CType> = of.beneath(params == null ? null : params.map(absolute));
				return elementBehind(under) ?? elementBeneath(under);
			case _:
				return null;
		}
	}

	/**
	 * @param t The type of a value of an abstract, as `writtenIn` reads it, or null.
	 * @param by The method that walks it.
	 * @return What that answers, as `writtenIn` reads it, or null.
	 */
	function walkerIn(t:Null<CType>, by:String):Null<CType> {
		return switch (fieldType(t, by)) {
			case CTFun(_, ret): ret;
			case _: null;
		}
	}

	/** @return What the function that reads the elements of a value of an abstract answers, as `writtenIn` reads it, or null. */
	function indexedType(box:ScriptedAbstractValue):Null<CType> {
		var name:Null<String> = box.given == null ? null : box.owner.ops.get('[]');
		if (name == null)
			return null;

		writtenIn = this;
		return switch (fieldType(Shapes.ofBox(box), name)) {
			case CTFun(_, ret): settled(ret);
			case _: null;
		}
	}

	/**
	 * Takes the boxes off what something holds that is put into a list, a map or a structure compiled code may read, once it
	 * is known by a type what that is of.
	 *
	 * @param v What is put there.
	 * @param t The type of what is held there, or null when nothing tells it.
	 * @return It.
	 */
	inline function handedInto(v:Dynamic, t:Null<CType>):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		if (t != null && AbstractTools.nested && environment != null && environment.substituting && isHolding(v))
			AbstractTools.openInside(v);
		#end
		return v;
	}

	/**
	 * @param t A type.
	 * @return What a typedef of a script that it names stands for, with the full path of every type in it, or null.
	 */
	public function behind(t:Null<CType>):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): behind(inner);
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Array'] | ['Map'] | ['Void'] | ['Any'], _): null;
			case CTPath(path, params):
				typedefNamed(path.length == 1 ? path[0] : path.join('.'))?.meaning(params == null ? null : params.map(absolute));
			case _: null;
		}
	}

	/**
	 * @param held Something walked or indexed.
	 * @param v Its value.
	 * @return The type of what it holds when that is an abstract, else null.
	 */
	function abstractElement(held:Expr, ?v:Dynamic):Null<CType> {
		var t:Null<CType> = heldType(held, v);
		return writtenIn.isAbstractType(t) ? t : null;
	}

	/**
	 * Puts null back in the box of the abstract it is of.
	 *
	 * @param from The expression it was read from.
	 * @return It, or null when the expression is of no abstract.
	 */
	function reboxed(from:Expr):Dynamic {
		var t:Null<CType> = absentType(from);
		return t == null || !writtenIn.isAbstractType(t) ? null : writtenIn.nullOf(t);
	}

	/** @return A value read from where one of an abstract type is kept, in its box. */
	function asKept(v:Dynamic, t:CType):Dynamic {
		var made:Null<ScriptedAbstractValue> = madeOf(v, t);
		if (made != null)
			return made;
		return tryCast(v, t);
	}

	/**
	 * @param v What lies underneath a value of an abstract.
	 * @param t The type.
	 * @return That value, made without any conversion, or null when the type is no abstract of a script.
	 */
	function madeOf(v:Dynamic, t:Null<CType>):Null<ScriptedAbstractValue> {
		return switch (t) {
			case null | CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Array'] | ['Map'], _):
				null;
			case CTNamed(name, inner) if (Shapes.isUnknown(name)):
				var made:Null<ScriptedAbstractValue> = madeOf(v, inner);
				made == null || !made.owner.isOver(v) ? null : made;
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner):
				madeOf(v, inner);
			case CTPath(path, params) if (!(v is AbstractValue)):
				var named:Dynamic = typeNamed(path.length == 1 ? path[0] : path.join('.'));
				if (named is ScriptedAbstract)
					!isReady(cast named) ? null : (cast named : ScriptedAbstract).boxOf(v).give(givenIn(t, cast named));
				else if (named is ScriptedTypedef && (cast named : ScriptedTypedef).stands != null)
					params == null || params.length == 0
						? (cast named : ScriptedTypedef).checker.madeOf(v, (cast named : ScriptedTypedef).stands)
						: madeOf(v, (cast named : ScriptedTypedef).meaning(params.map(absolute)));
				else
					null;
			case _:
				null;
		}
	}

	/**
	 * @param t A type.
	 * @param of The abstract it names, itself or as what a typedef stands for.
	 * @return What it gives for the type parameters of that, with full paths, or null.
	 */
	function givenIn(t:CType, of:ScriptedAbstract):Null<Array<CType>> {
		if (of.params().length == 0)
			return null;

		return switch (absolute(t)) {
			case CTPath(['Null'], [CTPath(_, params)]) | CTPath(_, params): params;
			case _: null;
		}
	}

	/** @return What null is where a type is declared: 0 or false for a number, a truth value and an abstract over one, in its box. Else null. */
	function emptyOf(t:Null<CType>):Dynamic {
		return unsetHere(t) ?? (t == null ? null : (emptied(t) : Dynamic));
	}

	/** @return The same in the box of the abstract a type names, itself or by a typedef, for what is given there for its type parameters. */
	function emptied(t:CType):Null<ScriptedAbstractValue> {
		return switch (t) {
			case CTParent(inner) | CTNamed(_, inner):
				emptied(inner);
			case CTPath(['Dynamic'] | ['Array'] | ['String'] | ['Map'] | ['Null'], _):
				null;
			case CTPath(path, _):
				var full:Null<CType> = behind(t);
				var named:Dynamic = full == null ? typeNamed(path.length == 1 ? path[0] : path.join('.')) : null;
				if (full != null)
					emptied(full);
				else if (named is ScriptedAbstract && isReady(cast named))
					(cast named : ScriptedAbstract).empty(givenIn(t, cast named));
				else
					null;
			case _:
				null;
		}
	}

	/**
	 * @return A null in the box of the abstract a type names, whose methods can be called on it. Where null is among the values, it
	 *         stays null in those of an abstract that is declared over its type parameter, and is 0 or false in all others.
	 */
	function nullOf(t:CType):Dynamic {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner):
				abstractNamed(inner)?.empty(null) ?? madeOf(null, inner);
			case CTParent(inner) | CTNamed(_, inner):
				nullOf(inner);
			case _:
				var full:Null<CType> = behind(t);
				full == null ? emptied(t) ?? madeOf(null, t) : nullOf(full);
		}
	}

	/**
	 * @param t A type, or null.
	 * @return Whether it names an abstract, whose values an array or a map holds without what makes them one.
	 */
	function isAbstractType(t:Null<CType>):Bool {
		switch (t) {
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Array'] | ['Map'], _):
				return false;

			case CTPath(['Null'], [inner]):
				return isAbstractType(inner);

			case CTPath(path, _):
				var named:Dynamic = typeNamed(path.length == 1 ? path[0] : path.join('.'));
				if (named == null)
					return false;
				if (named is ScriptedTypedef && (cast named : ScriptedTypedef).stands != null)
					return (cast named : ScriptedTypedef).checker.isAbstractType((cast named : ScriptedTypedef).stands);
				return named is ScriptedAbstract;

			case CTNamed(_, inner) | CTOpt(inner) | CTParent(inner):
				return isAbstractType(inner);

			case _:
				return false;
		}
	}

	/**
	 * @param t The type of a variable or a parameter, or null.
	 * @return Whether it holds a value of an abstract as such: where no type is written, or one that stands for any.
	 */
	function keepsBoxes(t:Null<CType>):Bool {
		return switch (t) {
			case null | CTPath(['Dynamic'], [CTNamed(_, _)]): true;
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): keepsBoxes(inner);
			case _: isAbstractType(t);
		}
	}

	/**
	 * Whether a field is a `Float`, for an operation that carried past `Int`.
	 *
	 * The interpreter has the type of its own slots and not that of a field of a class the host compiled: Haxe keeps no
	 * field types at runtime. Where the value cannot tell either, `unknown` is true and the field counts as a `Float`:
	 * a total kept in a host's field is what scripts write, and wrapping it is a wrong number without a word. How many
	 * elements a text or a list has is an `Int` all the same.
	 *
	 * @param e The whole expression.
	 * @param owner The receiver expression, which is read rather than evaluated, so asking cannot run anything twice.
	 * @param f The field being read.
	 * @param unknown What to answer when nothing says.
	 * @return Whether to compute in `Float`.
	 */
	function fieldWidens(e:Expr, owner:Expr, f:String, unknown:Bool):Bool {
		var t:Null<CType> = countedType(e);
		if (t != null)
			return isDynamicType(t) || TypeParams.mentions(t) ? unknown : writtenIn.isFloatType(t);

		/** A name its members lack is a field of the host class this one extends, as unknown as any. */
		var isOwn:Bool = ExprTools.expr(owner).match(EIdent('this'));
		var from:Dynamic = isOwn || (!unknown && f == 'length') ? null : namedBy(owner, f);
		var held:Null<Variable> = isOwn ? (members == null ? null : members.get(f)) : slotOf(from, f);
		if (held != null)
			return promoting(held);
		return unknown && (isOwn || f != 'length' || !(from == null || from is String || from is Array || from is List || from is haxe.io.Bytes || from is StringBuf));
	}

	/**
	 * @param receiver A value a field is being read from.
	 * @param f The field's name.
	 * @return Its slot when the receiver is a class of a script or an instance carrying one, or null when the
	 *         receiver is something the host compiled and nothing at runtime says what its fields hold.
	 */
	function slotOf(receiver:Dynamic, f:String):Null<Variable> {
		if (receiver is ScriptedClass)
			return @:privateAccess (cast receiver : ScriptedClass).__vars?.get(f);
		if (!(receiver is IScriptedInstance))
			return null;

		var slots:Map<String, Variable> = @:privateAccess (cast receiver : IScriptedInstance).__vars;
		return slots == null ? null : slots.get(f);
	}

	/**
	 * @param l A slot.
	 * @return Whether it is declared as a `Float`, or without a type and with a `Float` in it.
	 */
	function promoting(l:Variable):Bool {
		return l.t == null ? l.castState == Variable.FLOATING || l.castState == Variable.UNSURE : isFloatType(l.t);
	}

	/**
	 * Notes on a variable declared without a type which numbers it holds, when its first value does not say so.
	 *
	 * @param l The variable.
	 * @param init What the value was read from.
	 */
	function noteNumbers(l:Variable, init:Expr):Void {
		switch (ExprTools.expr(init)) {
			case EArrayDecl(_) | EObject(_) | EFunction(_, _, _, _, _):
				noteLiteral(l, init, init);
			case _:
				if (Numbers.kind(l.ref) == Numbers.INT && Numbers.isUnsure(l.ref) && isFloat(init, false))
					l.castState = Variable.UNSURE;
		}
	}

	/**
	 * Multiplies with Haxe numeric promotion.
	 *
	 * @param a The left operand.
	 * @param b The right operand.
	 * @return `Int` when both operands are `Int`, otherwise `Float`.
	 */
	function numMul(a:Dynamic, b:Dynamic, ?e1:Expr, ?e2:Expr):Dynamic {
		var left:Int = Numbers.kind(a);
		var right:Int = Numbers.kind(b);
		if (left == Numbers.INT && right == Numbers.INT)
			return (a : Int) * (b : Int);
		if ((left == Numbers.NONE || right == Numbers.NONE) && (a is AbstractValue || b is AbstractValue))
			return abstractArith("*", a, b, e1, e2);
		var product:Float = (a : Float) * (b : Float);
		return Numbers.isBeyond(product) && e1 != null && isHashed(e1) ? Numbers.mulBits(a, b) : product;
	}

	/**
	 * Modulo with Haxe numeric promotion.
	 *
	 * @param a The left operand.
	 * @param b The right operand.
	 * @return `Int` when both operands are `Int`, otherwise `Float`.
	 */
	function numMod(a:Dynamic, b:Dynamic, ?e1:Expr, ?e2:Expr):Dynamic {
		var left:Int = Numbers.kind(a);
		var right:Int = Numbers.kind(b);
		if (left == Numbers.INT && right == Numbers.INT)
			return (a : Int) % (b : Int);
		if ((left == Numbers.NONE || right == Numbers.NONE) && (a is AbstractValue || b is AbstractValue))
			return abstractArith("%", a, b, e1, e2);
		return (a : Float) % (b : Float);
	}

	/**
	 * Takes the remainder of two values already in hand, on the same terms `addValues` gives: by zero there is none of an
	 * `Int`, and that of a `Float` is not a number. A `Float` keeps the sign of what was divided, also where nothing is left.
	 *
	 * @param a The left value.
	 * @param b The right value.
	 * @param e1 The expression `a` came from.
	 * @param e2 The expression `b` came from.
	 * @return The remainder.
	 */
	function modValues(a:Dynamic, b:Dynamic, e1:Expr, e2:Expr):Dynamic {
		if (isVague(a, b) || isAbsent(a, b, e1, e2))
			return abstractArith("%", a, b, e1, e2);

		if (Numbers.kind(a) == Numbers.INT && Numbers.kind(b) == Numbers.INT) {
			var x:Int = a;
			var y:Int = b;
			if (y == 0 && isEitherFloat(e1, e2, x, y))
				return Math.NaN;
			if (y != 0 && x < 0 && x % y == 0 && isAnyFloat(e1, e2))
				return x * 0.0;
		}

		return numMod(a, b, e1, e2);
	}

	/**
	 * Divides. Division is always `Float` in Haxe, even for two `Int`s.
	 *
	 * @param a The dividend.
	 * @param b The divisor.
	 * @param e1 The expression `a` came from, when there is one.
	 * @param e2 The expression `b` came from.
	 * @return The `Float` quotient.
	 */
	inline function numDiv(a:Dynamic, b:Dynamic, ?e1:Expr, ?e2:Expr):Dynamic {
		if (isServed(a, b, e1, e2))
			return abstractArith("/", a, b, e1, e2);
		return (a : Float) / (b : Float);
	}

	/**
	 * Builds the binary- and assignment-operator tables.
	 *
	 * Arithmetic routes through the `num*` helpers so results keep Haxe's numeric type (an `Int`
	 * operation stays an `Int`) instead of decaying to `Float` through untyped `Dynamic` math.
	 */
	/**
	 * Evaluates a binary operation.
	 *
	 * **Dispatched on length and first character, not on the token.** This used to be a
	 * `Map<String, Expr->Expr->Dynamic>` built per interpreter, so every operator a script evaluated
	 * cost a string hash, a null test and a call through a closure field, and every interpreter
	 * allocated thirty-eight closures and a map before running anything. A scripted class gets its own
	 * interpreter, so that was thirty-eight per class as well.
	 *
	 * Switching on the token itself is worse than the map it replaces: hxcpp lays a string switch out
	 * as a chain of comparisons, so `<` in a loop condition was paying for every operator declared
	 * ahead of it. Both switches here are over integers, which it lays out as jump tables, and no
	 * operator is compared against a string at all.
	 *
	 * @param op The operator token.
	 * @param e1 Its left side.
	 * @param e2 Its right side.
	 * @return The result.
	 */
	function binop(op:String, e1:Expr, e2:Expr, ?t:CType):Dynamic {
		var c:Int = StringTools.fastCodeAt(op, 0);
		var by:Null<CType> = t != null && ScriptedAbstract.converting && isPromoted(op, t) ? t : null;

		switch (op.length) {
			case 1:
				switch (c) {
					case '+'.code:
						return addExpr(e1, e2, by);
					case '-'.code:
						return subExpr(e1, e2, by);
					case '*'.code:
						var a:Dynamic = expr(e1, by);
						return multiplyValues(a, expr(e2, by), e1, e2);
					case '/'.code:
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
						return numDiv(a, b, e1, e2);
					case '%'.code:
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
						return modValues(a, b, e1, e2);
					case '<'.code:
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, wantedBeside(a, e1, e2));
						if (areWhole(a, b))
							return (a : Int) < (b : Int);
						return isServed(a, b, e1, e2) ? abstractCmp("<", a, b, e1, e2) : isLess(a, b);
					case '>'.code:
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, wantedBeside(a, e1, e2));
						if (areWhole(a, b))
							return (a : Int) > (b : Int);
						return isServed(a, b, e1, e2) ? abstractCmp(">", a, b, e1, e2) : isGreater(a, b);
					case '='.code:
						return assign(e1, e2);
					case '&'.code:
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
						return isServed(a, b, e1, e2) ? abstractArith("&", a, b, e1, e2) : Numbers.toBits(a) & Numbers.toBits(b);
					case '|'.code:
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
						return isServed(a, b, e1, e2) ? abstractArith("|", a, b, e1, e2) : Numbers.toBits(a) | Numbers.toBits(b);
					case '^'.code:
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
						return isServed(a, b, e1, e2) ? abstractArith("^", a, b, e1, e2) : Numbers.toBits(a) ^ Numbers.toBits(b);
				}

			case 2:
				var d:Int = StringTools.fastCodeAt(op, 1);

				switch (c) {
					case '='.code:
						if (d == '='.code) {
							var a:Dynamic = expr(e1), b:Dynamic = compared(a, e1, e2);
							if (areWhole(a, b))
								return (a : Int) == (b : Int);
							return isCompared(a, b, e1, e2) ? abstractEq(a, b, e1, e2) : eqValues(a, b);
						}
					case '!'.code:
						if (d == '='.code) {
							var a:Dynamic = expr(e1);
							return unequal(a, compared(a, e1, e2), e1, e2);
						}
					case '<'.code:
						if (d == '='.code) {
							var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, wantedBeside(a, e1, e2));
							if (areWhole(a, b))
								return (a : Int) <= (b : Int);
							return isServed(a, b, e1, e2) ? abstractCmp("<=", a, b, e1, e2) : isAtMost(a, b);
						}
						if (d == '<'.code) {
							var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
							return isServed(a, b, e1, e2) ? abstractArith("<<", a, b, e1, e2) : Numbers.toBits(a) << Numbers.toBits(b);
						}
					case '>'.code:
						if (d == '='.code) {
							var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, wantedBeside(a, e1, e2));
							if (areWhole(a, b))
								return (a : Int) >= (b : Int);
							return isServed(a, b, e1, e2) ? abstractCmp(">=", a, b, e1, e2) : isAtLeast(a, b);
						}
						if (d == '>'.code) {
							var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
							return isServed(a, b, e1, e2) ? abstractArith(">>", a, b, e1, e2) : Numbers.toBits(a) >> Numbers.toBits(b);
						}
					case '&'.code:
						if (d == '&'.code) return holds(e1) && holds(e2);
					case '|'.code:
						if (d == '|'.code) return holds(e1) || holds(e2);
					case 'i'.code:
						if (d == 's'.code) {
							var v:Dynamic = expr(e1), t:Dynamic = typeTested(e2) ?? expr(e2);
							if (!(t is ScriptedAbstract))
								v = AbstractTools.underlying(v);
							return #if (haxe_ver >= 4.2) Std.isOfType #else Std.is #end (v, t);
						}
						if (d == 'n'.code) {
							var operands:Array<Dynamic> = [expr(e1, by), expr(e2, by)];
							writtenAs = [e1, e2];
							var result:Dynamic = operate('in', operands);
							writtenAs = null;
							return result == undeclared ? error(EInvalidOp(op)) : result;
						}
					case '?'.code:
						if (d == '?'.code) return insteadOfNull(e1, e2, t);
				}

				if (d == '='.code)
					return evalAssignOp(op, e1, e2);

			case 3:
				if (c == '.'.code)
					return new IntIterator(AbstractTools.underlying(expr(e1)), AbstractTools.underlying(expr(e2)));

				/**
				 * `>>>` is the only three-character operator that is not a compound assignment, and it
				 * shares its first two characters with `>>=`. The last one is what separates them.
				 */
				if (StringTools.fastCodeAt(op, 2) != '='.code) {
					if (c == '>'.code) {
						var a:Dynamic = expr(e1, by), b:Dynamic = expr(e2, by);
						return isServed(a, b, e1, e2) ? abstractArith(">>>", a, b, e1, e2) : Numbers.toBits(a) >>> Numbers.toBits(b);
					}

					return error(EInvalidOp(op));
				}

				return evalAssignOp(op, e1, e2);

			case 4:
				return evalAssignOp(op, e1, e2);
		}

		return error(EInvalidOp(op));
	}

	/** Evaluates one expression, and where that gives null another one, of which Haxe wants what the first one is. */
	function insteadOfNull(e1:Expr, e2:Expr, t:Null<CType>):Dynamic {
		var v:Dynamic = expr(e1, t);
		if (unwinding)
			return v;
		if (v != null)
			return isReleased(e1) ? firmed(v, e1) : v;

		var by:Null<CType> = wantedBeside(null, e1, e2);
		if (by == null && t != null && ScriptedAbstract.converting && isAbstractType(t) && abstractOf(e1) == null) {
			var told:Null<CType> = shownAs(null, e1);
			if (told != null)
				return expr(e2, Ways.opened(told, this));
		}
		return branchAs(expr(e2, by ?? t), t, e2);
	}

	/**
	 * @param v What `a op b` gives where `a op= b` stands.
	 * @param was What is in `a`.
	 * @param e2 The expression `b` came from.
	 * @return It as a value of the abstract `a` is of. Beside something declared `Dynamic` it is taken for that as it is.
	 */
	function putBack(v:Dynamic, was:Dynamic, e2:Expr):Dynamic {
		if (v == null || v is AbstractValue || !(was is ScriptedAbstractValue))
			return v;

		var box:ScriptedAbstractValue = cast was;
		return isDynamic(e2) ? box.owner.fromAny(v, box.given) : box.owner.fromValue(v, box.given);
	}

	/**
	 * Combines the current and right-hand values of a compound assignment.
	 *
	 * The target's own declaration decides an overflow here, which is the same rule `addExpr` applies
	 * and the same reason: `t += n` on a `var t:Float` is a total being accumulated, and nothing about
	 * the values says so once a whole `Float` reads back as an `Int`.
	 *
	 * Asking whether it widens costs a slot lookup and sometimes a reach into the receiver, and only
	 * an addition that carried past `Int` cares about the answer. So the operands come in as
	 * expressions and the question is asked where it is needed rather than on the way in: measured on
	 * `s += o.a`, asking every time cost 15%.
	 *
	 * @param op The compound operator token.
	 * @param v1 The current value.
	 * @param v2 The right-hand value.
	 * @param e1 The target expression, for deciding a carry.
	 * @param e2 The right-hand expression, for the same.
	 * @return The combined value.
	 */
	function combine(op:String, v1:Dynamic, v2:Dynamic, e1:Expr, e2:Expr):Dynamic {
		if (fillsIn(op)) {
			var made:Dynamic = v1 ?? (isChanging(v2, e2) ? firmed(v2, e2) : v2);
			converting = v1 == null ? e2 : null;
			convertingFrom = this;
			return made;
		}

		if (op == '+=' && areWhole(v1, v2))
			return addValues(v1, v2, e1, e2);

		v1 = asKnown(v1, e1);
		v2 = asKnown(v2, e2);
		if (isServed(v1, v2, e1, e2))
			return putBack(abstractArith(op.substr(0, op.length - 1), v1, v2, e1, e2), v1, e2);

		switch (op) {
			case "+=":
				return addValues(v1, v2, e1, e2);
			case "-=":
				return subValues(v1, v2, e1, e2);
			case "*=":
				return multiplyValues(v1, v2, e1, e2);
			case "/=":
				return numDiv(v1, v2, e1, e2);
			case "%=":
				return modValues(v1, v2, e1, e2);
			case "&=":
				return Numbers.toBits(v1) & Numbers.toBits(v2);
			case "|=":
				return Numbers.toBits(v1) | Numbers.toBits(v2);
			case "^=":
				return Numbers.toBits(v1) ^ Numbers.toBits(v2);
			case "<<=":
				return Numbers.toBits(v1) << Numbers.toBits(v2);
			case ">>=":
				return Numbers.toBits(v1) >> Numbers.toBits(v2);
			case ">>>=":
				return Numbers.toBits(v1) >>> Numbers.toBits(v2);
			default:
				return error(EInvalidOp(op));
		}
	}

	/**
	 * Assigns to a top-level name: writes through a property mirror, sets an existing variable, or (in
	 * global-define mode at top level) defines a new one; otherwise errors.
	 *
	 * @param name The variable name.
	 * @param v The value to assign.
	 * @return The assigned value.
	 */
	function setVar(name:String, v:Dynamic):Dynamic {
		if (hosted != null && hosted.exists(name))
			return setMember(parent, name, v);

		var iv:Dynamic = imports.kept(name);
		if (besideType && isTypeValue(iv))
			iv = imports.kept(name + BESIDE_TYPE) ?? iv;
		if (iv != null) {
			if (iv is Reference) {
				switch (cast(iv, Reference)) {
					case RProperty(t, f):
						return setMember(t, f, v);
					default:
				}
			}

			error(ECustom('Invalid assign'));
		}

		if (variables.exists(name) || (outer != null && outer.variables.exists(name))) {
			var vv:Dynamic = variables.kept(name) ?? outer?.variables.kept(name);
			if (vv is Reference) {
				switch (cast(vv, Reference)) {
					case RProperty(t, f):
						return setMember(t, f, v);
					default:
				}
			}

			variables.set(name, v);
		} else {
			if (parent != null && parentFields.exists(name))
				return setMember(parent, name, v);

			if (stack.length <= 1 && defineGlobals) {
				variables.set(name, v);
				return v;
			}

			if (outer != null && outer.imports.exists(name))
				return outer.setVar(name, v);

			error(EUnknownVariable(name));
		}

		return v;
	}

	/**
	 * Writes a member named without its object: its storage inside its own setter and under
	 * `@:bypassAccessor`, else whatever an assignment to it does.
	 *
	 * @param o The object or class it belongs to.
	 * @param f Its name.
	 * @param v The value.
	 * @return What the assignment answers.
	 */
	function setMember(o:Dynamic, f:String, v:Dynamic):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		var home:Dynamic = staticHost(o);
		var crossing:Null<Crossing> = crossingOf(home, f);
		if (crossing != null && !crossing.isFunction)
			return crossing.back(storeMember(home, f, crossing.put(v, converting, convertingFrom)));
		#end
		return storeMember(o, f, v);
	}

	/** Writes a member through its setter, unless that is what writes it or the script goes past it. See `setMember`. */
	function storeMember(o:Dynamic, f:String, v:Dynamic):Dynamic {
		if (v is AbstractValue && !(o is ScriptedClass) && slotOf(o, f) == null)
			v = toHost(v, settled(Members.on(o, f)));
		if (writing == f || getMeta(':bypassAccessor') != null) {
			Reflect.setField(o, f, v);
			return v;
		}

		return Fields.assign(o, f, v);
	}

	/**
	 * Evaluates `e1 = e2`, targeting a local, a top-level variable, a field, or a map/array element.
	 *
	 * @param e1 The assignment target.
	 * @param e2 The value expression.
	 * @return The assigned value.
	 */
	function assign(e1:Expr, e2:Expr):Dynamic {
		switch (ExprTools.expr(e1)) {
			case EIdent(id):
				return assignName(id, slot(id), e2);
			case EField(e, f, _):
				var o:Dynamic = owning(expr(e)) ?? absentIn(e, f, '.=');
				return assignField(e1, e, f, o, e2);
			case EArray(e, index):
				var arr:Dynamic = expr(e) ?? absentIn(e, null, '[]=');
				return assignElement(e1, e, index, arr, keyOf(index, e, arr), e2);
			default:
				return error(EInvalidOp("="));
		}
	}

	/** Evaluates `id = e2`, where `l` is the slot of that name, or null when it is none of a local. */
	function assignName(id:String, l:Null<Variable>, e2:Expr):Dynamic {
		var v:Dynamic = null;
		var t:Null<CType> = l == null ? importedType(id) ?? inheritedType(id) : l.t ?? (Shapes.any ? Shapes.markOf(l) : null);
		if (l == null && t != null)
			t = writtenIn.absolute(t);
		if (TypeParams.isOpen(t)) {
			writtenIn = this;
			t = settled(asMine(t, id));
			v = into(e2, t);
			tellOpen(t, e2, v);
		} else
			v = expr(e2, t);
		if (unwinding)
			return null;
		if (l?.t == null && (isUntold(t) ? isChanging(v, e2) : v == null || !(v is AbstractValue) && isReleased(e2)))
			v = firmed(v, e2);
		if (Shapes.waits && t != null)
			tellPlace(e2, v, () -> absolute(t));
		if (l != null && l.r == null && l.t == null && Shapes.any && Shapes.isFree(l) && l.set == null && isHolding(v)) {
			var state:Null<CType> = Shapes.of(v) == null ? openLiteral(e2, v) ?? toldWhole(e2) : null;
			if (state != null)
				Shapes.mark(l, state);
		}
		if (l == null && v != null && !(v is AbstractValue) && Members.isMaking(id))
			v = madeForHost(v, e2, t);
		converting = e2;
		convertingFrom = this;
		v = (l != null) ? writeLocal(l, id, v) : setVar(id, v);
		converting = null;
		return v;
	}

	/**
	 * Evaluates `e.f = e2`, right after `e`.
	 *
	 * @param e1 The target as it is written.
	 * @param e What the field is of.
	 * @param f The field.
	 * @param o The value of `e`.
	 * @param e2 The value expression.
	 * @return The assigned value.
	 */
	function assignField(e1:Expr, e:Expr, f:String, o:Dynamic, e2:Expr):Dynamic {
		var from:Null<{index:Expr, owner:Dynamic, key:Dynamic}> = elementOf;
		var asked:Null<CType> = TypeParams.any ? openType(e, o, f) : null;
		var open:Null<CType> = asked == null ? null : settled(asked);
		var isLeft:Bool = open != null && isLeftThere(e2, open);
		var v:Dynamic = isLeft ? expr(e2) : open != null ? into(e2, open) : expr(e2, wantsType(e2) ? targetType(o, f, e) : null);
		if (unwinding)
			return null;
		var held:Null<CType> = null;
		if (!isLeft && (v != null || asked == null) && !(o is IScriptedInstance || o is AbstractValue && !isHanded(o, f))) {
			var known:Null<CType> = fieldType(valueType(e, o), f);
			held = tellOpen(known, e2, v) ?? (v is AbstractValue ? settled(Members.on(o, f)) : null);
			v = handedInto(asDeclared(v, held, e2), held);
		}
		if (isUntold(held) && isChanging(v, e2) && (v == null || slotOf(o, f)?.t == null) && !(o is ScriptedAbstractValue && !isHanded(o, f)))
			v = firmed(v, e2);
		if (asked != null)
			tellOpen(asked, e2, v);
		if (v != null && !(v is AbstractValue) && Members.isMaking(f) && !(o is ScriptedClass) && slotOf(o, f) == null)
			v = madeForHost(v, e2, settled(Members.on(o, f)));
		var isBoxed:Bool = v is AbstractValue;
		reassigned = null;
		converting = e2;
		convertingFrom = this;
		var alone:Dynamic = o == null ? aloneIn(e, f, 'set_$f') : null;
		v = alone == null ? set(o, f, v) : ask(null, alone, [null, v]);
		converting = null;
		if (asked != null && (v == null || Numbers.kind(v) == Numbers.FLOAT))
			v = standingFor(v, siteOf(e1, e1), e2, 1);
		if (open != null)
			v = boxedAs(v, open);
		else if (isBoxed)
			v = placed(v, e1, o);
		if (reassigned != null) {
			elementOf = from;
			keepReassigned(e, o);
		}
		return v;
	}

	/**
	 * Evaluates `e[index] = e2`, right after `e` and `index`.
	 *
	 * @param e1 The target as it is written.
	 * @param e What has the element.
	 * @param index The index or the key.
	 * @param arr The value of `e`.
	 * @param at The value of `index`.
	 * @param e2 The value expression.
	 * @return The assigned value. Null that a map was given is 0 or false there where it holds numbers or truth values, see `Origin.firmBack`.
	 */
	function assignElement(e1:Expr, e:Expr, index:Expr, arr:Dynamic, at:Dynamic, e2:Expr):Dynamic {
		var v:Dynamic = expr(e2, wantsType(e2) ? wantedAt(e, arr, e2) : null);
		if (unwinding)
			return null;
		if (arr is Array || arr is IMap || arr is AbstractValue) {
			var held:Null<CType> = tellOpen(heldType(e, arr), e2, v);
			if (Shapes.waits && arr is IMap) {
				var reader:Interp = writtenIn;
				tellOpen(keyBehind(valueType(e, arr)), index, at);
				writtenIn = reader;
			}
			if (v != null || !isHandedOn(e, arr, e2))
				v = handedInto(asDeclared(v, held, e2), held);
			if (v is ScriptedClass && isClassType(held))
				v = Lending.given(v);
			if (v == null || held == null && (arr is AbstractValue ? isReleased(e2) : isChanging(v, e2)))
				v = firmed(v, e2, false, !(arr is Array));
		}
		reassigned = null;
		converting = arr is AbstractValue ? e2 : null;
		fillGap(e, index, arr, at, v);
		convertingFrom = this;
		if (converting != null)
			writtenAs = [e, index, e2];
		v = writeHeld(arr, at, v, e);
		writtenAs = null;
		converting = null;
		if (reassigned != null)
			keepReassigned(e, arr);
		return v == null && !(arr is Array) ? nothingOf(e1, true) : v;
	}

	/**
	 * Evaluates `e1 ??= e2`, which is an assignment where there is nothing yet.
	 *
	 * @param op The operator's token.
	 * @param e1 The assignment target.
	 * @param e2 The value expression.
	 * @return What is there, or the assigned value.
	 */
	function fillIn(op:String, e1:Expr, e2:Expr):Dynamic {
		switch (ExprTools.expr(e1)) {
			case EIdent(id):
				var l:Variable = slot(id);
				var v:Dynamic = l != null ? readLocal(l, id) : expr(e1);
				return v != null ? v : assignName(id, l, e2);
			case EField(e, f, _):
				var o:Dynamic = owning(expr(e)) ?? absentIn(e, f, '.');
				var from:Null<{index:Expr, owner:Dynamic, key:Dynamic}> = elementOf;
				var read:Dynamic = o == null ? aloneIn(e, f, 'get_$f') : null;
				var v:Dynamic = placed(read == null ? get(o, f) : ask(null, read, [null]), e1, o);
				elementOf = from;
				return v != null ? v : assignField(e1, e, f, o, e2);
			case EArray(e, index):
				var arr:Dynamic = expr(e) ?? absentIn(e, null, '[]');
				var at:Dynamic = keyOf(index, e, arr);
				var v:Dynamic = placed(readFrom(arr, at, e, index), e1, arr);
				return v != null ? v : assignElement(e1, e, index, arr, at, e2);
			default:
				return error(EInvalidOp(op));
		}
	}

	/**
	 * Evaluates what goes into a place whose type a type parameter stands for, which takes any value as it is.
	 *
	 * @param e The expression.
	 * @param t What is given for the type parameter there, with full paths, or null.
	 * @return The value, converted when that is an abstract. Null stays null where no abstract has a function for it.
	 */
	function into(e:Expr, t:Null<CType>):Dynamic {
		var v:Dynamic = expr(e, t);
		if (t == null || v == null && !ScriptedAbstract.converting || unwinding)
			return v;
		writtenIn = this;
		return asDeclared(v, v == null ? CTPath(['Null'], [t]) : t, e);
	}

	/**
	 * @param owner An object as it is written.
	 * @param o It.
	 * @param f A variable of it.
	 * @return What is given there for the type parameters in the type of that, with full paths, or null when the type has none.
	 */
	function openType(owner:Expr, o:Dynamic, f:String):Null<CType> {
		var from:Dynamic = declaring(o);
		if (!(from is ScriptedClass) || !(cast from : ScriptedClass).isGeneric)
			return null;

		writtenIn = this;
		var t:Null<CType> = #if (hxscript_cppia || hxscript_hl) sourceOf(o) != null ? (cast from : ScriptedClass).border.typeOf(f) : #end memberType(o, f);
		return TypeParams.isOpen(t) ? through(owner, t, f, cast from, o) : null;
	}

	/**
	 * Converts a value put into a structure, a list or a map to the abstract that is declared there.
	 *
	 * @param v The value.
	 * @param t What is declared, as `writtenIn` reads it, or null.
	 * @param from The expression the value came from.
	 * @return It, converted when the type is an abstract.
	 */
	function asDeclared(v:Dynamic, t:Null<CType>, from:Expr):Dynamic {
		if (StructInit.any)
			v = StructInit.taken(v, t, writtenIn);
		var reader:Interp = writtenIn;
		if (t == null)
			return v;
		if (v is AbstractValue && Shapes.waits && Shapes.isPlain(t))
			v = firmed(v, from);
		if (!reader.isAbstractType(t))
			return v is AbstractValue ? reader.leftFor(v, t) : v == null ? placedAs(v, t, from, reader) : fitting(v, t, from, reader);
		return placedAs(v, t, from, reader);
	}

	/**
	 * Has a value out of `Dynamic` be what is declared where it is put, as Haxe does there. Any other value stays as it is,
	 * whatever is declared.
	 *
	 * @param v The value, which is of no abstract and not null.
	 * @param t What is declared, as `reader` reads it.
	 * @param from What the value was written as.
	 * @param reader The interpreter of the module the type is written in.
	 * @return It as that.
	 * @throws InterpException When Haxe makes nothing of that kind of it.
	 */
	function fitting(v:Dynamic, t:CType, from:Expr, reader:Interp):Dynamic {
		if (Shapes.waits && Shapes.isPlain(t))
			return isReleased(from) ? firmed(v, from) : v;
		return !Config.typedMode || !isReleased(from) || reader.isHeldBy(v, t) && !reader.isAbstractType(t) ? v : placedAs(v, t, from, reader);
	}

	/** @return Whether a value can stay as it is where a type is declared, as far as Haxe looks at one that comes out of `Dynamic`. */
	function isHeldBy(v:Dynamic, t:Null<CType>):Bool {
		return switch (t) {
			case null | CTAnon(_) | CTPath(['Dynamic'] | ['Any'], _): true;
			case CTPath(['Int'], _): Numbers.kind(v) == Numbers.INT;
			case CTPath(['Float'], _): Numbers.kind(v) == Numbers.FLOAT;
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner) | CTNamed(_, inner): isHeldBy(v, inner);
			case CTPath(path, _) if (path.length > 0 && isStructural(typeNamed(path.join('.')))): true;
			case _: isOf(v, t);
		}
	}

	/** @return Whether a type is a name for a structure. */
	static inline function isStructural(type:Dynamic):Bool {
		return type is ScriptedTypedef && (cast type : ScriptedTypedef).structural;
	}

	/**
	 * Takes the value a branch, a block or a case gives for what the whole is wanted as, where a function of an abstract
	 * says how: that goes by what is written there. One out of `Dynamic` becomes what is wanted as well, or where nothing is
	 * what the other branches are.
	 *
	 * @param v The value.
	 * @param t What is wanted, or null.
	 * @param from What it was written as.
	 * @return The value as that type takes it, or the same where nothing has a say.
	 */
	function branchAs(v:Dynamic, t:Null<CType>, from:Expr):Dynamic {
		if (unwinding)
			return v;

		var isLeft:Bool = t == null || !ScriptedAbstract.converting;
		if ((isLeft || !isAbstractType(t)) && isReleased(from))
			v = firmed(v, from);
		if (isLeft)
			return v;

		if (v == null) {
			converting = from;
			convertingFrom = this;
			var made:Dynamic = ofNothing(t);
			converting = null;
			if (made == null)
				siteOf(from, from).isSettled = true;
			return made;
		}
		if (isAbstractType(t))
			return placedAs(v, t, from, this);
		return v is AbstractValue ? leftFor(v, t) : v;
	}

	/**
	 * Makes a value one of the type of the place it goes to.
	 *
	 * @param v The value.
	 * @param t The type.
	 * @param from What it was written as here, or null.
	 * @param reader The interpreter of the module the type is written in.
	 * @return The value as that type takes it.
	 */
	function placedAs(v:Dynamic, t:CType, from:Null<Expr>, reader:Interp):Dynamic {
		if (from != null && Shapes.waits && (v == null || v is AbstractValue) && Shapes.isPlain(t)) {
			v = firmed(v, from);
			if (v != null && !(v is AbstractValue))
				return v;
		}

		converting = from;
		convertingFrom = this;
		var made:Dynamic = reader.tryCast(v, t);
		converting = null;
		return made;
	}

	/**
	 * What the method of an abstract left in `this` when it assigned it, for whoever called the method to keep. Null
	 * when it did not.
	 */
	static var reassigned:Null<Variable> = null;

	/** @return What `reassigned` holds, for a caller outside the interpreter, which it is given up to. */
	public static function takeReassigned():Null<Variable> {
		var left:Null<Variable> = reassigned;
		reassigned = null;
		return left;
	}

	/** Where the last value of an abstract came from that was read from an array or a map. */
	var elementOf:Null<{index:Expr, owner:Dynamic, key:Dynamic}> = null;

	/**
	 * Puts what a method left in `this` where the value it was called on came from. That is no assignment: a setter does
	 * not hear of it. What a getter gives Haxe has nothing changed in, so there it is one.
	 *
	 * @param from The expression the value came from.
	 * @param held The value.
	 */
	function keepReassigned(from:Expr, held:Dynamic):Void {
		var left:Dynamic = reassigned.r;
		reassigned = null;

		if (!(held is ScriptedAbstractValue))
			return;

		put(from, (cast held : ScriptedAbstractValue).owner.boxOf(left).give((cast held : ScriptedAbstractValue).given));
	}

	/**
	 * Writes a value where an expression reads one. What reads none, such as a call, is left alone.
	 *
	 * @param target The expression.
	 * @param v The value.
	 */
	function put(target:Expr, v:Dynamic):Void {
		switch (ExprTools.expr(target)) {
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				if (l != null)
					isAside(l) ? keepIn(l, v) : writeLocal(l, id, v);
				else
					switch (imported(id)) {
						case RProperty(holder, f): putIn(holder, f, v);
						case _ if (hosted != null && hosted.exists(id)): putIn(parent, id, v);
						case _: setVar(id, v);
					}
			case EField(e, f, _):
				putIn(owning(expr(e)), f, v);
			case EArray(_, index) if (elementOf != null && elementOf.index == index):
				writeElement(elementOf.owner, elementOf.key, v);
			case EArray(e, index):
				var held:Dynamic = expr(e);
				writeElement(held, keyOf(index, e, held), v);
			case EParent(inner):
				put(inner, v);
			case _:
		}
	}

	/** Writes a variable of an object or a class for `put`. */
	function putIn(o:Dynamic, f:String, v:Dynamic):Void {
		if (!isAside(o is ScriptedClass ? @:privateAccess (cast o : ScriptedClass).__vars?.get(f) : slotOf(o, f), o, f)) {
			set(o, f, v);
			return;
		}

		metas.push({name: ':privateAccess', params: null});
		bare++;
		directly(() -> set(o, f, v));
		metas.pop();
	}

	/**
	 * @param held A variable of a script, or null for one of a compiled class.
	 * @param o The object or the class that has the latter.
	 * @param f Its name.
	 * @return Whether an assignment to it is not what puts a value where reading it finds one.
	 */
	function isAside(held:Null<Variable>, ?o:Dynamic, ?f:String):Bool {
		if (held != null)
			return held.set != null && held.set != 'default' && held.get != 'get' && held.get != 'dynamic';

		var isType:Bool = o is Class;
		var type:Null<Class<Dynamic>> = isType ? cast o : o is AbstractValue || o is IScriptedType ? null : HaxeType.getClass(o);
		return type != null && !(isType ? HaxeType.getClassFields(type) : HaxeType.getInstanceFields(type)).contains('get_$f');
	}

	/**
	 * Applies `a op= b` through an abstract that declares that operator itself, which changes the value rather than
	 * having it assigned.
	 *
	 * @param op The operator.
	 * @param target What it is applied to.
	 * @param v Its value.
	 * @param e2 The right-hand expression.
	 * @return The result, or `undeclared`, with nothing evaluated then.
	 */
	function operateOn(op:String, target:Expr, v:Dynamic, e2:Expr):Dynamic {
		if (!(v is ScriptedAbstractValue) || !(cast v : ScriptedAbstractValue).owner.operators.exists(op))
			return undeclared;

		var from:Null<{index:Expr, owner:Dynamic, key:Dynamic}> = elementOf;
		var operands:Array<Dynamic> = [v, expr(e2)];
		reassigned = null;
		writtenAs = [target, e2];
		var result:Dynamic = operate(op, operands);
		writtenAs = null;
		if (reassigned != null) {
			elementOf = from;
			keepReassigned(target, v);
		}

		return result;
	}

	/**
	 * @param op A compound assignment's token.
	 * @return Whether it is the one that writes only where null is. Its text is not written here: a C or C++ compiler may
	 *         read those three characters in a constant as another one.
	 */
	public static inline function fillsIn(op:String):Bool {
		return op.length == 3 && StringTools.fastCodeAt(op, 1) == '?'.code;
	}

	/**
	 * Evaluates a compound assignment `e1 op= e2` against a local, variable, field, or element.
	 *
	 * @param op The compound operator token.
	 * @param e1 The assignment target.
	 * @param e2 The right-hand expression.
	 * @return The new value.
	 */
	function evalAssignOp(op:String, e1:Expr, e2:Expr):Dynamic {
		if (fillsIn(op))
			return fillIn(op, e1, e2);

		var v;
		switch (ExprTools.expr(e1)) {
			case EIdent(id):
				var l:Variable = slot(id);
				v = (l != null) ? readLocal(l, id) : expr(e1);
				if (v is AbstractValue) {
					var changed:Dynamic = operateOn(op, e1, v, e2);
					if (changed != undeclared)
						return changed;
				}

				v = changedBy(op, v, combine(op, v, expr(e2), e1, e2), e1, e2);
				v = l != null ? writeLocal(l, id, v) : setVar(id, v);
			case EField(e, f, _):
				var obj:Dynamic = owning(expr(e)) ?? absentIn(e, f, '.');
				var from:Null<{index:Expr, owner:Dynamic, key:Dynamic}> = elementOf;
				var read:Dynamic = obj == null ? aloneIn(e, f, 'get_$f') : null;
				var written:Dynamic = obj == null ? aloneIn(e, f, 'set_$f') : null;
				v = asParameter(placed(read == null ? get(obj, f) : ask(null, read, [null]), e1, obj), e1);
				if (v is AbstractValue) {
					var changed:Dynamic = operateOn(op, e1, v, e2);
					if (changed != undeclared)
						return changed;
				}

				v = changedBy(op, v, combine(op, v, expr(e2), e1, e2), e1, e2);
				reassigned = null;
				v = placed(written == null ? set(obj, f, v) : ask(null, written, [null, v]), e1, obj);
				if (reassigned != null) {
					elementOf = from;
					keepReassigned(e, obj);
				}
			case EArray(e, at):
				var arr:Dynamic = expr(e) ?? absentIn(e, null, '[]');
				var index:Dynamic = keyOf(at, e, arr);
				v = placed(elementAs(readFrom(arr, index, e, at), e, at, arr, index), e1, arr);
				if (v is AbstractValue) {
					elementOf = {index: at, owner: arr, key: index};
					var changed:Dynamic = operateOn(op, e1, v, e2);
					if (changed != undeclared)
						return changed;
				}

				v = changedBy(op, v, combine(op, v, expr(e2), e1, e2), e1, e2);
				reassigned = null;
				fillGap(e, at, arr, index, v);
				if (arr is AbstractValue && ScriptedAbstract.converting)
					writtenAs = [e, at, null];
				v = placed(writeHeld(arr, index, v, e), e1, arr);
				writtenAs = null;
				if (reassigned != null)
					keepReassigned(e, arr);
			default:
				return error(EInvalidOp(op));
		}
		return v;
	}

	/**
	 * @param op An operator that assigns.
	 * @param before What its left side held.
	 * @param v What it makes of that.
	 * @param e1 The left side.
	 * @param e2 The right side.
	 * @return What the left side holds from then on: an `Int` stays one when something out of `Dynamic` is added.
	 */
	inline function changedBy(op:String, before:Dynamic, v:Dynamic, e1:Expr, e2:Expr):Dynamic {
		return op == '+=' && Numbers.kind(before) == Numbers.INT && Numbers.kind(v) == Numbers.FLOAT && isReleased(e2)
			&& typeTold(e1).match(CTPath(['Int'], _) | CTPath(['Null'], [CTPath(['Int'], _)])) ? Numbers.toInt(v) : v;
	}

	/**
	 * Reads a local/field value, honouring its property getter and access rules (`null`/`never`/`get`/
	 * `dynamic`/`default`).
	 *
	 * @param id The variable or field name.
	 * @param map The slot map to read from; defaults to the names the innermost frame sees.
	 * @return The value, or null if the slot doesn't exist.
	 */
	public function getLocal(id:String, ?map:Map<String, Variable>):Dynamic {
		var l:Null<Variable> = (map != null) ? map.get(id) : (frameLocals == null ? null : slot(id));
		if (l == null)
			return null;

		return readLocal(l, id);
	}

	/**
	 * Reads an already-resolved slot, honouring its property accessor.
	 *
	 * @param l The slot.
	 * @param id Its name, for the accessor call and for error reporting.
	 * @return The value.
	 */
	function readLocal(l:Variable, id:String):Dynamic {
		if (l.get == null)
			return l.whole();

		switch (l.get) {
			case 'null':
				if (accessingInterp != this && !lets(accessingInterp, id))
					throw 'This expression cannot be accessed for reading';
				return l.whole();
			case 'never':
				throw 'This expression cannot be accessed for reading';
				return null;
			case 'get' | 'dynamic':
				if (reading == id || getMeta(':bypassAccessor') != null)
					return l.whole();

				if (isOwnMember('get_$id'))
					return callOwn('get_$id', [itself()]);

				var getter:Dynamic = accessor('get_$id');
				if (getter != null)
					return runAccessor(getter, [], id, null);

				error(ECustom('Method get_$id required by property $id is missing'));
				return null;
			case 'default' | null:
				return l.whole();
			default:
				throw 'Invalid property accessor';
				return null;
		}
	}

	/**
	 * Finds the function behind a property.
	 *
	 * @param name Its name, `get_` or `set_` and the property's.
	 * @return The function: a local one, else the instance's or class's own, which is the last override, else one
	 *         declared at the top of a script. Null when there is none.
	 */
	function accessor(name:String):Dynamic {
		var held:Null<Variable> = frameLocals.get(name);
		if (held == null && members != null)
			held = members.get(name);
		if (held == null && frameMembers != null)
			held = frameMembers.get(name);

		return held != null ? held.r : variables.kept(name);
	}

	/**
	 * Runs the function behind a property.
	 *
	 * One built here knows which property is its own. A compiled one reaches its storage through this
	 * interpreter, so it is noted here for the length of the call.
	 *
	 * @param fun The getter or setter.
	 * @param args Its arguments.
	 * @param reads The property, for a getter.
	 * @param writes The property, for a setter.
	 * @return What it answered.
	 */
	function runAccessor(fun:Dynamic, args:Array<Dynamic>, reads:Null<String>, writes:Null<String>):Dynamic {
		var wasReading:Null<String> = reading;
		var wasWriting:Null<String> = writing;
		reading = reads;
		writing = writes;

		var answer:Dynamic = null;
		var failure:Null<haxe.Exception> = null;
		try {
			answer = ask(this, fun, args);
		} catch (e:haxe.Exception) {
			failure = e;
		}

		reading = wasReading;
		writing = wasWriting;
		if (failure != null)
			rethrow(failure);

		return answer;
	}

	/**
	 * Writes a value into a variable slot: checks the value against the slot's declared type, then
	 * keeps the abstract box in step with the stored value.
	 *
	 * A slot holding an abstract keeps the wrapper in `a` and the boxed value in `r`, and reads
	 * prefer `a`, so a write that left `a` alone would keep handing back the replaced value.
	 *
	 * @param l The slot to write.
	 * @param v The new value.
	 * @return The assigned value.
	 */
	inline function store(l:Variable, v:Dynamic):Dynamic {
		if (l.t != null)
			v = enforce(l, v);
		else if (Shapes.isMarked(l) && v != null && l.a == null && !(v is AbstractValue))
			v = asNoted(l, v);

		if (l.a != null || Numbers.kind(v) == Numbers.NONE && v is AbstractValue)
			return storeBoxed(l, v);

		l.r = v;
		if (l.t == null && Shapes.any && Shapes.isFree(l))
			Shapes.keep(l, v);
		return v;
	}

	/**
	 * @param l A variable without a value of an abstract in it.
	 * @param v What is put into it, which is none either.
	 * @return It as one of the abstract the variable is noted to be of, where that takes it, else as it is.
	 */
	function asNoted(l:Variable, v:Dynamic):Dynamic {
		var t:Null<CType> = Shapes.markOf(l);
		if (t == null || !isAbstractType(t))
			return v;

		var like:Null<ScriptedAbstractValue> = madeOf(v, t);
		return like != null && like.owner.accepts(v) ? tryCast(v, t) : v;
	}

	/**
	 * Notes on a variable declared without a type what its first value is of, which is what Haxe takes for its type.
	 *
	 * @param l The variable.
	 * @param v The value.
	 * @param init What was written for it.
	 */
	function noteFirst(l:Variable, v:Dynamic, init:Expr):Void {
		if (v == null && isNothing(init))
			noteLater(l, init);
		if (Shapes.any && l.castState == -1 && isHolding(v) && Shapes.of(v) == null) {
			var open:Null<CType> = openLiteral(init, v);
			if (open != null) {
				Shapes.mark(l, open);
				return;
			}
		}

		if (Shapes.any && !(v is AbstractValue || v is Float || v is String || v is Bool) && !init.e.match(ECast(_, null))) {
			if (v == null || Shapes.of(v) == null) {
				var known:Null<CType> = toldFully(init, declaredType(init));
				if (known == null && v == null && Shapes.absent != null && ExprTools.expr(init).match(ECall(_, _)))
					Shapes.mark(l, Shapes.absent);
				else if (known != null && v == null && (writtenIn.isAbstractType(known) || ScriptedAbstract.converting && !isDynamicType(known)))
					Shapes.mark(l, writtenIn.absolute(known));
				else if (known != null && writtenIn.holdsAbstracts(known))
					v == null ? Shapes.mark(l, writtenIn.absolute(known)) : Shapes.note(v, writtenIn.absolute(known));
				else if (known != null && ScriptedAbstract.converting && (v is Array || v is IMap || v is List) && l.castState == -1)
					Shapes.mark(l, writtenIn.absolute(known));
			}
			Shapes.keep(l, v);
		}
		if (v is AbstractValue && isBare(init))
			Shapes.mark(l, BARE);
		else if (TypeParams.any && init.e.match(ENew(_, _)) && l.castState == -1) {
			var made:Null<CType> = bareType(init);
			if (TypeParams.mentions(made))
				Shapes.mark(l, absolute(made));
		}
		if (Numbers.VAGUE && v != null)
			noteNumbers(l, init);
	}

	/**
	 * @param e What a variable without a type is given first.
	 * @param v Its value.
	 * @return The type of an empty list or map, or of an object with type parameters, in which what it will hold is left
	 *         open until its first use tells. Null for everything else.
	 */
	function openLiteral(e:Expr, v:Dynamic):Null<CType> {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): openLiteral(inner, v);
			case ETernary(_, a, b) | EIf(_, a, b): openLiteral(a, v) ?? (b == null ? null : openLiteral(b, v));
			case ESwitch(_, cases, _) if (cases.length > 0): openLiteral(cases[0].expr, v);
			case ENew(path, _) if (v is IScriptedInstance):
				var given:Null<Array<CType>> = @:privateAccess (cast v : IScriptedInstance).__interp?.typeArgs;
				given != null && TypeParams.mentionsAny(given) ? CTPath(path.split('.'), given) : null;
			case ENew(path, _) if (typeNamed(path) is ScriptedClass):
				var of:ScriptedClass = cast typeNamed(path);
				writtenIn = this;
				if (!of.hasParams())
					null;
				else
					switch (openAt(e, () -> CTPath(['Dynamic', ''], [for (_ in typeParams(of)) Shapes.unknown()]))) {
						case CTPath(_, params):
							var full:CType = absolute(CTPath(path.split('.'), params));
							stillOpen(full) ?? (holdsAbstracts(full) ? full : null);
						case _: null;
					}
			case ECall(callee, args):
				openResult(e, callee, args) ?? stillOpen(valueType(e, v)) ?? openAnswer(e);
			case _: stillOpen(declaredType(e));
		}
	}

	/** @return What a function of the host answers when nothing it is given tells a type parameter of it, which is left open, else null. */
	function openAnswer(e:Expr):Null<CType> {
		#if target.static
		var t:Null<CType> = declaredType(e);
		if (!TypeParams.mentions(t) || TypeParams.isName(t))
			return null;

		var written:Null<CType> = typeTold(e);
		if (!TypeParams.mentions(written) || TypeParams.isName(written))
			return null;

		var own:Array<String> = namesIn(t);
		var left:Array<String> = [for (name in namesIn(written)) if (name == Origin.UNKNOWN || own.contains(name)) name];
		if (left.length == 0 || Lambda.exists(own, Shapes.isUnknown))
			return null;

		return switch (openAt(e, () -> CTPath(['Dynamic', ''], [for (_ in left) Shapes.unknown()]))) {
			case CTPath(_, params): TypeParams.filled(written, left, params);
			case _: null;
		}
		#else
		return null;
		#end
	}

	/** @return A type, as `writtenIn` reads it, with full paths when something in it is not known yet and nothing else is a type parameter, else null. */
	function stillOpen(t:Null<CType>):Null<CType> {
		if (!Shapes.waits || t == null || !TypeParams.mentions(t) || TypeParams.isName(t))
			return null;
		for (name in namesIn(t))
			if (!Shapes.isUnknown(name))
				return null;
		return writtenIn.absolute(t);
	}

	/**
	 * @param e A call.
	 * @param callee What is called.
	 * @param args The arguments as written.
	 * @return What it answers when that is of a type parameter of its own: one that no argument tells stays open. Null when
	 *         nothing in it is of an abstract or open.
	 */
	function openResult(e:Expr, callee:Expr, args:Array<Expr>):Null<CType> {
		var called:Null<{t:Null<CType>, own:Array<String>}> = bareCallee(callee);
		var reader:Interp = writtenIn;
		return switch (called?.t) {
			case CTFun(takes, gives) if (called.own.length > 0 && TypeParams.mentions(gives)):
				var given:Array<Null<CType>> = [for (_ in called.own) null];
				for (i => arg in args) {
					var t:Null<CType> = i < takes.length ? declaredType(arg) : null;
					if (t == null && i < takes.length) {
						var written:Null<CType> = functionType(arg);
						if (written != null)
							TypeParams.compare(takes[i], writtenIn.absolute(written), called.own, given);
						t = bareHanded(arg, takes[i]);
					}
					if (t != null)
						TypeParams.compare(takes[i], writtenIn.absolute(t), called.own, given, true);
				}
				var left:Array<CType> = switch (openAt(e, () -> CTPath(['Dynamic', ''], [for (_ in called.own) Shapes.unknown()]))) {
					case CTPath(_, params): params;
					case _: [];
				}
				writtenIn = reader;
				var full:CType = TypeParams.filled(gives, called.own, [for (i => t in given) t ?? left[i]]);
				!TypeParams.mentions(full) && holdsAbstracts(full) ? writtenIn.absolute(full) : stillOpen(full);
			case _: null;
		}
	}

	/** @return What a comprehension adds each time. */
	static function yielded(e:Expr):Expr {
		return switch (e.e) {
			case EParent(inner) | EFor(_, _, inner) | EForGen(_, inner) | EWhile(_, inner) | EDoWhile(_, inner) | EIf(_, inner, null) | EBlock([inner]): yielded(inner);
			case _: e;
		}
	}

	/** @return Whether a comprehension adds things whose type their first use tells. */
	static function yieldsOpen(e:Expr):Bool {
		return switch (yielded(e).e) {
			case EIdent('null') | EArrayDecl([]) | ENew(_, []): true;
			case _: false;
		}
	}

	/** @return The type left open at a literal, which is the same each time that is run. What is written may tell it before anything is put there. */
	function openAt(e:Expr, make:Void->CType):CType {
		e.site ??= new Site(null, null, null, 0, 0);
		if (e.site.open == null) {
			e.site.open = make();
			foretell(e, e.site.open);
		}
		return e.site.open = Shapes.resolved(e.site.open);
	}

	/**
	 * Takes note of what is written about a type that was left open: Haxe goes by where something is used first in the
	 * text, whenever that is run.
	 *
	 * @param e The literal it was left open at.
	 * @param open The type.
	 */
	function foretell(e:Expr, open:CType):Void {
		var reader:Interp = writtenIn;
		var t:Null<CType> = typeTold(e);
		if (t != null) {
			var learned:Told = {names: namesIn(open).filter(Shapes.isUnknown), given: []};
			switch ([open, t]) {
				case [CTPath(['Dynamic', ''], left), CTPath(_, given)]:
					if (given != null && given.length == left.length && e.e.match(ENew(_, _)))
						for (i => one in left)
							TypeParams.compare(one, given[i], learned.names, learned.given);
				case _:
					TypeParams.compare(open, t, learned.names, learned.given);
			}
			writtenIn = this;
			keepOpen(learned);
		}
		writtenIn = reader;
	}

	/** Notes on a variable that begins with nothing what is written to be put into it first, where that is of an abstract or holds such values. */
	function noteLater(l:Variable, e:Expr):Void {
		if (!Shapes.any || l.castState != -1 || l.r != null)
			return;

		var t:Null<CType> = typeTold(e);
		if (t != null && !TypeParams.mentions(t) && (isAbstractType(t) || holdsAbstracts(t)))
			Shapes.mark(l, t);
	}

	/**
	 * Takes note of what a value tells about what was left open in the type of the place it goes to.
	 *
	 * @param t The type of the place, or null.
	 * @param e The value as it is written.
	 * @param v The value.
	 * @return The type as it is known then, or null when nothing is known of it.
	 */
	function tellOpen(t:Null<CType>, e:Expr, v:Dynamic):Null<CType> {
		if (!Shapes.waits || t == null || v == null || !TypeParams.mentions(t))
			return t;

		var learned:Told = {names: [], given: []};
		TypeParams.name(t, learned.names);
		learned.names = learned.names.filter(Shapes.isUnknown);
		if (learned.names.length == 0)
			return t;
		var reader:Interp = writtenIn;
		tell(learned, t, e, v);
		keepOpen(learned);
		writtenIn = reader;
		return settled(Shapes.resolved(t));
	}

	/**
	 * Takes note of what a typed place tells about what was left open in the type of the value it gets.
	 *
	 * @param e The value as it is written.
	 * @param v The value.
	 * @param wanted Tells the type of the place, with full paths, or null.
	 */
	function tellPlace(e:Expr, v:Dynamic, wanted:Void->Null<CType>):Void {
		if (!Shapes.waits || !isHolding(v))
			return;

		var of:Null<CType> = valueType(e, v);
		if (of == null || !TypeParams.mentions(of))
			return;

		var learned:Told = {names: [], given: []};
		TypeParams.name(of, learned.names);
		learned.names = learned.names.filter(Shapes.isUnknown);
		if (learned.names.length == 0)
			return;
		of = writtenIn.absolute(of);
		writtenIn = this;
		TypeParams.compare(of, wanted(), learned.names, learned.given, true);
		for (i => t in learned.given)
			if (t != null && Lambda.exists(namesIn(t), name -> !Shapes.isUnknown(name)))
				learned.given[i] = null;
		keepOpen(learned);
	}

	/** @return Whether only a type parameter tells of what type an expression is, or something in a literal. */
	function hasBare(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner) | EBinop('=>', _, inner): hasBare(inner);
			case EArrayDecl(parts): Lambda.exists(parts, hasBare);
			case EObject(fields): Lambda.exists(fields, field -> hasBare(field.e));
			case _: isBare(e);
		}
	}

	/** @return The type parameters in a type. */
	static function namesIn(t:CType):Array<String> {
		var names:Array<String> = [];
		TypeParams.name(t, names);
		return names;
	}

	/** Takes note of what the arguments of a call told about types left open. */
	function keepOpen(learned:Told):Void {
		for (i => name in learned.names) {
			var t:Null<CType> = learned.given[i];
			if (t != null && Shapes.isUnknown(name))
				Shapes.tell(name, isAbstractType(t) ? CTNamed(name, t) : TypeParams.mentions(t) || holdsAbstracts(t) ? t : Shapes.PLAIN);
		}
	}

	/** The type of a variable of which only a type parameter tells what it holds, see `bareType`. */
	static final BARE:CType = CTPath(['Dynamic'], [CTNamed('T', CTPath(['Dynamic'], null))]);

	/**
	 * Writes into a slot holding an abstract, or an abstract into a slot, replacing or clearing its box. A variable
	 * declared without a type is of the type its first value was of, so another one is converted to that.
	 *
	 * @param l The slot to write.
	 * @param v The new value.
	 * @return The assigned value.
	 */
	function storeBoxed(l:Variable, v:Dynamic):Dynamic {
		if (l.t == null && v == null)
			Shapes.mark(l, Shapes.ofBox(l.a));
		else if (l.t == null && l.a != null && !(v is AbstractValue))
			v = AbstractTools.alike(l.a, v);
		else if (l.t == null && l.a == null && l.r != null)
			v = AbstractTools.openTo(v, l.r is String ? 'String' : (l.r is Bool ? 'Bool' : (l.r is Int ? 'Int' : 'Float'))) ?? v;

		if (v is AbstractValue) {
			l.a = v;
			l.r = v.__a;
		} else {
			l.a = null;
			l.r = v;
		}
		return v;
	}

	/**
	 * Writes a variable of an object or a class as reflection does: past its setter, and what lies underneath a value of
	 * an abstract into a box of its own.
	 *
	 * @param l The slot to write.
	 * @param v The new value.
	 * @return The assigned value.
	 */
	function keepIn(l:Variable, v:Dynamic):Dynamic {
		if (v != null && l.t != null && !(v is AbstractValue) && isAbstractType(l.t))
			v = asKept(v, l.t);

		return l.a != null || v is AbstractValue ? storeBoxed(l, v) : l.r = v;
	}

	/**
	 * Gives a variable of a class its first value, bound the way a local `var` is.
	 *
	 * The value sees the names of its class, and nothing a function has declared. Without one the variable keeps what
	 * it was made with, see `unset`.
	 *
	 * @param l The variable.
	 * @param v Its declaration.
	 * @param names The names of its class.
	 * @param stored Whether it holds a value of its own, which not every property does.
	 * @param name Its name.
	 * @param isLater Whether the value comes later, and only the type is noted now.
	 */
	function fill(l:Variable, v:VarDecl, names:Map<String, Variable>, stored:Bool, name:String, isLater:Bool = false):Void {
		var value:Dynamic = null;
		var bound:Null<Variable> = null;

		if (v.expr == null || isLater) {
			if (!stored) {
				l.t = v.type;
				return;
			}
			bound = bindDeclared(l.r, v.type);
		} else {
			var frame:StackFrame = stack.first();
			var around:Null<Map<String, Variable>> = frameMembers;
			var declared:Int = declaredNames.length;
			var outer:Null<String> = frame.valued;
			var failure:Null<haxe.Exception> = null;
			var caller:Interp = running;
			frame.members = names;
			frameMembers = names;
			frame.valued = name;
			running = this;

			try {
				value = exprReturn(v.expr, v.type);
				converting = value == null ? null : v.expr;
				convertingFrom = this;
				bound = bindDeclared(value, v.type);
			} catch (e:haxe.Exception) {
				failure = e;
			}

			converting = null;
			frame.members = around;
			frameMembers = around;
			frame.valued = outer;
			running = caller;
			if (failure != null) {
				restore(declared);
				rethrow(failure);
			}
		}

		l.r = bound.r;
		l.a = bound.a;
		if (bound.t != null)
			l.t = bound.t;
		else if (v.expr != null)
			noteFirst(l, value, v.expr);
	}

	/**
	 * Gives a static what it held in the world before.
	 *
	 * @param l The static.
	 * @param v Its declaration.
	 * @param held What it held.
	 * @param isForeign Whether there is something in that of a script as it was before, which no type of this world takes.
	 * @return Whether it holds that now, which its type may no longer take.
	 */
	function goOn(l:Variable, v:VarDecl, held:Dynamic, isForeign:Bool):Bool {
		if (isForeign) {
			l.r = held;
			l.t = v.type;
			return true;
		}

		var bound:Null<Variable> = null;
		var made:Dynamic = null;
		try {
			made = held == null ? null : madeOf(held, v.type);
			bound = bindDeclared(made ?? held, v.type);
		} catch (d:Defer) {
			throw d;
		} catch (e:haxe.Exception) {
			return false;
		}

		l.r = bound.r;
		l.a = bound.a;
		if (bound.t != null)
			l.t = bound.t;
		else if (v.expr != null)
			noteFirst(l, made ?? held, v.expr);
		return true;
	}

	/**
	 * Gives the variables of one class of an instance their first values, which is how its constructor begins.
	 *
	 * @param t The class.
	 * @param names The names it sees.
	 */
	function fillAll(t:ScriptedClass, names:Map<String, Variable>):Void {
		var caller:ScriptedClass = viewed;
		var calledAt:Position = position;
		var callerInterp:Interp = running;
		var level:Int = stack.length;
		var old:Int = declaredNames.length;
		var constructing:Bool = superConstructorAllowed;
		var wasReading:Null<String> = reading;
		var wasWriting:Null<String> = writing;
		var wasReturning:Null<CType> = returns;
		var outerMetas:Metadata = metas;
		var failure:Null<haxe.Exception> = null;

		Blame.depth++;
		if (t != caller)
			see(t);
		pushStack(SMethod(t.path, 'new'), null, names);
		superConstructorAllowed = false;
		reading = null;
		writing = null;
		returns = null;
		metas = [];
		running = this;
		if (callerInterp != null)
			position = callerInterp.position;

		try {
			for (field in t.firstValues.fields)
				switch (field.kind) {
					case KVar(v): fill(names.get(field.name), v, names, ScriptedClass.isStored(field, v), field.name);
					case KFunction(_):
				}
		} catch (e:haxe.Exception) {
			failure = e;
		}

		if (failure != null) {
			converting = null;
			pushStack();
			Blame.note(failure, stack);
		}

		restore(old);
		if (stack.length > level)
			shiftStack();
		superConstructorAllowed = constructing;
		reading = wasReading;
		writing = wasWriting;
		returns = wasReturning;
		metas = outerMetas;
		position = calledAt;
		running = callerInterp;
		Blame.depth--;
		if (t != caller)
			see(caller);

		if (failure != null)
			rethrow(failure);
	}

	/** Does something before a function is called, without what the call notes about its arguments getting lost. */
	function keepCall(work:Void->Void):Void {
		var boxes:Null<Array<Dynamic>> = passing;
		var given:Null<Array<Null<Expr>>> = written;
		var from:Null<Interp> = writtenBy;
		passing = null;
		written = null;
		work();
		passing = boxes;
		written = given;
		writtenBy = from;
	}

	/**
	 * @param t The type a variable of a class is declared with, if any.
	 * @return What it reads before anything was written to it: 0 for a number and false for a truth value, which is what
	 *         Haxe has on every platform that knows such types.
	 */
	public static function unset(t:Null<CType>):Dynamic {
		return switch (t) {
			case CTPath(['Int'], _) | CTPath(['UInt'], _): 0;
			case CTPath(['Float'] | ['Single'], _): 0.0;
			case CTPath(['Bool'], _): false;
			case CTParent(inner): unset(inner);
			case _: null;
		}
	}

	/** @return The same for a type written with the names seen here, which may be a typedef for a number or a truth value. */
	public function unsetHere(t:Null<CType>):Dynamic {
		return switch (t) {
			case _ if (Origin.isPart(t)): 0;
			case CTPath(['Int'] | ['UInt'] | ['Float'] | ['Single'] | ['Bool'], _): unset(t);
			case CTPath(['Null'] | ['Dynamic'] | ['Any'] | ['String'] | ['Array'] | ['Map'], _): null;
			case CTPath(_, _): unset(behind(t));
			case CTParent(inner) | CTNamed(_, inner): unsetHere(inner);
			case _: null;
		}
	}

	/** What was run here that belongs to no class, the last first. */
	var programs:Array<Outline> = [];

	/** How many of these are kept. */
	static inline var PROGRAMS:Int = 64;

	/** @return Where an expression of what runs is written, or null when that is not known. */
	function placeOf(e:Expr):Null<Spot> {
		var around:Null<ScriptedClass> = viewed ?? ownerClass;
		if (around != null)
			return around.outline().find(e);

		for (program in programs) {
			var at:Null<Spot> = program.find(e);
			if (at != null)
				return at;
		}
		return null;
	}

	/** What finds out the types in the script by itself that was asked about last, and what the names stood for then, see `siteOf`. */
	var teller:Null<{by:Origin, root:Expr, stamp:Int, revision:Int}> = null;

	/**
	 * @param at Where something is written that is asked about, or null when that is not known.
	 * @return What finds out the types there: in the class that runs, or in a script by itself. It is kept for as long as the
	 *         names stand for the same.
	 */
	function telling(?at:Spot):Origin {
		var around:Null<ScriptedClass> = viewed ?? ownerClass;
		if (around != null)
			return around.telling();
		if (at == null)
			return new Origin(this, null);

		var stamp:Int = imports.stamp();
		var revision:Int = environment == null ? 0 : environment.revision;
		if (teller == null || teller.root != at.root || teller.stamp != stamp || teller.revision != revision || teller.by.isBusy())
			teller = {
				by: new Origin(this, null),
				root: at.root,
				stamp: stamp,
				revision: revision
			};
		return teller.by;
	}

	/** @return The type of something by all that is written: what it begins with, and what is done with it first. Null when that does not tell. */
	function typeTold(e:Expr):Null<CType> {
		var place:Site = siteOf(e, e);
		if (!place.isAsked) {
			var at:Null<Spot> = placeOf(e);
			place.full = at == null ? null : telling(at).of(at);
			place.isAsked = true;
		}
		return place.full;
	}

	/** @return What the default value of a parameter without a written type tells of it, which is what Haxe takes for its type, or null. */
	function valued(p:Argument):Null<CType> {
		var place:Site = siteOf(p.value, p.value);
		if (!place.isAsked) {
			place.full = telling().of(new Spot(p.value));
			place.isAsked = true;
		}
		return place.full;
	}

	/**
	 * @param v What a script puts somewhere.
	 * @param from What gave it, as it is written.
	 * @return Whether it may become something else by what was first there where no type is written, see `firmed`.
	 */
	inline function isChanging(v:Dynamic, from:Expr):Bool {
		return v == null || v is AbstractValue || isReleased(from);
	}

	/** @return Whether something that is written gives a value out of `Dynamic`, see `isFromDynamic`. That is worked out once. */
	function isReleased(from:Expr):Bool {
		switch (from.e) {
			case EConst(_) | EArrayDecl(_) | EObject(_) | ENew(_, _) | EFunction(_, _, _, _, _):
				return false;
			case _:
		}

		var place:Site = siteOf(from, from);
		return place.isReleased ??= Config.typedMode && isFromDynamic(from);
	}

	/**
	 * What null, a value of an abstract or one out of `Dynamic` becomes that a script puts where no type is written, so that
	 * what was first there tells what else goes there.
	 *
	 * @param v The value.
	 * @param from What gave it, as it is written.
	 * @param isSought Whether it is only looked for there: what comes out of `Dynamic` may be another object then.
	 * @param isKeyed Whether a map gets it by its key, which Haxe lets have the word null and makes it 0 as well.
	 * @return What the abstract makes of it for that place, or what it is as the type of that, see `Origin.taken`. Else 0 or
	 *         false for null where Haxe has a number or a truth value, see `Origin.firm`, and the value as it is elsewhere.
	 * @throws InterpException When it comes out of `Dynamic` and is nothing of what goes there.
	 */
	@:noinline function firmed(v:Dynamic, from:Expr, isSought:Bool = false, isKeyed:Bool = false):Dynamic {
		if (v == null && (!isKeyed && isNothing(from) || !Config.typedMode #if !target.static || !ScriptedAbstract.converting #end))
			return null;

		var place:Site = siteOf(from, from);
		if (!place.isPut)
			putInPlace(place, from);

		if (v != null)
			return place.putAs == null ? v : v is AbstractValue ? asLearned(v, place.putAs) : isSought && !isBasic(place.putAs) ? v : fitting(v, place.putAs, from, this);
		if (place.putAs == null || isKeyed && isNothing(from) || !ScriptedAbstract.converting)
			return place.put;

		converting = from;
		convertingFrom = this;
		var made:Dynamic = ofNothing(place.putAs);
		converting = null;
		return made ?? place.put;
	}

	/** Finds out what becomes of a value where it is put, see `firmed`. */
	function putInPlace(place:Site, from:Expr):Void {
		var at:Null<Spot> = placeOf(from);
		if (at != null) {
			var by:Origin = telling(at);
			place.putAs = by.taken(at);
			place.put = #if target.static emptyOf(by.firm(at)) #else null #end;
		}
		place.isPut = true;
	}

	/** @return Whether nothing put into a place here said so far what an abstract is made into there, given what is known of it. */
	static inline function isUntold(t:Null<CType>):Bool {
		return t == null || Shapes.waits && Shapes.isPlain(t);
	}

	/**
	 * @param owner A list or a map as it is written.
	 * @param held It.
	 * @param from What gave null that is put into that, as it is written.
	 * @return Whether it stays null there, see `Origin.isHandedOn`.
	 */
	@:noinline function isHandedOn(owner:Expr, held:Dynamic, from:Expr):Bool {
		if (held is Array)
			return false;

		var place:Site = siteOf(from, from);
		if (place.isLeft == null) {
			var reader:Interp = writtenIn;
			var at:Null<Spot> = placeOf(from);
			place.isLeft = at != null && telling(at).isHandedOn(at, valueType(owner, held));
			writtenIn = reader;
		}
		return place.isLeft;
	}

	/**
	 * What null is that comes from something which only has numbers or truth values to Haxe.
	 *
	 * @param from What a loop goes over, or with `isBack` the element that something was assigned to.
	 * @param isBack Whether what the assignment gives is asked for, see `Origin.firmBack`, and not what the loop takes, see `Origin.firmStep`.
	 * @return 0 or false, or null where null stays.
	 */
	@:noinline function nothingOf(from:Expr, isBack:Bool):Dynamic {
		if (!Config.typedMode)
			return null;

		var place:Site = siteOf(from, from);
		if (!place.isPut) {
			var at:Null<Spot> = placeOf(from);
			if (at != null) {
				var by:Origin = telling(at);
				place.put = #if target.static emptyOf(isBack ? by.firmBack(at) : by.firmStep(at)) #else null #end;
			}
			place.isPut = true;
		}
		return place.put;
	}

	/**
	 * Works out what a script finds in a list where nothing was put, as far as what is written tells that.
	 *
	 * @param place Where the answer is kept, of the index.
	 * @param at Where the list is written, or null when that is not known.
	 * @param isRead Whether an element is read with the index.
	 * @param by What tells the types of what is written.
	 * @return The answer.
	 */
	public function tellGap(place:Site, at:Null<Spot>, isRead:Bool, by:Origin):Gap {
		var gap:Gap = GUntold;
		if (isRead && at != null && at.out(1).isAsked(() -> by.isAnswerCompared(at.root)))
			gap = GNull;
		else {
			var t:Null<CType> = at == null ? null : by.heldBy(at);
			if (t != null)
				gap = gapFor(t);
		}

		if (isRead)
			place.read = gap;
		else
			place.fill = gap;
		return gap;
	}

	/** @return What a list of values of a type has where nothing was put. */
	function gapFor(t:CType):Gap {
		return TypeParams.isName(t) || t.match(CTPath(['Dynamic'], [])) ? GShown : Gaps.of(AbstractTools.underlying(emptyOf(t)));
	}

	/**
	 * @param owner A list as it is written.
	 * @param index The index as it is written.
	 * @param list The list.
	 * @param isRead Whether an element is read with the index.
	 * @return What the list has where nothing was put.
	 */
	function gapOf(owner:Expr, index:Expr, list:Array<Dynamic>, isRead:Bool):Gap {
		var place:Site = siteOf(index, owner);
		var gap:Gap = isRead ? place.read : place.fill;
		if (gap == GUnasked) {
			var at:Null<Spot> = placeOf(owner);
			gap = tellGap(place, at, isRead, telling(at));
		}
		if (gap != GUntold && (gap != GShown || stack.first().takes == null && builtAt == null))
			return gap;

		tellsBare = true;
		var t:Null<CType> = heldType(owner, list);
		tellsBare = false;
		if (t == null)
			return gap;

		t = writtenIn.absolute(t);
		#if target.static
		if (gapFor(t) == GShown) {
			var frame:StackFrame = stack.first();
			if (frame.takes != null)
				t = calledFor(t, frame);
			if (builtAt != null && gapFor(t) == GShown)
				switch (builtBy.typeTold(builtAt)) {
					case CTPath(_, params):
						var given:Null<Array<CType>> = typeArgs;
						typeArgs = params;
						tellsBare = true;
						t = writtenIn.absolute(heldType(owner, list));
						tellsBare = false;
						typeArgs = given;
					case _:
				}
		}
		#end
		return gapFor(t);
	}

	#if target.static
	/** @return A type with what stands for the type parameters of the function that runs in a frame, by what it was called with as that is written. */
	function calledFor(t:CType, frame:StackFrame):CType {
		var by:Interp = frame.calledBy;
		var names:Array<String> = namesIn(t);
		var given:Array<Null<CType>> = [for (_ in names) null];
		for (i => arg in frame.calledWith) {
			var takes:Null<CType> = i < frame.takes.length ? frame.takes[i].t : null;
			if (arg != null && TypeParams.mentions(takes))
				TypeParams.compare(absolute(takes), by.stood(by.typeTold(arg)), names, given, false, true);
		}
		return TypeParams.filled(t, names, given);
	}
	#end

	/**
	 * @param v What something has at an index or a key.
	 * @param owner What has it, as it is written.
	 * @param index The index or the key, as it is written.
	 * @param held What has it.
	 * @param at The index or the key.
	 * @return What a script reads there: what a list has where nothing was put, and what a type parameter stands for.
	 */
	inline function elementAs(v:Dynamic, owner:Expr, index:Expr, held:Dynamic, at:Dynamic):Dynamic {
		#if target.static
		return v == null && held is Array ? outside(owner, index, held, at)
			: TypeParams.any && (v == null ? held is AbstractValue : mayStandForMore(v)) ? standingFor(v, siteOf(index, owner), owner, 1) : v;
		#else
		return v;
		#end
	}

	/** @return What a script reads from a list at an index where that has null, which stays where it was put there. */
	@:noinline function outside(owner:Expr, index:Expr, list:Array<Dynamic>, at:Dynamic):Dynamic {
		if (Numbers.kind(at) != Numbers.INT)
			return null;
		if ((at : Int) >= 0 && (at : Int) < list.length)
			return standingFor(null, siteOf(index, owner), owner, 1);
		return Gaps.outside(list, at, gapOf(owner, index, list, true));
	}

	/** Fills a list in front of what is put behind its end. */
	inline function fillGap(owner:Expr, index:Expr, held:Dynamic, at:Dynamic, v:Dynamic):Void {
		#if target.static
		if (held is Array && Numbers.kind(at) == Numbers.INT && (at : Int) > (held : Array<Dynamic>).length)
			Gaps.fill(held, at, gapOf(owner, index, held, false), v);
		#end
	}

	/**
	 * What null becomes where a number or a truth value is declared.
	 *
	 * @param t The type.
	 * @return 0 or false on the platforms whose variables of such a type cannot hold null, null on the others.
	 */
	inline function filled(t:CType):Dynamic {
		return #if target.static unsetHere(t) #else null #end;
	}

	/**
	 * @param p A parameter.
	 * @return Its type as Haxe has it: one that may be left out holds null then.
	 */
	static function parameterType(p:Argument):Null<CType> {
		return switch (p.t) {
			case CTPath(['Null'] | ['Dynamic'] | ['String'] | ['Array'], _): p.t;
			case CTPath(_, _) if (Origin.hasNull(p)): CTPath(['Null'], [p.t]);
			case _: p.t;
		}
	}

	/**
	 * Writes a local/field value, honouring its property setter, `final`, and method-rebind rules.
	 *
	 * @param id The variable or field name.
	 * @param v The value to store.
	 * @param map The slot map to write to; defaults to the names the innermost frame sees.
	 * @return What the assignment answers, or null if the slot doesn't exist.
	 * @throws String On a `final` reassignment or a non-`dynamic` method rebind.
	 */
	public function setLocal(id:String, v:Dynamic, ?map:Map<String, Variable>):Dynamic {
		var l:Null<Variable> = (map != null) ? map.get(id) : (frameLocals == null ? null : slot(id));
		if (l == null)
			return null;

		return writeLocal(l, id, v);
	}

	/**
	 * Whether another interpreter may use a `null` accessor of this one's class, as Haxe lets another object of the class,
	 * `@:privateAccess` at the access, and `@:allow` and `@:access` naming one of the two classes through.
	 *
	 * @param caller The interpreter evaluating the access.
	 * @param id The member.
	 */
	function lets(caller:Interp, id:String):Bool {
		if (caller == null)
			return false;

		if (caller.getMeta(':privateAccess') != null)
			return true;

		return ownerClass != null && ownerClass.lets(caller.ownerClass, id, caller.runningMember());
	}

	/**
	 * Writes an already-resolved slot, honouring finality, method rebinding and its accessor.
	 *
	 * The write-side counterpart of `readLocal`, split out for the same two reasons: a caller holding
	 * the slot should not look it up a second time, and a plain variable, which is nearly every
	 * write, should not fall through a switch over five string constants to reach `store`.
	 *
	 * @param l The slot.
	 * @param id Its name, for the accessor call and for error reporting.
	 * @param v The value to write.
	 * @return What the assignment answers: what its setter returned, else the stored value.
	 */
	function writeLocal(l:Variable, id:String, v:Dynamic):Dynamic {
		if (l.isFinal) {
			if (l is Vacant)
				return writeVacant(l, id, v);
			throw 'Cannot assign to final';
		}

		if (l.access != null && Reflect.isFunction(l.r) && !l.access.contains(ADynamic))
			throw 'Cannot rebind method $id: please use \'dynamic\' before method declaration';

		if (l.set == null)
			return store(l, v);

		switch (l.set) {
			case 'null':
				if (accessingInterp != this && !lets(accessingInterp, id))
					throw 'This expression cannot be accessed for writing';
				return store(l, v);
			case 'never':
				throw 'This expression cannot be accessed for writing';
				return null;
			case 'set' | 'dynamic':
				if (writing == id || getMeta(':bypassAccessor') != null)
					return store(l, v);
				if (l.t != null && (v is AbstractValue || v == null || isAbstractType(l.t)))
					v = tryCast(v, l.t);
				else if (l.t != null && converting != null)
					v = convertingFrom.fitting(v, l.t, converting, this);

				if (isOwnMember('set_$id'))
					return callOwn('set_$id', [itself(), v]);

				var setter:Dynamic = accessor('set_$id');
				if (setter != null)
					return runAccessor(setter, [v], null, id);

				error(ECustom('Method set_$id required by property $id is missing'));
				return null;
			case 'default' | null:
				return store(l, v);
			default:
				error(ECustom('Invalid property accessor ${l.set}'));
				return null;
		}
	}

	/** Writes a member in an inline method that runs where there is no object, which only a setter does that runs so too. */
	function writeVacant(l:Variable, id:String, v:Dynamic):Dynamic {
		if (l.set == null || writing == id)
			error(ENullAccess(id));
		return runAccessor(accessor('set_$id'), [v], null, id);
	}

	/**
	 * Reads an element, which an abstract may have a function for that converts the index by what is written.
	 *
	 * @param held An array, a map, or an abstract with an `@:arrayAccess` of its own.
	 * @param at Its index or key.
	 * @param owner What `held` was written as.
	 * @param index What `at` was written as.
	 * @return The element, or null.
	 */
	inline function readFrom(held:Dynamic, at:Dynamic, owner:Expr, index:Expr):Dynamic {
		if (!(held is AbstractValue && ScriptedAbstract.converting))
			return readElement(held, at);

		writtenAs = [owner, index];
		var v:Dynamic = abstractGetIndex(held, at);
		writtenAs = null;
		return v;
	}

	/**
	 * Reads an element. Of anything but a list or a map a text names a field.
	 *
	 * @param held An array, a map, or an abstract with an `@:arrayAccess` of its own.
	 * @param at Its index or key.
	 * @return The element.
	 */
	inline function readElement(held:Dynamic, at:Dynamic):Dynamic {
		if (isMap(held))
			return getMapValue(held, at);

		if (held is AbstractValue)
			return abstractGetIndex(held, at);

		if (held == null)
			error(ECustom('Null access to element $at'));

		if (at is String && !(held is Array))
			return Lending.back(Reflect.field(held, at));

		return Lending.back(#if hl Elements.take(held, at) #else held[at] #end);
	}

	/**
	 * Writes an element. A list of the host that holds nothing but numbers is given what a value of an abstract has underneath.
	 *
	 * @param held An array, a map, or an abstract with an `@:arrayAccess` of its own.
	 * @param at Its index or key.
	 * @param v The value.
	 * @return What the assignment answers.
	 */
	function writeElement(held:Dynamic, at:Dynamic, v:Dynamic):Dynamic {
		if (v is AbstractValue)
			AbstractTools.nested = true;
		if (isMap(held))
			setMapValue(held, at, v);
		else if (held is AbstractValue)
			return abstractSetIndex(held, at, v);
		else if (held == null)
			error(ECustom('Null access to element $at'));
		else if (at is String && !(held is Array))
			Reflect.setField(held, at, v);
		else {
			#if hl
			Elements.put(held, at, v);
			#else
			held[at] = v;
			if (v is AbstractValue && held[at] != v)
				held[at] = AbstractTools.underlying(v);
			#end
		}

		return v;
	}

	/**
	 * Writes an element of something that may belong to compiled code, which has what lies underneath a value of an abstract.
	 *
	 * @param held An array, a map, or an abstract with an `@:arrayAccess` of its own.
	 * @param at Its index or key.
	 * @param v The value.
	 * @param from What is written for `held`, which tells whoever reads the element what it is of.
	 * @return What the assignment answers.
	 */
	function writeHeld(held:Dynamic, at:Dynamic, v:Dynamic, from:Expr):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		if (v is AbstractValue && environment != null && environment.substituting && (held is Array || held is IMap) && abstractElement(from, held) != null) {
			writeElement(held, at, AbstractTools.underlying(v));
			return v;
		}
		#end
		return writeElement(held, at, v);
	}

	/**
	 * Evaluates `++`/`--` on the value of an abstract: by the method declared for it, else on what it wraps.
	 *
	 * @param target The operand expression.
	 * @param v Its value.
	 * @param prefix Whether the operator stands in front.
	 * @param delta `+1` or `-1`.
	 * @return The result.
	 */
	function stepAbstract(target:Expr, v:Dynamic, prefix:Bool, delta:Int):Dynamic {
		reassigned = null;
		var result:Dynamic = operate((prefix ? 'u' : 'p') + (delta > 0 ? '++' : '--'), [v]);

		if (result == undeclared) {
			var made:Null<ScriptedAbstract> = builtin;
			var before:Dynamic = AbstractTools.underlying(v);
			var next:Dynamic = numAdd(before, delta);
			reassigned = {ref: next};
			keepReassigned(target, v);
			return made == null ? (prefix ? next : before) : (prefix ? made.boxOf(next) : v);
		}

		if (reassigned != null)
			keepReassigned(target, v);

		return result;
	}

	/**
	 * Evaluates `++`/`--` on a local, variable, field, or element.
	 *
	 * @param target The operand expression.
	 * @param prefix True for the prefix form (`++x`), false for the postfix form (`x++`).
	 * @param delta `+1` to increment or `-1` to decrement.
	 * @return The prefix or postfix result value, matching Haxe semantics.
	 */
	function increment(target:Expr, prefix:Bool, delta:Int):Dynamic {
		position = target.pos;
		var e = target.e;

		switch (e) {
			case EIdent(id):
				var l:Variable = slot(id);
				if (l == null) {
					var v:Dynamic = orAbsent(resolve(id), target);
					if (v is AbstractValue)
						return stepAbstract(target, v, prefix, delta);
					var next:Dynamic = setVar(id, stepped(v, delta, target));
					return prefix ? next : v;
				}

				var v:Dynamic = orAbsent(readLocal(l, id), target);
				if (v is AbstractValue)
					return stepAbstract(target, v, prefix, delta);
				var next:Dynamic = writeLocal(l, id, stepped(v, delta, target));
				return prefix ? next : v;
			case EField(e, f, _):
				var obj:Dynamic = owning(expr(e)) ?? absentIn(e, f, '.');
				var read:Dynamic = obj == null ? aloneIn(e, f, 'get_$f') : null;
				var written:Dynamic = obj == null ? aloneIn(e, f, 'set_$f') : null;
				var v:Dynamic = orAbsent(asParameter(placed(read == null ? get(obj, f) : ask(null, read, [null]), target, obj), target), target);
				if (v is AbstractValue)
					return stepAbstract(target, v, prefix, delta);
				reassigned = null;
				var next:Dynamic = stepped(v, delta, target);
				next = written == null ? set(obj, f, next) : ask(null, written, [null, next]);
				if (reassigned != null)
					keepReassigned(e, obj);
				return prefix ? next : v;
			case EArray(e, at):
				var arr:Dynamic = expr(e) ?? absentIn(e, null, '[]');
				var index:Dynamic = keyOf(at, e, arr);
				var held:Dynamic = elementAs(readFrom(arr, index, e, at), e, at, arr, index);
				var v:Dynamic = orAbsent(placed(held, target, arr), target);
				if (v is AbstractValue) {
					fillGap(e, at, arr, index, v);
					elementOf = {index: at, owner: arr, key: index};
					return stepAbstract(target, v, prefix, delta);
				}
				var next:Dynamic = stepped(v, delta, target);
				fillGap(e, at, arr, index, next);
				if (arr is AbstractValue && ScriptedAbstract.converting)
					writtenAs = [e, at, null];
				next = writeElement(arr, index, next);
				writtenAs = null;
				return prefix ? next : v;
			case EParent(inner):
				return increment(inner, prefix, delta);
			default:
				return error(EInvalidOp((delta > 0) ? "++" : "--"));
		}
	}

	/**
	 * Runs a module's top-level program: processes its `using` and `import` declarations (type
	 * declarations themselves are initialized separately). Errors are wrapped as `InterpException`s.
	 *
	 * @param decls The module's declarations.
	 * @param path The module path (used for the stack frame).
	 */
	public function executeModule(decls:Array<ModuleDecl>, path:String):Void {
		heldBy ??= [];
		unseen = [];

		try {
			if (stack.length == 0)
				pushStack(SModule(path));

			for (decl in decls) {
				position = decl.pos;

				switch (decl.d) {
					default:
					case DPackage(path):
						packagePath = path.join('.');
						firmness = HNear;
						for (i in 0...path.length)
							for (entry in typesBeforeRoot(path.slice(0, i + 1).join('.')))
								importType(entry.name, entry.type, false);
					case DUsing(path):
						usingType(path);
					case DImport(path, mode):
						importPath(path, mode);
				}
			}

			firmness = HFree;
			for (bind in unseen)
				bind();
		} catch (e:haxe.Exception) {
			released();
			throw located(e);
		}
		released();
	}

	/** Has what is bound from now on take the place of what is there. */
	function released():Void {
		heldBy = null;
		unseen = null;
		firmness = HLast;
	}

	/** How firmly the names of a module are held while what it imports is worked through, those of values with `BESIDE_TYPE` behind. Null outside of that. */
	var heldBy:Null<Map<String, Hold>> = null;

	/** How firmly what is being bound is to be held. */
	var firmness:Hold = HLast;

	/** What binds the names an import would bring that Haxe keeps from the module, as they are `private`. They get theirs last. */
	var unseen:Null<Array<Void->Void>> = null;

	/**
	 * Begins to work out what the names of a module stand for, with the types it declares.
	 *
	 * @param types They, in the order they are declared in.
	 */
	public function hold(types:Array<IScriptedType>):Void {
		heldBy = [];
		firmness = HOwn;
		for (type in types)
			bindType(type.name, type);
		for (type in types)
			bindBrought(type);
		firmness = HLast;
	}

	/**
	 * Takes over what a module of the host imports for this one.
	 *
	 * @param from Its names.
	 */
	public function share(from:Interp):Void {
		firmness = HShared;
		for (name => held in from.imports)
			if (name.endsWith(BESIDE_TYPE))
				bindValue(name.substr(0, name.length - BESIDE_TYPE.length), held);
			else if (held is Reference)
				bindValue(name, held);
			else if (held != null)
				bindType(name, held);
		typedefs = from.typedefs?.copy();
		firmness = HLast;
	}

	/** Sets how firmly an import holds what it brings, when a module has it. */
	inline function firmly(by:Hold):Void {
		if (heldBy != null)
			firmness = by;
	}

	/** Binds what an import brings that is `private`, once everything else has its name. A script that is no module has it at once. */
	function bindUnseen(bind:Void->Void):Void {
		if (unseen == null)
			bind();
		else
			unseen.push(bind);
	}

	/** Imports a type that is `private` in its module, unless its name is that of a type around the module that imports it. */
	function importUnseen(type:TypeInfo):Void {
		var isLast:Bool = unseen != null;
		bindUnseen(function():Void {
			if (!isLast || packageType(type.name) == null)
				importType(type.name, type.resolve(environment));
		});
	}

	/**
	 * @param key A name, with `BESIDE_TYPE` behind when it is one of a value.
	 * @param isHeld Whether something has it.
	 * @return Whether what is being bound may have it, which is noted then.
	 */
	function isTaking(key:String, isHeld:Bool):Bool {
		if (firmness == HFree)
			return !isHeld;
		if (heldBy == null || firmness == HLast)
			return true;

		var by:Null<Hold> = heldBy.get(key);
		if (by != null && firmness < by)
			return false;
		heldBy.set(key, firmness);
		return true;
	}

	/**
	 * Binds a name to a type, where a type is written, in front of a dot, and wherever else no value has the same name.
	 *
	 * @param name The name.
	 * @param t The type.
	 * @return Whether it has the name now.
	 */
	function bindType(name:String, t:Dynamic):Bool {
		var held:Dynamic = imports.kept(name);
		if (!isTaking(name, isTypeValue(held)))
			return false;

		if (held is Reference) {
			besideType = true;
			imports.set(name + BESIDE_TYPE, held);
		}
		typedefs?.remove(name);
		imports.set(name, t);
		return true;
	}

	/**
	 * Binds a name to a constructor of an enum, a constant of an enum abstract or a static. Where a type is called the same,
	 * the name keeps meaning the type before a dot, and this everywhere else.
	 *
	 * @param name The name.
	 * @param meant What it stands for.
	 */
	public function bindValue(name:String, meant:Reference):Void {
		if (!isTaking(name + BESIDE_TYPE, imports.exists(name) || variables.exists(name)))
			return;

		if (isTypeValue(imports.kept(name))) {
			besideType = true;
			imports.set(name + BESIDE_TYPE, meant);
		} else
			imports.set(name, meant);
	}

	/** Exposes what a type brings along: the constructors of an enum, the constants of an enum abstract, and those of what a typedef stands for. */
	public function bindBrought(t:Dynamic):Void {
		if (t is ScriptedTypedef)
			t = (cast t : ScriptedTypedef).alias;

		if (t is ScriptedAbstract)
			for (name in (cast t : ScriptedAbstract).constants)
				bindValue(name, RProperty(t, name));
		else if (t is ScriptedEnum || TypeTools.isEnumType(t))
			importEnumValues(t);
	}

	/**
	 * Has the name of a typedef the module declares lead straight to what it stands for, as that of an imported one does.
	 *
	 * @param t The typedef, which has started.
	 */
	public function adopt(t:ScriptedTypedef):Void {
		if (t.alias != null && t.alias != t && imports.kept(t.name) == t) {
			bindType(t.name, t.alias);
			typedefs ??= [];
			typedefs.set(t.name, t);
		}
	}

	/**
	 * @param e What stopped a program or module.
	 * @return It with the script's stack where it was raised.
	 */
	function located(e:haxe.Exception):InterpException {
		if (e is InterpException)
			return cast e;

		pushStack();
		return new InterpException(Blame.of(e) ?? stack.snapshot(), e.message);
	}

	/**
	 * Runs a full expression program from a clean stack. Errors are wrapped as `InterpException`s.
	 *
	 * @param expr The program to evaluate.
	 * @return The program's result value.
	 */
	public function execute(expr:Expr):Dynamic {
		try {
			stack.stack.resize(0);
			frameLocals = null;
			frameMembers = null;
			declaredNames = new Array();
			declaredOld = new Array();
			if (programs.length == 0 || programs[0].pieces[0].root != expr) {
				var known:Null<Outline> = Lambda.find(programs, program -> program.pieces[0].root == expr);
				if (known != null)
					programs.remove(known);
				programs.unshift(known ?? new Outline([{name: null, root: expr}]));
				if (programs.length > PROGRAMS)
					programs.pop();
			}

			return exprReturn(expr);
		} catch (e:haxe.Exception) {
			throw located(e);
		}

		return null;
	}

	/**
	 * @param e An expression.
	 * @param t The type its value is converted to, or null for none.
	 * @return The value.
	 */
	function converted(e:Expr, t:Null<CType>):Dynamic {
		var v:Dynamic = expr(e, t == null || t.match(CTNamed(LEAVES, _)) ? null : t);
		if (t == null)
			return v;

		if (Shapes.waits)
			tellPlace(e, v, () -> absolute(t));
		converting = e;
		convertingFrom = this;
		v = tryCast(v, t);
		converting = null;
		return v;
	}

	/**
	 * Evaluates an expression and absorbs a `return` (yielding the returned value); a stray `break`/
	 * `continue` is an error.
	 *
	 * @param e The expression to evaluate.
	 * @param t The type its value is converted to, if any.
	 * @param isBody Whether it is the body of a function, which gives nothing where it ends without a `return`.
	 * @return The expression's value, or the returned value if it returned.
	 */
	function exprReturn(e:Expr, ?t:CType, isBody:Bool = false):Dynamic {
		var v:Dynamic = null;
		if (isBody)
			line(e);
		else
			v = expr(e, t);
		if (returning) {
			returning = false;
			v = returnValue;
			returnValue = null;
		} else if (breaking) {
			breaking = false;
			throw "Invalid break";
		} else if (continuing) {
			continuing = false;
			throw "Invalid continue";
		} else if (isBody) {
			v = tryCast(null, t);
		} else {
			converting = e;
			convertingFrom = this;
			v = tryCast(v, t);
			converting = null;
		}
		return v;
	}

	/**
	 * Pushes a new call frame, stamping the previous frame with the current source position first.
	 *
	 * @param item The descriptor of the frame being entered; null just refreshes the top frame's position.
	 * @param locals The frame's local map; defaults to an empty one.
	 * @param members The names of the class whose method runs in it, if any.
	 */
	function pushStack(?item:StackItem, ?locals:Map<String, Variable>, ?members:Map<String, Variable>) {
		var last:StackFrame = stack.stack[0];

		if (last != null) {
			last.item = switch (last.item) {
				case SFilePos(inner, _, _): SFilePos(inner, position.origin, position.line, position.column);
				default: SFilePos(last.item, position.origin, position.line, position.column);
			}
		}
		if (item != null) {
			var frame:StackFrame = {locals: locals ?? duplicate(), members: members, item: item};
			stack.stack.unshift(frame);
			frameLocals = frame.locals;
			frameMembers = members;
		}
	}

	/**
	 * Pops the top call frame, optionally returning its local map to the pool for reuse.
	 *
	 * @param put Whether to recycle the popped frame's locals into the pool.
	 * @return The popped frame.
	 */
	function shiftStack(put:Bool = true):StackFrame {
		var item:StackFrame = stack.stack.shift();

		var top:StackFrame = stack.stack[0];
		frameLocals = (top == null) ? null : top.locals;
		frameMembers = (top == null) ? null : top.members;

		if (put)
			localsPool.push(item.locals);

		return item;
	}

	/**
	 * Gets a local map from the pool (or allocates one), optionally pre-filled from an existing map.
	 *
	 * @param h A map to copy entries from, if any.
	 * @return A ready-to-use local map.
	 */
	inline function duplicate(?h:Map<String, Variable>):Map<String, Variable> {
		if (localsPool.length > 0) {
			var locals:Map<String, Variable> = localsPool.pop();

			locals.clear();

			if (h != null) {
				for (k => v in h)
					locals.set(k, v);
			}

			return locals;
		} else {
			return (h?.copy() ?? new Map());
		}
	}

	/**
	 * Unwinds variable declarations made since a scope began, restoring shadowed bindings.
	 *
	 * @param old The `declared` length to roll back to (the scope's starting mark).
	 */
	function restore(old:Int) {
		while (declaredNames.length > old) {
			var n:String = declaredNames.pop();
			var previous:Variable = declaredOld.pop();

			if (previous == null) {
				locals.remove(n);
			} else {
				locals.set(n, previous);
			}
		}
	}

	/**
	 * Raises an interpreter error with the current stack.
	 *
	 * @param e The error to raise.
	 * @return Never returns normally; typed `Dynamic` so it can stand in an expression.
	 */
	function error(e:ErrorKind):Dynamic {
		pushStack();
		throw new InterpException(stack.snapshot(), hxscript.error.Printer.errorToString(e), null, e);
	}

	/**
	 * Throws a caught error on, as what was thrown and where the target allows it with the stack it had.
	 *
	 * To be called once the `catch` is over: thrown from inside it, a C++ program keeps everything the error went
	 * through on its stack, and an error leaving a few hundred calls ended the process.
	 *
	 * @param e What was caught.
	 * @return Never returns normally; typed `Dynamic` so it can stand in an expression.
	 */
	public static function rethrow(e:haxe.Exception):Dynamic {
		#if hl
		hl.Api.rethrow(e.native);
		#elseif neko
		neko.Lib.rethrow(e.native);
		#end
		throw @:privateAccess e.unwrap();
	}

	/**
	 * Constructs an enum value by constructor index.
	 *
	 * @param t The scripted or native enum.
	 * @param i The constructor index.
	 * @param args Constructor arguments, if any.
	 * @return The enum value.
	 * @throws String If construction fails.
	 */
	function createEnum(t:Dynamic, i:Int, ?args:Array<Dynamic>):Dynamic {
		try {
			return Type.createEnumIndex(t, i, args);
		} catch (e:haxe.Exception) {
			throw 'Failed to construct enum of type ${Type.getEnumName(t)}';
		}
	}

	/**
	 * Value equality for `==`/`!=`. Enum values compare structurally (constructor + arguments), the
	 * way Haxe does; everything else uses native `==`. A scripted class named in a script and the
	 * compiled class `Type.resolveClass` or `Type.getClass` answers for it are the same class.
	 *
	 * @param a The first value.
	 * @param b The second value.
	 * @return True if equal.
	 */
	inline function eqValues(a:Dynamic, b:Dynamic):Bool {
		if (a is ICustomEnumValueType || b is ICustomEnumValueType)
			return Type.enumEq(a, b);

		if (a is AbstractValue || b is AbstractValue)
			return abstractEq(a, b) == true;

		#if (hxscript_cppia || hxscript_hl)
		if (environment != null && environment.substituting && (a is IScriptedType || b is IScriptedType))
			return Type.inForce(a, environment) == Type.inForce(b, environment) || Lending.areOne(a, b);
		#end

		return asNumbers(a, b) ? (a : Float) == (b : Float) : Type.isSame(a, b) || Lending.areOne(a, b);
	}

	/**
	 * Returns the live instance of a scripted enum. A `Reference.REnumValue` can outlive the enum
	 * instance it captured (e.g. a module reloaded under it), leaving `values`/`decl` null; the
	 * environment always maps the enum's path to the current one, so swap to that when the held
	 * instance looks dead. Non-scripted and healthy instances pass straight through.
	 *
	 * @param t The (possibly stale) enum.
	 * @return The live enum, or `t` unchanged when it is healthy or not scripted.
	 */
	function liveEnum(t:Dynamic):Dynamic {
		if (t is ScriptedEnum) {
			var e:ScriptedEnum = cast t;
			if ((!e.initialized || e.values == null) && environment != null) {
				var live:Dynamic = environment.resolve(e.path);
				if (live != null && live is ScriptedEnum)
					return live;
			}
		}
		return t;
	}

	/**
	 * Materializes a bare enum constructor `Reference.REnumValue`. Re-resolves the enum to its live
	 * instance first (a cached import can outlive a reloaded module), so a bare `Foo` builds
	 * against the current type exactly like qualified `Enum.Foo`. A parameterized constructor
	 * yields a varargs builder; a parameterless one yields the value itself so it matches `case Foo`.
	 *
	 * @param t The enum the constructor belongs to.
	 * @param i The constructor index.
	 * @return The value, or a var-args builder for a parameterized constructor.
	 */
	function resolveEnumValue(t:Dynamic, i:Int):Dynamic {
		t = liveEnum(t);
		if (enumConstructorHasArgs(t, i))
			return closure((params, isCalled) -> t is ScriptedEnum ? createEnum(t, i, (cast t : ScriptedEnum).taken(i, params, isCalled)) : createLent(t, i, params));
		return createEnum(t, i);
	}

	/**
	 * Makes a value of an enum of the host. For one of the library it is noted what is given for its type parameters.
	 *
	 * @param t The enum.
	 * @param i The constructor index.
	 * @param args What it is given.
	 * @return The value.
	 */
	function createLent(t:Dynamic, i:Int, args:Array<Dynamic>):Dynamic {
		var of:Null<EnumDecl> = Shapes.any ? Externs.enumOf(t) : null;
		if (of == null)
			return createEnum(t, i, Members.whole(t, HaxeType.getEnumConstructs(t)[i], args.map(AbstractTools.opened)));

		var given:Null<Array<Null<CType>>> = TypeParams.toldBy(of.params, [for (at in 0...args.length) Externs.takenBy(of, of.names[i], at)], args);
		var made:Dynamic = createEnum(t, i, args.map(given == null ? AbstractTools.underlying : AbstractTools.opened));
		if (given != null)
			Shapes.note(made, CTPath(['haxe', 'ds', of.name], [for (one in given) one ?? CTPath(['Dynamic'], null)]));
		return made;
	}

	/**
	 * Whether enum `t`'s constructor at index `i` takes parameters. Scripted enums answer from their
	 * declaration; native enums are probed by whether a parameterless value of that constructor exists.
	 *
	 * @param t The enum.
	 * @param i The constructor index.
	 * @return True if that constructor is parameterized.
	 */
	function enumConstructorHasArgs(t:Dynamic, i:Int):Bool {
		if (t is ScriptedEnum)
			return cast(t, ScriptedEnum).constructorHasArgs(i);

		var constructs:Array<String> = HaxeType.getEnumConstructs(t);
		if (constructs == null || i < 0 || i >= constructs.length)
			return false;

		var name:String = constructs[i];
		for (v in HaxeType.allEnums(t))
			if (HaxeType.enumConstructor(v) == name)
				return false;
		return true;
	}

	/**
	 * Materializes a stored value: a `Reference` (property or enum constructor) is turned into its live value; anything
	 * else is returned unchanged.
	 *
	 * @param v The stored value or mirror.
	 * @return The materialized value.
	 */
	inline function resolveMirror(v:Dynamic):Dynamic {
		if (v is Reference) {
			switch (v) {
				default:
					return v;
				case RProperty(t, f):
					var held:Dynamic = readMember(t, f);
					#if cpp
					if (held == null && t is Class)
						return TypeCollection.constant(t, f);
					#end
					return held;
				case REnumValue(t, i):
					return resolveEnumValue(t, i);
			}
		} else {
			return v;
		}
	}

	/**
	 * Reads a member named without its object: its storage inside its own getter and under
	 * `@:bypassAccessor`, else what reading it answers.
	 *
	 * @param o The object or class it belongs to.
	 * @param f Its name.
	 * @return Its value.
	 */
	inline function readMember(o:Dynamic, f:String):Dynamic {
		if (canDefer && o is IScriptedType && (deferring > 0 || !o.initialized))
			ready(o, f);

		var v:Dynamic = (reading == f || getMeta(':bypassAccessor') != null) ? Reflect.kept(o, f) : Reflect.keptProperty(o, f);
		return #if hl Elements.read(o, f, v) #else v #end;
	}

	/**
	 * Materializes a mirror standing for a constant, and answers nothing for one that is not.
	 *
	 * The import table holds a `Reference` wherever a name stands for something that is not a plain
	 * value, so anything reading that table to find out what a name means gets the mirror unless it
	 * asks through here. A compiler is the caller that needs it: a name it reads straight is answered
	 * with the mirror itself.
	 *
	 * **A property is deliberately not answered.** An enum's constructor and an enum abstract's
	 * constant are fixed, so taking one and keeping it is right. A property has storage because
	 * something may write it, and a compiler that took one here would read it once and never see the
	 * write; that name has to be compiled as a read of its owner instead.
	 *
	 * @param v The stored value or mirror.
	 * @return The value, unchanged when it was never a mirror, or null for a mirror of a property.
	 */
	public function constantMirror(v:Dynamic):Dynamic {
		if (!(v is Reference))
			return v;

		return switch (cast(v, Reference)) {
			case REnumValue(t, i): resolveEnumValue(t, i);
			case RProperty(t, name) if (t is ScriptedAbstract && (cast t : ScriptedAbstract).constants.contains(name)):
				Reflect.field(t, name);
			case _: null;
		}
	}

	/**
	 * Resolves a bare identifier to a value, checking the members of a compiled base first, then imports, then
	 * top-level variables, and materializing any mirror it finds.
	 *
	 * @param id The identifier.
	 * @return The resolved value.
	 * @throws InterpException If the identifier is unknown.
	 */
	public function resolve(id:String):Dynamic {
		if (hosted != null && hosted.exists(id))
			return readMember(parent, id);

		var v:Dynamic = imports.kept(id);
		if (v != null) {
			if (besideType && isTypeValue(v))
				v = imports.kept(id + BESIDE_TYPE) ?? v;
			return resolveMirror(v);
		}

		if (imports.exists(id)) {
			error(ECustom('Module $id does not define type $id'));
		}

		v = variables.kept(id);
		if (v != null) {
			return resolveMirror(v);
		}

		if (parent != null && parentFields.exists(id))
			return readMember(parent, id);

		if (TypeParams.asks)
			switch (given(CTPath(['Dynamic'], [CTNamed(id, CTPath(['Dynamic'], null))]))) {
				case CTExpr(constant): return expr(constant);
				case _:
			}

		var near:Dynamic = packageType(id);
		if (near != null) {
			return resolveMirror(near);
		}

		if (!variables.exists(id)) {
			/**
			 * A member of the parent that has no runtime form, which its own field list cannot carry:
			 * an `extern inline` method, answered by a call shim when one is registered for it.
			 */
			var shimmed:Dynamic = shimClosure(parent, id);
			if (shimmed != null)
				return shimmed;

			if (outer != null && outer.isResolvable(id))
				return outer.resolve(id);

			var elsewhere:Dynamic = borrowed(id);
			if (elsewhere != null)
				return resolveMirror(elsewhere);

			switch (id) {
				case 'Class': return Class;
				case 'Enum': return Enum;
				case 'Dynamic': return Dynamic;
				case 'abstract':
					var around:Null<ScriptedClass> = viewed ?? ownerClass;
					var named:Dynamic = around?.interp.imports.kept(around.name);
					var self:Null<Variable> = slot('this');
					if (self != null)
						return named is ScriptedAbstract ? (cast named : ScriptedAbstract).boxOf(self.r) : self.r;
				case _:
			}

			error(EUnknownVariable(id));
		}

		return null;
	}

	/**
	 * @param t A type parameter of the class running, or one that is constrained to such.
	 * @return What is given for it in the object this runs for, or null when that is not known.
	 */
	function given(t:CType):Null<CType> {
		if (ownArgs != null)
			switch (t) {
				case CTPath(['Dynamic'], [CTNamed(name, by)]) if (ownArgs.names.contains(name)):
					return ownArgs.given[ownArgs.names.indexOf(name)] ?? (TypeParams.isName(by) ? given(by) : null);
				case _:
			}

		writtenIn = this;
		var wasBare:Bool = tellsBare;
		tellsBare = true;
		var mine:Null<CType> = asMine(t, '');
		tellsBare = wasBare;
		if (!TypeParams.isName(mine))
			return mine;

		return switch (mine) {
			case CTPath(_, [CTNamed(_, by)]) if (TypeParams.isName(by)): given(by);
			case _: null;
		}
	}

	/**
	 * What a bare name is a member of, when it names one rather than a local.
	 *
	 * An `extern inline` method of a compiled base is among the names its bridge lists and has no runtime form,
	 * so it reads null and a call of it has nothing to run. The object it is a member of is the receiver a call
	 * shim needs, as it would be for `this.name(...)`.
	 *
	 * Asked only once a call's target has come back null, so nothing here is on the way of a call that
	 * resolves.
	 *
	 * @param id The name.
	 * @return The object the name is a member of, or null when it is a local, a value, or nothing.
	 */
	function memberReceiver(id:String):Dynamic {
		if (slot(id) != null)
			return null;

		if (hosted != null && hosted.exists(id))
			return parent;

		var found:Dynamic = imports.kept(id);
		if (found == null && !imports.exists(id))
			found = variables.kept(id);

		if (found is Reference) {
			switch (cast(found, Reference)) {
				case RProperty(o, f):
					return f == id ? o : null;
				default:
					return null;
			}
		}

		if (found != null || imports.exists(id) || variables.exists(id))
			return null;

		return (parent != null && parentFields.exists(id)) ? parent : null;
	}

	/**
	 * A call shim registered for a member of `o`, as a value a call can be made through.
	 *
	 * @param o The receiver the shim is asked about, a class for a static member.
	 * @param f The member's name.
	 * @return A var-args closure calling the shim with `o`, or null when none is registered.
	 */
	function shimClosure(o:Dynamic, f:String):Dynamic {
		var shim = resolveCallShim(o, f);
		if (shim == null)
			return null;

		return Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic return shim(o, unboxed(args)));
	}

	/**
	 * The arguments of the call being made as they were before the abstracts among them were unwrapped, for a script's
	 * function whose parameter is of such a type. Null when there was none.
	 */
	static var passing:Null<Array<Dynamic>> = null;

	/** The arguments `passing` is about. */
	static var passed:Null<Array<Dynamic>> = null;

	/**
	 * Unwraps every boxed abstract among call arguments, in place, and notes what they were in `passing`.
	 *
	 * @param args The arguments.
	 * @return The same array.
	 */
	static function unboxed(args:Array<Dynamic>):Array<Dynamic> {
		if (passing != null && args == passed)
			return args;

		var were:Null<Array<Dynamic>> = null;

		for (i in 0...args.length) {
			var arg:Dynamic = args[i];
			if (arg is AbstractValue) {
				were ??= args.copy();
				args[i] = arg.__a;
			}
		}

		passing = were;
		passed = args;
		return args;
	}

	/** @return What `passing` holds, for a function that is none of an interpreter's own. */
	static function takePassing():Null<Array<Dynamic>> {
		var were:Null<Array<Dynamic>> = passing;
		passing = null;
		return were;
	}

	/**
	 * Puts back the abstracts a call unwrapped.
	 *
	 * @param args The arguments as they arrived.
	 * @param were What `passing` held.
	 * @return The arguments with their boxes, or `args` itself when `were` belongs to another call.
	 */
	static function rewrapped(args:Array<Dynamic>, were:Array<Dynamic>):Array<Dynamic> {
		if (args.length != were.length)
			return args;

		for (i in 0...args.length)
			if (args[i] != AbstractTools.underlying(were[i]))
				return args;

		return were;
	}

	/**
	 * Binds an argument that arrived in its box: it keeps that when the parameter is written without a type, is of an
	 * abstract type or converts by one, and is the value underneath elsewhere, as it is for a compiled function.
	 *
	 * A parameter of the type a type parameter stands for takes what an earlier argument settled that to: a text there
	 * has Haxe convert this one to a text as well.
	 *
	 * @param given The argument.
	 * @param t The parameter's type.
	 * @param params The function's parameters.
	 * @param args Every argument of the call.
	 * @param at Which one this is.
	 * @return The slot.
	 */
	function bindRewrapped(given:Dynamic, t:Null<CType>, params:Array<Argument>, args:Array<Dynamic>, at:Int):Variable {
		switch (t) {
			case CTPath(['Dynamic'], [CTNamed(name, _)]):
				for (i in 0...at)
					if (args[i] is String && params[i].t.match(CTPath(['Dynamic'], [CTNamed(_ == name => true, _)])))
						return bindDeclared(AbstractTools.openTo(given, 'String') ?? AbstractTools.underlying(given));
			case _:
		}

		var bound:Variable = bindDeclared(given, t);
		if (bound.a != null && !keepsBoxes(t) && !(tryCast(bound.r, t) is AbstractValue))
			bound.a = null;
		return bound;
	}

	/**
	 * @param id The bare name of a type.
	 * @param within The world to look in as well, if any.
	 * @return The class or enum of that name outside any package, which every module sees, or null. A number and a
	 * truth value have no class: what stands for theirs is a variable, see `Config.globalVariables`.
	 */
	static function rootType(id:String, ?within:Environment):Dynamic {
		if (Config.globalVariables.exists(id))
			return null;

		var t:Dynamic = TypeTools.resolve(id, within);
		if (t is IScriptedType || TypeTools.isEnumType(t))
			return t;

		return TypeTools.isClass(t) ? t : null;
	}

	/** The names found in other modules of the world so far, see `borrowed`. */
	var lent:Null<Map<String, Dynamic>> = null;

	/** The revision of the world `lent` was filled at. */
	var lentAt:Int = 0;

	/**
	 * Finds what a name nothing in this module answers means in another one of the world, see `Environment.borrow`.
	 *
	 * @param id The name.
	 * @return It as the import table of that module has it, or null.
	 */
	public function borrowed(id:String):Dynamic {
		var seen:ScriptedClass = viewed ?? ownerClass;
		if (seen != null && seen.interp != this)
			return seen.interp.borrowed(id);
		if (environment == null)
			return null;

		if (lent == null || lentAt != environment.revision) {
			lent = new Map();
			lentAt = environment.revision;
		}

		var found:Dynamic = lent.get(id);
		if (found == null) {
			found = environment.borrow(id);
			if (found != null)
				lent.set(id, found);
		}

		return found;
	}

	/**
	 * Resolves a name against the running module's own package and the packages around it, and binds what it finds.
	 *
	 * The last question asked about a name, and only about one that could be a type. What it finds is
	 * imported under that name, so the search happens once per name per interpreter and every later
	 * read is the map lookup it would have been had the module written the import itself.
	 *
	 * An instance's interpreter has no package of its own: it asks its class's, which keeps what it
	 * finds for every instance, since an instance stands on its class's imports.
	 *
	 * @param id The name.
	 * @return The type the package holds under that name, or null when it holds none.
	 */
	public function packageType(id:String):Dynamic {
		var seen:ScriptedClass = viewed ?? ownerClass;
		if (packagePath.length == 0 && seen != null && seen.interp != this)
			return seen.interp.packageType(id);
		if (id == null || id.length == 0 || !id.isTypeIdentifier() || packageMisses.exists(id))
			return null;

		var found:Dynamic = nearType(id);
		if (found == null) {
			packageMisses.set(id, true);
			return null;
		}

		var was:Hold = firmness;
		firmness = HFree;
		importType(id, found);
		firmness = was;
		return imports.kept(id);
	}

	/**
	 * Finds the type a bare name stands for that nothing imports: one a module of the own package, of one around it or of
	 * none is named after, then any other one of such a module. Haxe has only the first kind.
	 *
	 * @param id The name.
	 * @return The type, or null.
	 */
	function nearType(id:String):Dynamic {
		var beside:Dynamic = null;
		var within:String = packagePath;
		while (within.length > 0) {
			var path:String = within + '.' + id;
			var found:Dynamic = TypeTools.resolve(path, environment);
			if (found != null && isMain(found, path))
				return found;

			beside ??= found ?? environment?.resolve(path);
			var parent:Int = within.lastIndexOf('.');
			within = parent < 0 ? '' : within.substr(0, parent);
		}

		var found:Dynamic = rootType(id, environment);
		if (found is IScriptedType && !isMain(found, id)) {
			beside ??= found;
			found = rootType(id);
		}
		return found ?? beside ?? environment?.resolve(id);
	}

	/** @return Whether a type is the one its module is named after. */
	static function isMain(t:Dynamic, path:String):Bool {
		if (t is IScriptedType) {
			var type:IScriptedType = cast t;
			return type.module == null || type.module.name == type.name;
		}
		return TypeCollection.main.fromPath(path) != null || TypeCollection.main.fromCompilePath(path) == null;
	}

	/** The types found so far by a path of a module and a type in it, misses written as null, see `typeNamed`. */
	var pathTypes:Null<Map<String, Dynamic>> = null;

	/** The revision of the world `pathTypes` was filled at. */
	var pathTypesAt:Int = 0;

	/**
	 * Finds a type by its path as written: one this module declares or imports under that name, one of the module's
	 * package and of those around it, and one in a module of these where a module and a type are written. A path that
	 * starts with a package is taken as it is.
	 *
	 * @param path The path.
	 * @return The type, or null when there is none.
	 */
	public function typeNamed(path:String):Dynamic {
		var found:Dynamic = imports.kept(path);
		if (found != null && !(found is Reference))
			return meant(found);

		var dot:Int = path.lastIndexOf('.');
		if (dot < 0)
			return meant(outerType(path) ?? packageType(path));

		var seen:ScriptedClass = viewed ?? ownerClass;
		if (seen != null && seen.interp != this)
			return seen.interp.typeNamed(path);

		var revision:Int = environment == null ? 0 : environment.revision;
		if (pathTypes == null || pathTypesAt != revision) {
			pathTypes = new Map();
			pathTypesAt = revision;
		} else if (pathTypes.exists(path))
			return pathTypes.get(path);

		found = locate(path);
		if (found == null && path.isTypeIdentifier()) {
			var name:String = path.substr(dot + 1);
			found = imports.kept(name);
			if (found is Reference || !name.isTypeIdentifier())
				found = null;
		}

		pathTypes.set(path, found);
		return found;
	}

	/** @return A type that was found by its name. A typedef is started for that when its turn has not come yet, as nothing runs then. */
	inline function meant(found:Dynamic):Dynamic {
		if (found is ScriptedTypedef && !(cast found : ScriptedTypedef).initialized && (cast found : ScriptedTypedef).module != null)
			(cast found : ScriptedTypedef).module.startType(environment, cast found);
		return found;
	}

	/** Finds the type a path with dots names, see `typeNamed`. */
	function locate(path:String):Dynamic {
		var found:Dynamic = meant(atPath(path));
		return (found is ScriptedTypedef) ? ((cast found : ScriptedTypedef).alias ?? found) : found;
	}

	/** Finds what a path with dots names, a typedef included. */
	function atPath(path:String):Dynamic {
		var found:Dynamic = null;
		var within:String = path.isTypeIdentifier() ? packagePath : '';

		while (found == null && within.length > 0) {
			found = TypeTools.resolve(within + '.' + path, environment);
			var parent:Int = within.lastIndexOf('.');
			within = parent < 0 ? '' : within.substr(0, parent);
		}

		found ??= TypeTools.resolve(path, environment) ?? environment?.resolve(path);

		if (canInit && found is IScriptedType && found.module != null && !found.initializing && !found.initialized && !found.failed)
			found.module.startType(environment, found);

		return found;
	}

	/** The typedefs imported under a name of their own, as that name leads straight to what they stand for. */
	public var typedefs:Null<Map<String, ScriptedTypedef>> = null;

	/**
	 * @param path A type as it is written.
	 * @return The script's typedef it names, or null when it names something else.
	 */
	public function typedefNamed(path:String):Null<ScriptedTypedef> {
		if (path.indexOf('.') < 0) {
			var held:Dynamic = typeNamed(path);
			return typedefs?.get(path) ?? (held is ScriptedTypedef ? cast held : null);
		}

		var revision:Int = environment == null ? 0 : environment.revision;
		if (pathTypedefs == null || pathTypedefsAt != revision) {
			pathTypedefs = new Map();
			pathTypedefsAt = revision;
		} else if (pathTypedefs.exists(path))
			return pathTypedefs.get(path);

		var found:Dynamic = meant(atPath(path));
		var named:Null<ScriptedTypedef> = found is ScriptedTypedef ? cast found : null;
		pathTypedefs.set(path, named);
		return named;
	}

	/** The typedefs that paths with dots name, or null for one that names something else, and the world they were found in. */
	var pathTypedefs:Null<Map<String, Null<ScriptedTypedef>>> = null;

	var pathTypedefsAt:Int = -1;

	/**
	 * Whether a bare identifier can be resolved (is a known import or variable).
	 *
	 * @param id The identifier.
	 * @return True if `resolve` would succeed.
	 */
	public function isResolvable(id:String):Bool {
		return ((hosted != null && hosted.exists(id)) || imports.exists(id) || variables.exists(id)
			|| (parent != null && parentFields.exists(id)) || packageType(id) != null || (outer != null && outer.isResolvable(id)));
	}

	/**
	 * Imports a resolved type under a name, dispatching by kind: a typedef binds its alias, an enum
	 * also exposes its constructors, an enum abstract exposes its constants, and classes/enums bind
	 * directly. Initializes a not-yet-initialized scripted type first when allowed.
	 *
	 * @param name The name to bind the import under.
	 * @param t The resolved type; null is ignored.
	 * @param enumValueImport Whether to also expose an enum's constructors unqualified.
	 * @throws String If `t` is not an importable kind.
	 */
	function importType(name:String, t:Dynamic, enumValueImport:Bool = true) {
		if (t == null)
			return;

		if (canInit && t is IScriptedType && t.module != null && !t.initializing && !t.initialized && !t.failed)
			t.module.startType(environment, t);

		if (t is ScriptedTypedef) {
			var td:ScriptedTypedef = cast t;

			if (td.alias != null) {
				if (bindType(name, td.alias)) {
					typedefs ??= [];
					typedefs.set(name, td);
				}
			} else if (td.structural)
				bindType(name, td);
		} else {
			var isEnum:Bool = TypeTools.isEnumType(t);
			if (!isEnum && !(t is IScriptedType) && !(t is Class) && Type.getClassName(cast t) == null)
				throw 'Invalid import type $t';

			bindType(name, t);
			if (isEnum)
				TypeParams.meet(t);
		}

		if (enumValueImport)
			bindBrought(t);
	}

	/**
	 * Exposes an enum's constructors unqualified, each as a `Reference.REnumValue`.
	 *
	 * @param t The enum whose constructors to import.
	 */
	function importEnumValues(t:Dynamic) {
		if (t == (Bool : Dynamic))
			return;

		for (i => v in Type.getEnumConstructs(t))
			bindValue(v, REnumValue(t, i));
	}

	/** What the name of a value is followed by where a type has the same name, which keeps the name itself. */
	static inline var BESIDE_TYPE:String = '()';

	/** Whether any value was bound beside a type. */
	static var besideType:Bool = false;

	/** @return Whether a value of the import table is a type. */
	static function isTypeValue(held:Dynamic):Bool {
		return held is IScriptedType || TypeTools.isClass(held) || TypeTools.isEnumType(held);
	}

	/**
	 * Tells which one is meant in front of a dot where a type and a value have the same name. Haxe takes the value, and
	 * refuses it when that has nothing of the name behind the dot, for which the type is taken here.
	 *
	 * @param e What stands in front of the dot.
	 * @param f The name behind it.
	 * @return The type, if that is meant, or null, also when no value has its name.
	 */
	function typeBefore(e:Expr, f:String):Dynamic {
		return switch (ExprTools.expr(e)) {
			case EIdent(id) if (slot(id) == null && (hosted == null || !hosted.exists(id)) && imports.kept(id + BESIDE_TYPE) != null && !isValueBefore(id, f)):
				imports.kept(id);
			case _:
				null;
		}
	}

	/** @return What the name a chain starts with stands for in front of the next one. */
	function ahead(id:String, next:Null<Resolve>):Dynamic {
		return switch (next) {
			case RNormal(f) | RMaybe(f): typeBefore({e: EIdent(id), pos: position}, f) ?? resolve(id);
			case _: resolve(id);
		}
	}

	/** @return Whether a name that no local has stands for a value in front of `.f` though a type has it as well, see `typeBefore`. */
	function isValueBefore(id:String, f:String):Bool {
		if (!besideType || !isTypeValue(imports.kept(id)))
			return false;

		var beside:Dynamic = imports.kept(id + BESIDE_TYPE);
		if (!(beside is Reference))
			return beside != null;

		switch (cast(beside, Reference)) {
			case RProperty(t, _) if (t is ScriptedAbstract):
				var of:ScriptedAbstract = cast readied(t);
				if (of.impl != null && of.impl.isReceiver(f) || of.forwards(f) || of.ops.exists('.'))
					return true;
			case REnumValue(_, _) if (f != 'match'):
			case _:
				return true;
		}
		return extensionsOf(resolveMirror(beside), f) != null;
	}

	/**
	 * @param e What stands behind `is`.
	 * @return The type that is, where something else has its name too, or null.
	 */
	function typeTested(e:Expr):Dynamic {
		return switch (ExprTools.expr(e)) {
			case EIdent(id) if (id.isTypeIdentifier() && (besideType || slot(id) != null)): standing(typeNamed(id));
			case _: null;
		}
	}

	/**
	 * @param pack A package.
	 * @return The types a wildcard import of it brings in, or null when there is no such package.
	 */
	function typesOf(pack:String):Null<Array<ImportEntry>> {
		var cache:Map<String, Array<ImportEntry>> = (environment != null ? environment.importCache : globalImportCache);
		var entries:Null<Array<ImportEntry>> = cache.get(pack);
		if (entries != null)
			return entries;

		var types:Array<TypeInfo> = TypeTools.listTypesEx(pack, true, [TypeCollection.main, environment?.types]);
		if (types == null)
			return null;

		entries = [];
		for (type in types) {
			var main:String = type.module.substr(type.module.lastIndexOf('.') + 1);
			if (main != type.name && type.name != 'Main')
				continue;
			if (type.name.indexOf('_Impl_') > -1)
				continue;

			entries.push({name: type.name, type: type.resolve(environment)});
		}

		cache.set(pack, entries);
		return entries;
	}

	/**
	 * The types of a package that are called like one of the root package. Haxe looks in a module's own package, and in
	 * those around it, before it looks at the root, whose types every module here has by name from the start.
	 *
	 * @param pack A package.
	 * @return They.
	 */
	function typesBeforeRoot(pack:String):Array<ImportEntry> {
		var cache:Map<String, Array<ImportEntry>> = (environment != null ? environment.importCache : globalImportCache);
		var known:Null<Array<ImportEntry>> = cache.get(pack + '/');
		if (known != null)
			return known;

		var above:Map<String, Bool> = [for (entry in typesOf('') ?? []) entry.name => true];
		known = [for (entry in typesOf(pack) ?? []) if (above.exists(entry.name)) entry];
		cache.set(pack + '/', known);
		return known;
	}

	/**
	 * Brings a type of the host into reach of a script that does not import it, unless something has its name already.
	 *
	 * @param path The full path of the type.
	 */
	public function offer(path:String):Void {
		if (isResolvable(path.substr(path.lastIndexOf('.') + 1)) || TypeCollection.main.fromPath(path) == null)
			return;

		var was:Hold = firmness;
		firmness = HFree;
		importPath(path.split('.'), INormal);
		firmness = was;
	}

	/**
	 * Processes an `import` declaration: a wildcard import brings in a package's types, and a plain or
	 * aliased import brings in a single type (or one of its static fields / enum constructors).
	 *
	 * @param path The dotted import path.
	 * @param mode Whether it is a normal, aliased, or wildcard import.
	 */
	function importPath(path:Array<String>, mode:ImportMode):Void {
		if (mode == IAll && path[path.length - 1].isTypeIdentifier() && importStatics(path))
			return;

		if (mode == IAll) {
			var fullPath:String = path.join('.');
			var entries:Null<Array<ImportEntry>> = typesOf(fullPath);
			if (entries == null)
				return;

			firmly(HPackage);
			nameless(fullPath.substr(fullPath.lastIndexOf('.') + 1));
			for (entry in entries)
				importType(entry.name, entry.type, false);

			return;
		}

		var fields:Array<String> = [];

		var i:Int = path.length;
		while (i-- > 0) {
			var fullPath:String = path.slice(0, i + 1).join('.');

			if (path[i].isTypeIdentifier()) {
				var types:Array<TypeInfo> = TypeTools.listTypesEx(fullPath, [TypeCollection.main, environment?.types]);

				if (types != null) {
					var field:String = fields.shift();
					if (fields.length > 0)
						error(EUnexpected(field));

					firmly(field == null ? HType : HValue);
					if (field != null) {
						var name:String = switch (mode) {
							case IAsName(alias): alias;
							case _: field;
						}
						var t:Dynamic = null;
						for (type in types) {
							if (type.name == path[i])
								t = type.resolve(environment);

							if (type.name == '${path[i]}_Fields_') {
								var t = type.resolve(environment);

								if (!hasStatic(t, field))
									continue;

								return bindValue(name, RProperty(t, field));
							}
						}

						if (t is ScriptedTypedef)
							t = readied(t);
						if (t is ScriptedAbstract) {
							if ((cast t : ScriptedAbstract).constants.contains(field))
								return bindValue(name, RProperty(t, field));
							t = (cast readied(t) : ScriptedAbstract).impl;
						}

						if (t is Class || t is ScriptedClass) {
							if (!hasStatic(t, field))
								error(ECustom('Module ${path[i]} does not define field $field'));

							return bindValue(name, RProperty(t, field));
						} else if (t is Enum || t is ScriptedEnum) {
							var i:Int = Type.getEnumConstructs(t).indexOf(field);
							if (i >= 0)
								return bindValue(name, REnumValue(t, i));

							error(EUnknownField(path[i], field));
						} else {
							error(ECustom('Module ${path[i]} does not define type $field'));
						}
					}

					switch (mode) {
						case IAsName(alias):
							for (type in types) {
								if (type.name == path[i]) {
									importType(alias, type.resolve(environment));

									return;
								}
							}

							error(ECustom('Module ${path[i]} does not define ${path[i]}'));

						default:
							nameless(path[i]);

							for (type in types) {
								if (type.name.indexOf('_Impl_') > -1)
									continue;

								if (type.name.endsWith('_Fields_')) {
									var t = type.resolve(environment);

									if (imports.kept(path[i]) == null)
										bindType(path[i], t);

									firmly(HValue);
									bindStatics(t);
									firmly(HType);
									continue;
								}

								if (type.isPrivate)
									importUnseen(type);
								else
									importType(type.name, type.resolve(environment));
							}
					}

					return;
				}
			}

			fields.unshift(path[i]);
		}

		error(EUnknownType(path.join('.')));
	}

	/** Notes the name of a module or of a package that is imported, which stands for nothing by itself. */
	function nameless(name:String):Void {
		if (!imports.exists(name))
			imports.set(name, null);
	}

	/** Exposes the statics of a class by their bare names. */
	function bindStatics(t:Dynamic):Void {
		var hidden:Null<Array<String>> = null;
		if (t is ScriptedClass)
			hidden = [for (field in @:privateAccess (cast t : ScriptedClass).decl.fields) if (field.access.contains(APrivate)) field.name];

		for (field in staticsOf(t))
			if (hidden != null && (cast t : ScriptedClass).isReceiver(field))
				continue;
			else if (hidden != null && hidden.contains(field))
				bindUnseen(() -> bindValue(field, RProperty(t, field)));
			else
				bindValue(field, RProperty(t, field));
	}

	/**
	 * Brings every static of a type, or every constructor of an enum, into scope by its bare name, as
	 * `import p.Type.*` asks for.
	 *
	 * @param path The type's path.
	 * @return Whether there is such a type.
	 */
	function importStatics(path:Array<String>):Bool {
		var t:Dynamic = readied(TypeTools.resolve(path.join('.'), environment) ?? environment?.resolve(path.join('.')));
		if (t == null)
			return false;

		firmly(HValue);
		if (t is ScriptedEnum || TypeTools.isEnumType(t))
			importEnumValues(t);
		else
			bindStatics(t is ScriptedAbstract ? (cast t : ScriptedAbstract).impl : t);
		return true;
	}

	/** @return A type that has started where it may, for a typedef what that stands for. */
	function readied(t:Dynamic):Dynamic {
		if (canInit && t is IScriptedType && t.module != null && !t.initializing && !t.initialized && !t.failed)
			t.module.startType(environment, t);
		return t is ScriptedTypedef ? readied((cast t : ScriptedTypedef).alias) : t;
	}

	/** @return The names of a class's statics, those of properties without storage included. */
	static function staticsOf(t:Dynamic):Array<String> {
		var names:Array<String> = Type.getClassFields(t);

		for (name in names.copy())
			if ((name.startsWith('get_') || name.startsWith('set_')) && !names.contains(name.substr(4)))
				names.push(name.substr(4));

		return names;
	}

	/**
	 * @param t A class.
	 * @param field A name.
	 * @return Whether it is one of the class's statics, a property without storage included.
	 */
	static function hasStatic(t:Dynamic, field:String):Bool {
		var fields:Array<String> = Type.getClassFields(t);
		return fields.contains(field) || fields.contains('get_' + field) || fields.contains('set_' + field);
	}

	/**
	 * Processes a `using` declaration: registers the named class as an extension provider (and imports
	 * it) so its static methods become callable as instance methods.
	 *
	 * @param path The dotted path of the class to use.
	 */
	function usingType(path:Array<String>):Void {
		if (path.length == 2 && path[0].isTypeIdentifier()) {
			var near:Dynamic = typeNamed(path.join('.'));
			if (near != null) {
				useType(near);
				firmly(HType);
				importType(path[1], near);
				return;
			}
		}

		var tf:String = null;

		var i:Int = path.length;
		while (i-- > 0) {
			var fullPath:String = path.slice(0, i + 1).join('.');

			if (path[i].isTypeIdentifier()) {
				var types:Array<TypeInfo> = TypeTools.listTypesEx(fullPath, [TypeCollection.main, environment?.types]);

				if (types != null && types.length > 0) {
					firmly(HType);
					for (type in types) {
						var t:Dynamic = type.resolve(environment);
						if (!isBehind(type, types))
							useType(t, type.isPrivate && !isOwn(t));
						if (type.isPrivate)
							importUnseen(type);
						else
							importType(type.name, t);
					}

					return;
				}

				if (tf != null)
					error(ECustom('Module ${path[i]} does not define type $tf'));
			}

			if (tf != null)
				break;
			tf = path[i];
		}

		error(EUnknownType(path.join('.')));
	}

	/** @return Whether a type is declared by the module this one runs. */
	function isOwn(t:Dynamic):Bool {
		return t is IScriptedType && t.module != null && t.module.interp == this;
	}

	/** @return Whether a type is the class Haxe keeps the functions of an abstract of the same module in, which scripts have by itself. */
	function isBehind(type:TypeInfo, types:Array<TypeInfo>):Bool {
		if (type.kind != 'class' || !type.name.endsWith('_Impl_'))
			return false;

		for (other in types)
			if (other.kind == 'abstract' && other.name + '_Impl_' == type.name)
				return (other.resolve(environment) : Dynamic) is ScriptedAbstract;
		return false;
	}

	/** Adds a type to those whose static functions are called as methods. The one named last is asked first, and one that is `private` after all others. */
	function useType(t:Dynamic, isUnseen:Bool = false):Void {
		if (canInit && t is IScriptedType && t.module != null && !t.initializing && !t.initialized && !t.failed)
			t.module.startType(environment, t);

		var holder:Dynamic = (t is ScriptedAbstract) ? (cast t : ScriptedAbstract).impl : t;
		if (holder is Class || holder is ScriptedClass) {
			usingsAt++;
			usings.remove(holder);
			if (isUnseen)
				usings.push(holder);
			else
				usings.unshift(holder);
		}
	}

	/**
	 * Adds metadata to a declaration, unless it is already there. Re-running a declaration (a reloaded
	 * script, a module started twice) would otherwise accumulate duplicates of the same entry.
	 *
	 * @param decl The declaration to annotate.
	 * @param entry The metadata entry.
	 */
	function attachMeta(decl:ModuleDecl, entry:MetadataEntry):Void {
		var meta:Metadata = switch (decl.d) {
			case DClass(m) | DInterface(m): m.meta;
			case DAbstract(m): m.meta;
			case DEnum(m): m.meta;
			case DTypedef(m): m.meta;
			default: null;
		}
		if (meta == null)
			return;

		for (m in meta)
			if (m.name == entry.name)
				return;

		meta.push(entry);
	}

	/**
	 * Initializes an inline (nested) type declaration and binds it under its name.
	 *
	 * @param decl The declaration to start.
	 */
	public function startDecl(decl:ModuleDecl) {
		position = decl.pos;

		switch (decl.d) {
			case DClass(m):
				if (variables.exists(m.name))
					return;

				startNamed(new ScriptedClass(m));

			case DInterface(m):
				if (variables.exists(m.name))
					return;

				startNamed(new ScriptedInterface(m));

			case DEnum(m):
				if (variables.exists(m.name))
					return;

				var en:ScriptedEnum = new ScriptedEnum(m);
				startNamed(en);

				bindBrought(en);

			case DAbstract(m):
				if (variables.exists(m.name))
					return;

				var ab:ScriptedAbstract = new ScriptedAbstract(m);
				startNamed(ab);
				bindBrought(ab);

			case DTypedef(m):
				if (variables.exists(m.name))
					return;

				var td = new ScriptedTypedef(m);
				td.init(environment, this);
				td.initialized = true;

				if (td.alias != null)
					imports.set(m.name, td.alias);
				else if (td.structural)
					imports.set(m.name, td);

			default:
		}
	}

	/**
	 * Binds a type declared inside a script to its name and starts it, in this order, since what it works out for itself may
	 * use its own name.
	 *
	 * @param t The type.
	 */
	function startNamed(t:IScriptedType):Void {
		imports.set(t.name, t);
		t.init(environment, this);
		t.initialized = true;
	}

	/**
	 * @param path A type as written.
	 * @return Whether it names a class whose values a map tells apart by identity, rather than an enum, an abstract or
	 *         something unknown.
	 */
	function isObjectType(path:String):Bool {
		var t:Dynamic = imports.kept(path) ?? TypeTools.resolve(path, environment);
		return t is ScriptedClass || (t != null && TypeTools.isClass(t) && t != String);
	}

	/**
	 * Builds a callable closure for a function declaration: it captures the enclosing scope, fills in
	 * optional/rest parameters, pushes a call frame per invocation, and casts arguments and the result
	 * to their declared types. A named function is additionally bound in its scope (as a self-recursive
	 * local, or a global in define-globals mode), unless it is a method, which its class binds.
	 *
	 * @param name The function name, or null for an anonymous function.
	 * @param params The parameter list.
	 * @param fexpr The body expression.
	 * @param ret The declared return type, if any.
	 * @param id The runtime slot id for an anonymous function, used in stack traces.
	 * @param functionLocals The names of the class, for a method, instead of capturing the current scope.
	 * @param su Whether a `super(...)` call is permitted in the body (constructors).
	 * @param begun The names the body goes on with, for the second half of a constructor.
	 * @param blanks What null becomes where only the place it is written in says that there is a number or a condition, or null.
	 * @param own The type parameters of its own, when the function asks what they stand for while it runs.
	 * @return The callable closure.
	 */
	public function buildFunction(?name:String, params:Array<Argument>, fexpr:Expr, ?ret:CType, ?id:Int,
			?functionLocals:Map<String, Variable>, su:Bool = false, ?begun:Map<String, Variable>, ?blanks:Blanks, ?own:Array<String>):Dynamic {
		var isMethod:Bool = functionLocals != null;

		/** What is given for the type parameters of the function it is written in. */
		var around:Null<Told> = isMethod ? null : ownArgs;

		/** What the body starts from: the scope it is written in, or nothing but its parameters for a method. */
		var captured:Null<Map<String, Variable>> = isMethod ? begun : duplicate(locals);

		/** The names of the class around it, read where its own has none. */
		var seen:Null<Map<String, Variable>> = isMethod ? functionLocals : frameMembers;

		/** Whose names the body sees: those seen where it is written, whoever calls it. */
		var names:ScriptedClass = viewed;

		/** The property whose accessor it is, or is written in. */
		var reads:Null<String> = isMethod ? null : reading;
		var writes:Null<String> = isMethod ? null : writing;

		if (name != null && name.length > 4) {
			if (name.startsWith('get_')) {
				reads = name.substr(4);
				writes = null;
			} else if (name.startsWith('set_')) {
				reads = null;
				writes = name.substr(4);
			}
		}

		/** The class and method it is written in, which a position argument names. */
		var enclosing:Null<StackItem> = isMethod ? null : writtenAt();

		/** Whether it is written where `@:privateAccess` is. */
		var isAdmitted:Bool = !isMethod && getMeta(':privateAccess') != null;
		var item:StackItem = (name == null) ? SLocalFunction(id) : SMethod((names ?? ownerClass)?.path ?? position.origin, name);
		var within:Null<StackItem> = enclosing ?? (name == null ? null : item);

		/**
		 * The frame this closure runs in, built once and reused.
		 */
		var frame:Map<String, Variable> = null;

		/** Whether an invocation is currently running in `frame`, so a re-entrant one takes a copy. */
		var frameBusy:Bool = false;

		/** Whether it is a method of an abstract, whose value may be another one when it ends. */
		var onValue:Bool = isMethod && params.length > 0 && params[0].name == 'this';

		var types:Array<Null<CType>> = params.map(parameterType);
		var hasRest:Bool = false, wantsPosition:Bool = false, minParams:Int = 0;

		/** Whether some name a type parameter. */
		var isOpen:Bool = Lambda.exists(types, TypeParams.mentions);

		/** Which parameters are a `Float` because their default is one, or null when none is. */
		var guessed:Null<Array<Bool>> = null;

		/** Which parameters say that they are a number or a truth value, once something else than a script called it. */
		var basic:Null<Array<Bool>> = null;

		/** Whether some may be a source position without saying so, and which are, once one of them was left out. */
		var isUntold:Bool = false;
		var places:Null<Array<Bool>> = null;

		for (i => p in params) {
			if (p.rest || isRestType(p.t))
				hasRest = true;
			else if (!p.opt)
				minParams++;
			else if (isPosInfos(p.t))
				wantsPosition = true;
			else if (p.t == null && p.value == null)
				isUntold = true;

			if (p.t == null && p.value != null && p.value.e.match(EConst(CFloat(_)))) {
				guessed ??= [];
				guessed[i] = true;
			}
		}

		var f:Dynamic = null;
		f = Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic {
			if (Blame.depth >= callStackDepth #if (cpp || hl) || !NativeStack.hasRoom() #end)
				error(ECustom('StackFrame overflow'));

			var caller:ScriptedClass = viewed;
			var calledAt:Position = position;
			var callerInterp:Interp = running;
			var level:Int = stack.length;
			var old:Int = declaredNames.length;
			var constructing:Bool = superConstructorAllowed;
			var wasReading:Null<String> = reading;
			var wasWriting:Null<String> = writing;
			var wasReturning:Null<CType> = returns;
			var outerMetas:Metadata = metas;
			var reused:Bool = false;
			var failure:Null<haxe.Exception> = null;
			var r:Dynamic = null;
			var self:Null<Variable> = null;
			var was:Dynamic = null;
			var boxes:Null<Array<Dynamic>> = passing;
			var given:Null<Array<Null<Expr>>> = written;
			var askedFrom:Int = askedAt;
			var isCalled:Bool = asked == f;
			var isAsked:Bool = isCalled || askedFrom == Blame.depth;
			var wereGiven:Null<Told> = ownArgs;
			asked = null;
			passing = null;
			written = null;
			converting = null;

			Blame.depth++;
			try {
				args ??= [];
				if (args.length < minParams) {
					var short:String = 'Invalid number of parameters. Got ' + args.length + ', required ' + minParams;
					if (name != null)
						short += ' for function \'' + name + '\'';
					error(ECustom(short));
				}

				var isShort:Bool = args.length < params.length;
				var calledFrom:PosInfos = (wantsPosition || isUntold && isShort) && callerInterp != null ? callerInterp.posInfos() : null;
				if (names != caller)
					see(names);

				var scope:Map<String, Variable>;
				if (frameBusy) {
					scope = duplicate(captured);
				} else {
					frame ??= duplicate(captured);
					frameBusy = true;
					reused = true;
					scope = frame;
				}

				pushStack(item, scope, seen);
				stack.first().within = within;
				superConstructorAllowed = su;
				reading = reads;
				writing = writes;
				returns = ret;
				running = this;
				if (callerInterp != null)
					position = callerInterp.position;
				if (isAdmitted)
					metas = [{name: ':privateAccess', params: null}];
				else if (outerMetas.length > 0)
					metas = [];

				if (boxes != null) {
					var arrived:Array<Dynamic> = args;
					args = rewrapped(args, boxes);
					if (args == arrived)
						boxes = null;
				}

				arriving = (given != null && given.length == args.length) ? given : null;
				arrivingFrom = arriving == null ? null : writtenBy;
				if (isOpen && arriving != null) {
					var frame:StackFrame = stack.first();
					frame.takes = params;
					frame.calledWith = given;
					frame.calledBy = writtenBy;
				}

				if (isShort) {
					if (isUntold) {
						isUntold = false;
						places = [for (i in 0...params.length) isPlace(params, fexpr, i)];
						wantsPosition = wantsPosition || places.contains(true);
					}
					args = place(params, args, minParams, hasRest);
				}
				ownArgs = own == null || !TypeParams.asks ? around : received(name, own, params, args);

				for (i in 0...params.length) {
					var p:Argument = params[i];
					arrivingAt = i;

					if (hasRest && i == params.length - 1) {
						declare(p.name, bindRest(args.slice(i), p.t));
						continue;
					}

					var arg:Dynamic = args[i];
					if (p.value != null && !isNothing(p.value)
						&& (arg == null ? arriving != null && ScriptedAbstract.converting : p.t == null && (arg is AbstractValue || isArgumentUnchecked(i)))) {
						var takes:Null<CType> = p.t ?? valued(p);
						if (takes != null)
							arg = arg == null ? ofNothing(takes) : arg is AbstractValue ? asLearned(arg, takes) : tryCast(arg, takes);
					}

					if (arg == null) {
						if (p.value != null) {
							arg = expr(p.value, p.t);
							var made:Null<ScriptedAbstractValue> = arg == null ? null : madeOf(arg, p.t);
							if (made != null)
								arg = made;
						} else if (wantsPosition && isShort && (places == null ? isPosInfos(p.t) : places[i]))
							arg = calledFrom;
						else if (blanks != null)
							arg = blanks.takes[i];
					} else if (blanks != null && blanks.kinds[i] != null)
						arg = asBasic(arg, blanks.kinds[i]);
					else if (!isCalled) {
						basic ??= [for (t in types) Origin.solid(t) != null && unsetHere(Origin.solid(t)) != null];
						if (basic[i])
							arg = asBasic(arg, types[i]);
					}

					if ((!isCalled || onValue && i == 0) && arg != null && !(arg is AbstractValue) && p.t != null && isAbstractType(p.t))
						arg = (madeOf(arg, p.t) : Dynamic) ?? arg;

					var bound:Variable = arg is AbstractValue ? bindRewrapped(arg, p.t, params, args, i) : bindDeclared(arg, types[i]);
					if (guessed != null && guessed[i] && Numbers.kind(arg) == Numbers.INT) {
						bound.r = (arg : Int) + 0.0;
						bound.castState = Variable.FLOATING;
					}
					if (p.bare != null)
						bound.t = p.bare;
					declare(p.name, bound);

					if (onValue && i == 0) {
						self = bound;
						was = bound.whole();
					}
				}

				arriving = null;
				arrivingFrom = null;
				r = exprReturn(fexpr, ret, true);
				if (r == null && blanks != null)
					r = blanks.gives;
			} catch (e:haxe.Exception) {
				failure = e;
			}

			if (failure != null) {
				arriving = null;
				arrivingFrom = null;
				converting = null;
				pushStack();
				Blame.note(failure, stack);
			}

			restore(old);
			if (reused)
				frameBusy = false;
			if (stack.length > level)
				shiftStack(!reused);

			superConstructorAllowed = constructing;
			reading = wasReading;
			writing = wasWriting;
			returns = wasReturning;
			metas = outerMetas;
			position = calledAt;
			running = callerInterp;
			askedAt = askedFrom;
			ownArgs = wereGiven;
			Blame.depth--;
			if (names != caller)
				see(caller);

			if (failure != null)
				rethrow(failure);

			if (onValue)
				reassigned = Type.isSame(self.whole(), was) ? null : self;
			else if (reassigned != null)
				reassigned = null;
			if (!isAsked)
				return giving(f, r);
			if (r is AbstractValue)
				AbstractTools.nested = true;

			return r;
		});

		if (name != null && !isMethod) {
			if (stack.length > 1) {
				var ref:LocalFunction = new LocalFunction(f, params.length, at -> parameterAt(params, at), ret);
				ref.args = params;
				ref.body = fexpr;
				if (Numbers.VAGUE && ret != null)
					noteLiteral(ref, {e: EFunction(params, fexpr, name, ret, id), pos: fexpr.pos}, fexpr);
				declare(name, ref);
				captured.set(name, ref);
			} else if (defineGlobals) {
				variables.set(name, f);
			} else {
				locals.set(name, {ref: f});
			}
		}

		return f;
	}

	/** What is given for the type parameters the function running has of its own, for one that asks for that, or null. */
	var ownArgs:Null<Told> = null;

	/**
	 * @param f The name of a function that begins to run.
	 * @param names Its type parameters.
	 * @param params What it takes.
	 * @param args What it is given.
	 * @return What is given for them: what whoever calls it knew, and what the values tell where that was nothing.
	 */
	function received(f:String, names:Array<String>, params:Array<Argument>, args:Array<Dynamic>):Told {
		var given:Array<Null<CType>> = TypeParams.received(f, names.length) ?? [for (_ in names) null];
		if (given.contains(null))
			for (i => arg in args)
				if (arg != null && i < params.length && TypeParams.mentions(params[i].t))
					TypeParams.compare(absolute(params[i].t), Ways.shownBy(arg), names, given);
		return {names: names, given: given};
	}

	/**
	 * Hands what is known of the type parameters of a function over to it, for one that asks for that while it runs.
	 *
	 * @param params What it is called with, as written.
	 * @param args The values of that.
	 * @param callee The function, as written.
	 * @param on What it is called on, where that is known.
	 * @param t The type expected of what it answers, or null.
	 * @param learned What the arguments told, or null.
	 */
	function hand(params:Array<Expr>, args:Array<Dynamic>, callee:Expr, on:Dynamic, t:Null<CType>, learned:Null<Told>):Void {
		var of:Dynamic = calledOf(callee, on);
		if (!(of is ScriptedClass))
			return;
		if (calledName == null) {
			offerTo(cast of, params, args, learned);
			return;
		}

		var fn:Null<FunctionDecl> = (cast of : ScriptedClass).askingFunction(calledName);
		if (fn == null)
			return;

		var names:Array<String> = fn.params;
		var given:Array<Null<CType>> = toldFor(cast of, names, i -> parameterAt(fn.args, i), params, args, learned);
		if (given.contains(null) && t != null && fn.ret != null)
			TypeParams.compare((cast of : ScriptedClass).interp.absolute(fn.ret), stood(absolute(t)), names, given, false, true);
		TypeParams.hand(calledName, given.map(stood));
	}

	/**
	 * @param of The class something called belongs to.
	 * @param names The type parameters asked for.
	 * @param takes Tells the type it takes in a place, as that class writes it, or null.
	 * @param params What it is called with, as written.
	 * @param args The values of that.
	 * @param learned What the arguments told, or null.
	 * @return What is given for each, null where nothing tells. Whether null may lie beside a number is told only by what is written.
	 */
	function toldFor(of:ScriptedClass, names:Array<String>, takes:Int->Null<CType>, params:Array<Expr>, args:Array<Dynamic>, learned:Null<Told>):Array<Null<CType>> {
		var known:Array<Null<CType>> = [for (name in names) learned == null ? null : learned.given[learned.names.indexOf(name)]];
		var given:Array<Null<CType>> = [for (t in known) t != null && gapFor(t) == GNull ? t : null];
		if (given.contains(null) && params.length == args.length)
			for (i => arg in args) {
				var t:Null<CType> = takes(i);
				if (t != null && TypeParams.mentions(t))
					TypeParams.compare(of.interp.absolute(t), fullType(params[i]) ?? #if target.static typeTold(params[i]) ?? #end Ways.shownBy(arg), names, given, false, true);
			}
		return [for (i => t in given) t ?? known[i]];
	}

	/** What the arguments of the constructor called next tell of the type parameters of its class. */
	var offered:Null<{of:ScriptedClass, given:Array<Null<CType>>}> = null;

	/** Takes note of what the arguments of a constructor tell of the type parameters of its class, see `hand`. */
	@:access(hxscript.types.ScriptedClass)
	function offerTo(of:ScriptedClass, params:Array<Expr>, args:Array<Dynamic>, learned:Null<Told>):Void {
		var names:Null<Array<String>> = of.decl.params;
		if (names == null || names.length == 0)
			return;

		var given:Array<Null<CType>> = toldFor(of, names, i -> of.argumentType('new', i), params, args, learned).map(stood);
		if (Lambda.exists(given, one -> one != null))
			offered = {of: of, given: given};
	}

	/** @return A type with what is known here in the place of the type parameters in it, or null for one that is nothing but such a one nothing is known of. */
	function stood(t:Null<CType>):Null<CType> {
		if (t == null || !TypeParams.mentions(t))
			return t;

		var names:Array<String> = namesIn(t);
		return settled(TypeParams.filled(t, names, [for (name in names) given(CTPath(['Dynamic'], [CTNamed(name, CTPath(['Dynamic'], null))]))]));
	}

	/** What marks the arguments of the `super(...)` a constructor is run up to. No script can write it. */
	static inline var OPENING:String = '#super';

	/** The names the constructor run last had when it reached its `super(...)`. */
	var begun:Null<Map<String, Variable>> = null;

	/**
	 * Runs a constructor up to its `super(...)`, for an instance that does not exist yet.
	 *
	 * @param params Its parameters.
	 * @param before The statements before the call.
	 * @param passed What the call passes.
	 * @param given What the constructor is called with.
	 * @param seen The names of its class.
	 * @return What to pass, and the names the rest of the constructor goes on with.
	 */
	public function openConstructor(params:Array<Argument>, before:Array<Expr>, passed:Array<Expr>, given:Array<Dynamic>,
			seen:Map<String, Variable>):{passed:Array<Dynamic>, names:Map<String, Variable>} {
		var list:Expr = {e: EArrayDecl(passed), pos: position};
		var body:Array<Expr> = before.concat([{e: EReturn({e: EMeta(OPENING, null, list), pos: position}), pos: position}]);
		var values:Dynamic = ask(null, buildFunction('new', params, {e: EBlock(body), pos: position}, null, seen), given);
		var names:Map<String, Variable> = begun;
		begun = null;

		return {passed: values, names: names};
	}

	/**
	 * Binds all arguments that are left, each of which is converted when they are declared as an abstract.
	 *
	 * @param rest They, changed in place.
	 * @param t The type of one of them, or `haxe.Rest` of it.
	 * @return The slot.
	 */
	function bindRest(rest:Array<Dynamic>, t:Null<CType>):Variable {
		var of:Null<CType> = isRestType(t) ? elementType(t) : t;
		var isMeant:Bool = of != null && isAbstractType(of);
		var first:Int = arrivingAt;
		for (i => v in rest) {
			arrivingAt = first + i;
			var isCast:Bool = isMeant || of != null && (v == null || !(v is AbstractValue) && !isHeldBy(v, of) && isArgumentUnchecked(arrivingAt));
			rest[i] = AbstractTools.underlying(isCast ? tryCast(v, of) : v is AbstractValue && of != null ? leftFor(v, of) : v);
		}

		var bound:Variable = {ref: rest};
		if (isMeant)
			bound.t = CTPath(['Array'], [of]);
		return bound;
	}

	/**
	 * @param t A parameter's type.
	 * @return Whether it is `haxe.Rest`, which is what `...name` declares too.
	 */
	static function isRestType(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Rest'], _) | CTPath(['haxe', 'Rest'], _): true;
			case _: false;
		}
	}

	/**
	 * @param t A parameter's type.
	 * @return Whether it is the type of a source position, which a call fills in.
	 */
	public static function isPosInfos(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['PosInfos'], _) | CTPath(['haxe', 'PosInfos'], _): true;
			case CTOpt(inner) | CTParent(inner) | CTPath(['Null'], [inner]): isPosInfos(inner);
			case _: false;
		}
	}

	/**
	 * @param params The parameters of a function whose names are seen here.
	 * @param body What it does, or null when that is not known.
	 * @param at One of the parameters.
	 * @param seen Those that are being asked already, or null for none.
	 * @return Whether it is a source position that a call fills in: one it is declared as, or one that is handed on as such
	 *         before anything else is done with it, which tells the type of a parameter without one.
	 */
	function isPlace(params:Array<Argument>, body:Null<Expr>, at:Int, ?seen:Array<Argument>):Bool {
		var p:Null<Argument> = params[at];
		if (p == null || !p.opt || p.t != null || p.value != null || body == null || seen != null && seen.contains(p))
			return p != null && p.opt && isPosInfos(p.t);
		if (p.isPlace != null)
			return p.isPlace;

		var isFirst:Bool = seen == null;
		seen = seen ?? [];
		seen.push(p);
		var root:Expr = {e: EFunction(params, body), pos: body.pos};
		var isIt:Bool = false;
		new Spot(root).visit(function(use:Spot):Bool {
			switch (use.e.e) {
				case EIdent(name) if (name == p.name):
				case _:
					return false;
			}
			switch (use.declaration(p.name)) {
				case DArgument(_, by) if (by.e == root):
				case _:
					return false;
			}

			var by:Spot = use.out(1);
			switch (by.e.e) {
				case EBinop('==' | '!=', _, _):
					return false;
				case ECall(callee, args) if (callee != use.e):
					isIt = takesPlace(by, callee, args.indexOf(use.e), seen);
				case ENew(_, args):
					isIt = isPosInfos(argumentType(by.e, args.indexOf(use.e)));
				case _:
			}
			return true;
		});
		if (isIt || isFirst)
			p.isPlace = isIt;
		return isIt;
	}

	/** @return Whether a function that is called somewhere in one whose names are seen here takes a source position there, see `isPlace`. */
	function takesPlace(call:Spot, callee:Expr, at:Int, seen:Array<Argument>):Bool {
		switch (callee.e) {
			case EIdent(name):
				var held:Null<Variable> = slot(name);
				switch (call.declaration(name)) {
					case DFunction({e: {e: EFunction(params, body, _, _, _)}}) | DVariable({e: {e: EVar(_, null, {e: EFunction(params, body, _, _, _)}, _, _, _, _)}}):
						return isPlace(params, body, at, seen);
					case null if (held is LocalFunction && (cast held : LocalFunction).args != null):
						return isPlace((cast held : LocalFunction).args, (cast held : LocalFunction).body, at, seen);
					case _:
				}
			case EField({e: EIdent(name)}, f, _):
				switch (call.declaration(name)) {
					case DArgument({t: t}, _) | DVariable({e: {e: EVar(_, t, _, _, _, _, _)}}) if (t != null):
						writtenIn = this;
						return isPosInfos(takenAt(fieldType(absolute(t), f), at));
					case _:
				}
			case _:
		}

		var t:Null<CType> = argumentType(callee, at);
		if (t != null)
			return isPosInfos(t);

		var of:Dynamic = calledOf(callee, null);
		var fn:Null<FunctionDecl> = of is ScriptedClass && calledName != null ? (cast of : ScriptedClass).functionDeclared(calledName) : null;
		return fn != null && (cast of : ScriptedClass).interp.isPlace(fn.args, fn.expr, at, seen);
	}

	/**
	 * Puts the arguments of a call in the parameters they are meant for, when there are fewer of them.
	 *
	 * An optional parameter whose type does not take the next argument is left out, as Haxe reads such a call.
	 * When that does not account for every argument, the ones there are go to the required parameters first.
	 *
	 * @param params The parameters.
	 * @param args The arguments as the call wrote them.
	 * @param required How many parameters have to be given.
	 * @param rest Whether the last parameter takes all that are left.
	 * @return An argument for each parameter, null where one was left out.
	 */
	function place(params:Array<Argument>, args:Array<Dynamic>, required:Int, rest:Bool):Array<Dynamic> {
		var count:Int = rest ? params.length - 1 : params.length;
		var placed:Array<Int> = [];
		var at:Int = 0;

		for (i in 0...count) {
			var p:Argument = params[i];
			if (at < args.length && (!p.opt || args[at] == null || matchesType(args[at], p.t ?? kindOf(p.value)) || isArgumentUnchecked(at)))
				placed.push(at++);
			else if (p.opt)
				placed.push(-1);
			else
				break;
		}

		if (placed.length < count || (!rest && at < args.length)) {
			var spare:Int = args.length - required;
			placed = [];
			at = 0;

			for (i in 0...count) {
				if (!params[i].opt) {
					placed.push(at++);
				} else if (spare > 0) {
					placed.push(at++);
					spare--;
				} else {
					placed.push(-1);
				}
			}
		}

		if (arriving != null) {
			var given:Array<Null<Expr>> = arriving;
			arriving = [for (from in placed) from < 0 ? null : given[from]];
		}

		var arranged:Array<Dynamic> = [for (from in placed) from < 0 ? null : args[from]];
		return rest ? arranged.concat(args.slice(at)) : arranged;
	}

	/** @return The type a default value gives the parameter it is for, as far as it shows. */
	static function kindOf(value:Null<Expr>):Null<CType> {
		return switch (value?.e) {
			case EConst(CInt(_)): CTPath(['Int'], null);
			case EConst(CFloat(_)): CTPath(['Float'], null);
			case EConst(CString(_, _)): CTPath(['String'], null);
			case EIdent('true' | 'false'): CTPath(['Bool'], null);
			case _: null;
		}
	}

	/**
	 * Evaluates an array literal, a map literal, or a comprehension.
	 *
	 * @param arr The literal's elements, or the single comprehension expression.
	 * @param t The declared type, used to pick the map implementation for an empty `Map` literal.
	 * @return The array or map.
	 */
	function evalArrayDecl(arr:Array<Expr>, t:Null<CType>):Dynamic {
		if (arr.length == 1 && isComprehension(arr[0])) {
			var into:Comprehension = new Comprehension(settled(elementBehind(t)), settled(keyBehind(t)));
			collect(arr[0], into);
			if (into.built != null) {
				if (into.held != null || into.keys != null)
					Shapes.note(into.built, containerOf(into.built, into.held, into.keys));
				return into.built;
			}

			var empty:Dynamic = (t == null) ? null : emptyMap(t);
			if (empty == null)
				empty = yieldsPairs(arr[0]) ? cast new AnyMap() : cast new Array<Dynamic>();
			return empty;
		}

		if (arr.length == 0) {
			var map:Dynamic = t == null ? null : emptyMap(t);
			if (map == null)
				map = new Array<Dynamic>();
			return map;
		}

		var of:Null<CType> = settled(elementBehind(t));
		var by:Null<CType> = null;
		var made:Dynamic = null;

		if (ExprTools.expr(arr[0]).match(EBinop("=>", _))) {
			var keys:Array<Dynamic> = [];
			var values:Array<Dynamic> = [];
			var named:Null<CType> = settled(keyBehind(t));

			for (e in arr) {
				switch (ExprTools.expr(e)) {
					case EBinop("=>", eKey, eValue):
						var key:Dynamic = element(eKey, named);
						if (named == null && key is AbstractValue)
							by ??= Shapes.ofBox(key);
						keys.push(AbstractTools.underlying(key ?? (named == null ? null : filled(named))));
						values.push(held(eValue, of));
					default:
						position = e.pos;
						error(ECustom("Invalid map key=>value expression"));
				}
			}

			if (of == null)
				alignNumbers(values);
			made = makeMap(keys, values);
		} else {
			var list:Array<Dynamic> = [for (e in arr) held(e, of)];
			if (of == null)
				alignNumbers(list);
			made = list;
		}

		if (holding != null || by != null) {
			Shapes.note(made, containerOf(made, holding, by));
			holding = null;
		}

		return made;
	}

	/** @return A type, or null for a type parameter, which is whatever a value turns out to be. */
	static inline function settled(t:Null<CType>):Null<CType> {
		return t.match(CTPath(['Dynamic'], [CTNamed(_, _)])) ? null : t;
	}

	/**
	 * Makes every number in a list a `Float` when one is, as a literal of both kinds is a list of `Float`s to Haxe.
	 *
	 * @param values The values of a literal, changed in place.
	 */
	static function alignNumbers(values:Array<Dynamic>):Void {
		var hasFloat:Bool = false;
		var hasInt:Bool = false;
		for (v in values)
			switch (Numbers.kind(v)) {
				case Numbers.INT: hasInt = true;
				case Numbers.FLOAT: hasFloat = true;
				case _: if (v != null) return;
			}

		if (hasFloat && hasInt)
			for (i => v in values)
				if (Numbers.kind(v) == Numbers.INT)
					values[i] = (v : Int) + 0.0;
	}

	/** What the array or map being made holds, when that is of an abstract or holds such values. */
	var holding:Null<CType> = null;

	/**
	 * Evaluates what goes into an array or a map. A value of an abstract stays in its box there until it leaves for
	 * compiled code, see `AbstractTools.openInside`.
	 *
	 * @param e The expression.
	 * @param t The type written for what is held, or null.
	 * @return The value, converted where an abstract says how.
	 */
	function held(e:Expr, t:Null<CType>):Dynamic {
		var known:Null<CType> = holding;
		holding = null;
		var v:Dynamic = element(e, t);

		if (v is AbstractValue) {
			AbstractTools.nested = true;
			known ??= Shapes.ofBox(v);
		} else if (Shapes.any) {
			known ??= Shapes.of(v);
		}

		holding = known;
		return v;
	}

	/**
	 * @param e The expression.
	 * @param t The type written for what is held, or null.
	 * @return Its value, converted where an abstract says how.
	 */
	function element(e:Expr, t:Null<CType>):Dynamic {
		var v:Dynamic = expr(e, t);
		if (t == null)
			return isChanging(v, e) ? firmed(v, e) : v;
		return v == null || v is AbstractValue || isAbstractType(t) ? placedAs(v, t, e, this) : fitting(v, t, e, this);
	}

	/** What stands for a type nothing tells yet. */
	static final UNSAID:CType = CTPath(['Dynamic'], [CTNamed('?', CTPath(['Dynamic'], null))]);

	/** @return The type of an array or a map of values of a type, whose keys are of another, where these are known. */
	function containerOf(made:Dynamic, t:Null<CType>, ?by:CType):CType {
		return isMap(made) ? CTPath(['Map'], [by ?? CTPath(['Dynamic'], null), t ?? UNSAID]) : CTPath(['Array'], [t ?? UNSAID]);
	}

	/**
	 * @param e The single element of an array literal.
	 * @return Whether it is a loop, which makes the literal a comprehension.
	 */
	static function isComprehension(e:Expr):Bool {
		return switch (ExprTools.expr(e)) {
			case EFor(_, _, _) | EForGen(_, _) | EWhile(_, _) | EDoWhile(_, _): true;
			case EParent(inner): isComprehension(inner);
			case _: false;
		}
	}

	/**
	 * Evaluates what a comprehension loops over, adding what it yields.
	 *
	 * @param e The expression: a loop, block or branch adds what the ones inside it yield.
	 * @param into What is being built.
	 */
	function collect(e:Expr, into:Comprehension):Void {
		position = e.pos;

		switch (e.e) {
			case EFor(n, it, body):
				forLoop(n, it, body, into);
			case EForGen(it, body):
				forGen(it, body, into);
			case EWhile(cond, body):
				whileLoop(cond, body, into);
			case EDoWhile(cond, body):
				doWhileLoop(cond, body, into);
			case EParent(inner):
				collect(inner, into);
			case EBlock(exprs) if (exprs.length > 0):
				var old:Int = declaredNames.length;
				for (i => inner in exprs) {
					if (i == exprs.length - 1)
						collect(inner, into);
					else
						line(inner);
					if (unwinding)
						break;
				}
				restore(old);
			case EIf(cond, then, otherwise):
				if (holds(cond))
					collect(then, into);
				else if (otherwise != null)
					collect(otherwise, into);
			case ESwitch(subject, cases, def):
				evalSwitch(subject, cases, def, null, into);
			case EBinop('=>', k, v):
				var key:Dynamic = element(k, into.by);
				into.put(key ?? (into.by == null ? null : filled(into.by)), element(v, into.of));
			default:
				var v:Dynamic = element(e, into.of);
				if (!unwinding)
					into.add(v);
		}
	}

	/**
	 * @param e What a comprehension evaluates.
	 * @return Whether it yields `key => value`, which makes it a map even when nothing is yielded.
	 */
	static function yieldsPairs(e:Null<Expr>):Bool {
		return e != null && switch (e.e) {
			case EFor(_, _, body) | EForGen(_, body) | EWhile(_, body) | EDoWhile(_, body) | EParent(body): yieldsPairs(body);
			case EBlock(exprs): yieldsPairs(exprs[exprs.length - 1]);
			case EIf(_, then, otherwise): yieldsPairs(then) || yieldsPairs(otherwise);
			case ESwitch(_, cases, def): yieldsPairs(cases.length > 0 ? cases[0].expr : def);
			case EBinop('=>', _, _): true;
			case _: false;
		}
	}

	/**
	 * @param path `Map` as written.
	 * @return The class the module calls that, by an import or in its package, or null when it is Haxe's.
	 */
	function ownMap(path:String):Dynamic {
		var t:Dynamic = imports.kept(path) ?? packageType(path);
		if (t is IScriptedType)
			return t;
		if (t == null || !TypeTools.isClass(t))
			return null;

		var named:Null<String> = Type.getClassName(t);
		return (named == null || named == 'Map' || named == 'haxe.ds.Map') ? null : t;
	}

	/**
	 * Makes the map an empty literal stands for where one is declared.
	 *
	 * @param t The declared type.
	 * @return The map, or null when the type is not one.
	 */
	function emptyMap(t:CType):Dynamic {
		switch (t) {
			case CTParent(inner) | CTOpt(inner) | CTPath(['Null'], [inner]):
				return emptyMap(inner);

			case CTPath(path, params):
				var fullPath:String = path.join('.');

				if ((fullPath == 'Map' || fullPath == 'haxe.ds.Map') && ownMap(fullPath) == null) {
					switch (params) {
						case [CTPath(['String'], _), _]:
							return new haxe.ds.StringMap<Dynamic>();
						case [CTPath(['Int'], _), _]:
							return new haxe.ds.IntMap<Dynamic>();
						case [CTAnon(_), _]:
							return new haxe.ds.ObjectMap<Dynamic, Dynamic>();
						case [CTPath(key, _), _] if (isObjectType(key.join('.'))):
							return new haxe.ds.ObjectMap<Dynamic, Dynamic>();
						case [CTPath(key, _), _] if (TypeTools.isEnumType(typeNamed(key.join('.'))) || typeNamed(key.join('.')) is ScriptedEnum):
							return new ScriptedEnumMap();
						case _:
							return new AnyMap();
					}
				}

				if (!isResolvable(fullPath))
					return null;

				var named:Dynamic = resolve(fullPath);
				if (named is ScriptedTypedef) {
					var aliased:Dynamic = (cast named : ScriptedTypedef).alias;
					named = aliased;
				}

				if (named == haxe.ds.EnumValueMap)
					return new ScriptedEnumMap();
				if (named == haxe.ds.IntMap || named == haxe.ds.StringMap || named == haxe.ds.ObjectMap)
					return Type.createInstance(named, []);

				return null;

			case _:
				return null;
		}
	}

	/**
	 * Evaluates a `switch`, including capture variables, extractors, guards and `|` alternatives.
	 *
	 * @param e The value being matched.
	 * @param cases Its cases.
	 * @param def Its default branch, if any.
	 * @param t The type its value is expected to take, when the caller knows it.
	 * @param into The comprehension its branches add to, when it is part of one.
	 * @param isLine Whether nobody asks for its value, see `line`.
	 * @return The value of the branch that matched, or null when none did.
	 */
	@:noinline function evalSwitch(e:Expr, cases:Array<{values:Array<Expr>, expr:Expr, ?guard:Expr}>, def:Null<Expr>, ?t:CType,
			?into:Comprehension, isLine:Bool = false):Dynamic {
		var subject:Dynamic = expr(e);
		var above:Null<Expr> = looked;
		looked = e;
		var old:Int = declaredNames.length;
		var asked:Bool = Shapes.any;
		var kind:Null<CType> = asked ? matchedType(e, subject) : null;
		var bare:Null<CType> = kind != null && TypeParams.any ? bareType(e) : null;

		for (c in cases) {
			for (pattern in c.values) {
				if (!asked && namesFields(pattern)) {
					asked = true;
					kind = matchedType(e, subject);
				}

				untoldKind = bare;
				if (matches(pattern, subject, kind) && (c.guard == null || holds(c.guard))) {
					looked = above;
					var v:Dynamic = null;
					if (isLine)
						line(c.expr);
					else if (into != null)
						collect(c.expr, into);
					else {
						v = branchAs(expr(c.expr, t), t, c.expr);
						if (Shapes.any)
							leaving(v, c.expr);
					}

					restore(old);
					return v;
				}

				restore(old);
			}
		}

		looked = above;
		if (def == null)
			return null;
		if (into == null && !isLine)
			return branchAs(expr(def, t), t, def);

		if (isLine)
			line(def);
		else
			collect(def, into);
		return null;
	}

	/** The type of what the pattern being matched looks at by what is declared where the `switch` is written, see `bareType`. */
	var untoldKind:Null<CType> = null;

	/** Stands for the type of a list that is matched as it is written, whose elements are each of a type of their own. */
	static inline var EACH:String = '#each';

	/** @return The type of what is matched, with the full path of every type in it, or null. */
	function matchedType(e:Expr, v:Dynamic):Null<CType> {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): matchedType(inner, v);
			case EArrayDecl(parts) if (v is Array && (cast v : Array<Dynamic>).length == parts.length):
				CTPath([EACH], [for (i => part in parts) inFull(part, (cast v : Array<Dynamic>)[i]) ?? CTPath(['Dynamic'], null)]);
			case _: inFull(e, v);
		}
	}

	/** Binds what a pattern captures, and notes what it holds where the pattern tells that. */
	function capture(id:String, v:Dynamic, t:Null<CType>):Void {
		var l:Variable = bindDeclared(Lending.back(v));
		if (t != null && Shapes.isFree(l) && isHolding(v) && holdsAbstracts(t))
			Shapes.mark(l, t);
		if (untoldKind != null && v is AbstractValue && TypeParams.isName(untoldKind))
			l.t = BARE;
		declare(id, l);
	}

	/**
	 * Matches a pattern inside another one.
	 *
	 * @param e The pattern.
	 * @param v What it looks at.
	 * @param t The type of that, or null.
	 * @param bare The same by what is declared where the `switch` is written, or null.
	 * @return Whether it matched.
	 */
	function matchesInside(e:Expr, v:Dynamic, t:Null<CType>, bare:Null<CType>):Bool {
		var around:Null<CType> = untoldKind;
		untoldKind = bare;
		var isMatched:Bool = matches(e, v, t);
		untoldKind = around;
		return isMatched;
	}

	/** @return What a type gives for the type parameters in the type of an argument of an enum constructor, or null. */
	function argumentKind(of:ScriptedEnum, constructor:String, at:Int, t:Null<CType>):Null<CType> {
		var kind:Null<CType> = of.argumentType(constructor, at);
		if (!TypeParams.isOpen(kind))
			return kind;

		var given:Null<Array<CType>> = t == null ? null : enumGiven(t);
		return given == null ? null : settled(TypeParams.filled(kind, @:privateAccess of.decl.params, given));
	}

	/** @return The type of an argument of an enum constructor by what is declared where the `switch` is written, or null. */
	function bareArgument(of:EnumDecl, kind:Null<CType>):Null<CType> {
		if (kind == null || !TypeParams.isOpen(kind))
			return null;

		var given:Null<Array<CType>> = bareGiven(untoldKind);
		return given == null || of.params == null || given.length != of.params.length ? null : TypeParams.filled(kind, of.params, given);
	}

	/** @return What a type gives for the type parameters of what it names, type parameters among that. */
	static function bareGiven(t:Null<CType>):Null<Array<CType>> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): bareGiven(inner);
			case CTPath(_, params): params;
			case _: null;
		}
	}

	/** @return Like `argumentKind`, for an enum of the library. */
	function lentKind(of:EnumDecl, constructor:String, at:Int, t:Null<CType>):Null<CType> {
		var kind:Null<CType> = Externs.takenBy(of, constructor, at);
		var given:Null<Array<CType>> = t == null || kind == null ? null : enumGiven(t);
		return given == null ? null : settled(TypeParams.filled(kind, of.params, given));
	}

	/** What the `switch` running looks at. */
	var looked:Null<Expr> = null;

	/**
	 * Reads the right side of a comparison, where a bare name is first a constructor of the type of what stands on the
	 * left.
	 *
	 * @param a The value of the left side.
	 * @param e1 The left side.
	 * @param e2 The right side.
	 * @return The value of the right side.
	 */
	function compared(a:Dynamic, e1:Expr, e2:Expr):Dynamic {
		switch (e2.e) {
			case EIdent(id) if (id.isTypeIdentifier() && slot(id) == null):
				var made:Dynamic = constantFor(a, id);
				if (made == null) {
					var t:Null<CType> = declaredType(e1);
					made = t == null ? null : writtenIn.constructorIn(t, id);
				}
				if (made == null && !isResolvable(id)) {
					var t:Null<CType> = enumBeside(a);
					made = t == null ? null : constructorIn(t, id);
				}
				if (made != null)
					return made;
			case ECall({e: EIdent(id)}, _) if (id.isTypeIdentifier() && slot(id) == null && !isResolvable(id)):
				return expr(e2, enumBeside(a));
			case _:
		}

		var by:Null<CType> = wantedBeside(a, e1, e2);
		return by == null ? expr(e2, null) : ledInto(expr(e2, by), by, e2);
	}

	/**
	 * @param v What a choice gave that is compared with a value of an abstract.
	 * @param t The type of that.
	 * @param from The choice.
	 * @return It as a value of the same abstract, where only another one leads there that this is made from. Haxe goes that way
	 *         with everything but numbers and truth values.
	 */
	function ledInto(v:Dynamic, t:CType, from:Expr):Dynamic {
		if (v == null || v is AbstractValue || Numbers.isConvertible(v))
			return v;
		var of:Null<ScriptedAbstract> = abstractNamed(t);
		return of != null && of.isLed(v) ? placedAs(v, t, from, this) : v;
	}

	/** @return The enum a value is of, or null for one of another kind. */
	function enumBeside(v:Dynamic):Null<CType> {
		return Reflect.isEnumValue(v) ? CTPath(Type.getEnumName(Type.getEnum(v)).split('.'), null) : null;
	}

	/** @return What a bare name stands for where a value of the abstract another one is of is meant, or null. */
	static function constantFor(v:Dynamic, id:String):Dynamic {
		return v is ScriptedAbstractValue ? (cast v : ScriptedAbstractValue).owner.constructorFor(id) : null;
	}

	/**
	 * Matches a pattern against a value, binding what it captures in the current scope.
	 *
	 * A lower-case identifier is a capture and an upper-case one is a type or constructor, which is
	 * why an unresolved upper-case name is an error rather than a silent catch-all.
	 *
	 * @param e The pattern.
	 * @param v The value being matched.
	 * @param t The type it is declared with, with the full path of every type in it, where that is known.
	 * @return Whether it matched. What it captured stays bound either way, until the caller's scope is restored.
	 */
	function matches(e:Expr, v:Dynamic, ?t:CType):Bool {
		position = e.pos;
		var bare:Dynamic = AbstractTools.underlying(v);

		switch (e.e) {
			case EIdent('_'):
				return true;

			case EIdent(id):
				return matchesName(id, v, t);

			case EVar(id):
				capture(id, v, t);
				return true;

			case EConst(_) | EField(_, _, _) | EUnop(_, _, _):
				return matchValues(expr(e), bare);

			case EParent(inner) | ECheckType(inner, _) | EMeta(_, _, inner):
				return matches(inner, v, t);

			case EBinop('=', {e: EIdent(id)}, inner):
				capture(id, v, t);
				return matches(inner, v, t);

			case EBinop('=>', extractor, inner):
				var mark:Int = declaredNames.length;
				capture('_', v, t);
				var extracted:Dynamic = expr(extractor);
				var kind:Null<CType> = Shapes.any || namesFields(inner) ? inFull(extractor, extracted) : null;
				restore(mark);
				return matchesInside(inner, extracted, kind, null);

			case EBinop('|', left, right):
				var mark:Int = declaredNames.length;
				if (matches(left, v, t))
					return true;
				restore(mark);
				return matches(right, v, t);

			case EObject(fields):
				if (!Reflect.isObject(bare))
					return false;
				for (field in fields) {
					var held:Dynamic = v is AbstractValue ? get(v, field.name) : Reflect.keptProperty(v, field.name);
					var kind:Null<CType> = memberKind(t, field.name);
					if (held == null && kind == null && !hasMember(bare, field.name))
						return false;
					if (kind != null) {
						held = asMatched(isAbstractType(kind) ? lying(held, kind) : held, kind);
						#if target.static
						var isConstant:Bool = isConstantPattern(field.e);
						if (held != null)
							held = isConstant || Origin.isNullable(kind) ? asBasic(held, kind) : held;
						else if (isConstant)
							held = emptyOf(kind);
						#end
					}
					if (!matchesInside(field.e, held, kind, untoldKind == null ? null : memberKind(untoldKind, field.name)))
						return false;
				}
				return true;

			case EArrayDecl(elements):
				if (!(bare is Array) || (bare : Array<Dynamic>).length != elements.length)
					return false;

				var kinds:Null<Array<CType>> = switch (t) {
					case CTPath([EACH], each): each;
					case _: null;
				}
				var kind:Null<CType> = kinds == null && t != null ? elementBehind(t) : null;
				for (i => element in elements) {
					var of:Null<CType> = kinds == null ? kind : kinds[i];
					if (!matchesInside(element, of == null ? (bare : Array<Dynamic>)[i] : asMatched((bare : Array<Dynamic>)[i], of), of, untoldKind == null ? null : elementBehind(untoldKind)))
						return false;
				}
				return true;

			case ECall(callee, params):
				if (!isConstructor(callee, bare))
					return false;

				var held:Array<Dynamic> = Type.enumParameters(bare);
				var made:Null<ScriptedEnum> = bare is ScriptedEnumValue ? cast (cast bare : ScriptedEnumValue).typeGetEnum() : null;
				#if (hxscript_cppia || hxscript_hl)
				if (made == null && environment != null && environment.substituting && !(bare is HostEnumValue))
					made = environment.enumOf(bare);
				#end
				var of:Null<CType> = t == null ? Shapes.of(bare) : TypeParams.isOpen(t) ? TypeParams.completed(absolute(t), Shapes.of(bare)) : t;
				var lent:Null<EnumDecl> = made == null && of != null && Shapes.any && !(bare is HostEnumValue) ? Externs.enumOf(HaxeType.getEnum(bare)) : null;
				var hosted:Null<CType> = made == null && lent == null && Shapes.any && !(bare is HostEnumValue || bare is ScriptedEnumValue) && HaxeReflect.isEnumValue(bare)
					? Members.member(HaxeType.getEnumName(HaxeType.getEnum(bare)), constructorOf(bare), true)
					: null;
				for (i => param in params) {
					var v:Dynamic = held == null ? null : held[i];
					var kind:Null<CType> = null;
					if (made != null)
						kind = argumentKind(made, constructorOf(bare), i, of);
					else if (lent != null)
						kind = lentKind(lent, constructorOf(bare), i, of);
					else if (hosted != null)
						kind = settled(takenAt(hosted, i));
					var bareKind:Null<CType> = untoldKind == null || kind == null || hosted != null ? null : bareArgument(made != null ? @:privateAccess made.decl : lent, made != null ? made.argumentType(constructorOf(bare), i) : Externs.takenBy(lent, constructorOf(bare), i));
					if (!matchesInside(param, kind == null ? v : asMatched(v, kind), kind, bareKind))
						return false;
				}
				return true;

			default:
				error(EUnrecognizedPattern(e));
				return false;
		}
	}

	/** @return Whether a pattern is nothing but a value to hold another one against, or several, without the word `null`. */
	public static function isConstantPattern(e:Expr):Bool {
		return switch (e.e) {
			case EConst(_) | EField(_, _, _) | EUnop(_, _, _): true;
			case EIdent(id): id == 'true' || id == 'false' || id.isTypeIdentifier();
			case EParent(inner) | EMeta(_, _, inner) | ECheckType(inner, _): isConstantPattern(inner);
			case EBinop('|', left, right): isConstantPattern(left) && isConstantPattern(right);
			case _: false;
		}
	}

	/**
	 * @param e A pattern.
	 * @return Whether it looks at the fields of a structure, which the declared type may say can be missing.
	 */
	static function namesFields(e:Expr):Bool {
		return switch (e.e) {
			case EObject(_): true;
			case EParent(inner) | EMeta(_, _, inner) | EBinop('=', _, inner) | EBinop('=>', _, inner): namesFields(inner);
			case EBinop('|', left, right): namesFields(left) || namesFields(right);
			case EArrayDecl(parts): Lambda.exists(parts, namesFields);
			case _: false;
		}
	}

	/** @return Whether an object has a field of a name, whatever is in it. */
	function hasMember(v:Dynamic, name:String):Bool {
		if (Reflect.hasField(v, name) || slotOf(v, name) != null)
			return true;

		var of:Dynamic = Type.getClass(v);
		return of != null && Type.getInstanceFields(of).indexOf(name) >= 0;
	}

	/**
	 * @param e An expression.
	 * @param v What it gave.
	 * @return The type it is declared with or that is noted for its value, with the full path of every type in it, or null.
	 */
	function inFull(e:Expr, ?v:Dynamic):Null<CType> {
		var t:Null<CType> = valueType(e, v);
		return t == null ? null : writtenIn.absolute(t);
	}

	/** @return What a pattern looks at inside a value, the way a script has it, see `asRead`. */
	function asMatched(v:Dynamic, t:CType):Dynamic {
		writtenIn = this;
		return Reflect.isFunction(v) ? asRead(v, t) : boxedAs(v, t);
	}

	/** @return The type of a field of a type written in full, or null. */
	function memberKind(t:Null<CType>, name:String):Null<CType> {
		if (t == null)
			return null;

		writtenIn = this;
		var kind:Null<CType> = fieldType(t, name);
		return kind == null || writtenIn == this ? kind : writtenIn.absolute(kind);
	}

	/** @return A value in the box of the abstract a type written in full names, or as it is. */
	function boxedAs(v:Dynamic, t:CType):Dynamic {
		return (v == null || v is AbstractValue || !isAbstractType(t)) ? v : asKept(v, t);
	}

	/**
	 * Matches a bare name in a pattern.
	 *
	 * @param id The name.
	 * @param v The value being matched.
	 * @param t The type it is declared with, where that is known.
	 * @return Whether it matched, which a name standing for nothing constant always does, and is bound to the value.
	 */
	function matchesName(id:String, v:Dynamic, t:Null<CType>):Bool {
		var made:Null<String> = null;
		if (id.isTypeIdentifier()) {
			made = constructorOf(AbstractTools.underlying(v));
			if (made == id)
				return true;

			if (made == null && v != null) {
				var constant:Dynamic = constantFor(v, id);
				if (constant == null && !(v is AbstractValue)) {
					var kind:Null<CType> = t ?? (looked == null ? null : inFull(looked));
					constant = kind == null ? null : constructorIn(kind, id);
				}
				if (constant != null)
					return matchValues(constant, v);
			}
		}

		if (imports.exists(id) || variables.exists(id))
			return matchValues(resolve(id), v);

		/**
		 * A static of the class running, which Haxe matches as a constant when it is inline
		 * or read-only: compared, not captured, and not an unknown name either.
		 */
		var holder:ScriptedClass = (viewed != null && viewed.reflectHasField(id)) ? viewed : ownerClass;
		if (holder != null && holder.reflectHasField(id) && (id.isTypeIdentifier() || holder.isConstantStatic(id)))
			return matchValues(holder.reflectGetField(id), v);

		if (outer != null && id.isTypeIdentifier() && (outer.imports.exists(id) || outer.variables.exists(id)))
			return matchValues(outer.resolve(id), v);

		if (id.isTypeIdentifier()) {
			var near:Dynamic = packageType(id);
			if (near != null)
				return matchValues(resolveMirror(near), v);

			/**
			 * A constructor of whatever is being matched, which is how Haxe reads a bare
			 * upper-case name in a pattern: the subject's type is what the pattern is checked
			 * against, so `case None:` needs no import and names nothing that has to resolve.
			 * Only reached once the name has failed to resolve as anything else, and only
			 * when the subject really is an enum value, so a mistyped name still says so.
			 */
			v = AbstractTools.underlying(v);
			if (v == null)
				return false;
			if (constructorOf(v) != null)
				return constructorOf(v) == id;

			throw 'Unknown identifier: $id, pattern variables must be lower-case or with \'var \' prefix';
		}

		capture(id, v, t);
		return true;
	}

	/**
	 * Whether a pattern's callee names the constructor a value was made with.
	 *
	 * @param callee The callee.
	 * @param v The value being matched.
	 * @return False for a value that is not of an enum, too.
	 */
	function isConstructor(callee:Expr, v:Dynamic):Bool {
		var made:Null<String> = constructorOf(v);
		if (made == null)
			return false;

		switch (ExprTools.expr(callee)) {
			case EField(_, f, _):
				return f == made;

			case EIdent(id):
				return id == made || renames(id, made, Type.getEnum(v));

			case _:
				error(EUnrecognizedPattern(callee));
				return false;
		}
	}

	/**
	 * @param id A name.
	 * @param constructor The constructor of an enum.
	 * @param t The enum.
	 * @return Whether the name was given to that constructor by an import.
	 */
	function renames(id:String, constructor:String, t:Dynamic):Bool {
		var found:Dynamic = imports.kept(id) ?? variables.kept(id) ?? outer?.imports.kept(id);
		return switch (found is Reference ? cast(found, Reference) : null) {
			case REnumValue(from, i):
				from = liveEnum(from);
				Type.getEnumConstructs(from)[i] == constructor && sameEnum(from, t);
			case _:
				false;
		}
	}

	/**
	 * @param a An enum.
	 * @param b Another, or null when it is not known.
	 * @return Whether they are the same one, a reloaded one included.
	 */
	static function sameEnum(a:Dynamic, b:Dynamic):Bool {
		return a == b || a == null || b == null || Type.getEnumName(a) == Type.getEnumName(b);
	}

	/**
	 * Evaluates a `try`/`catch`, kept out of `expr` deliberately.
	 *
	 * Clauses are tried in declaration order (typed multi-catch); the first whose declared type
	 * accepts the value runs, otherwise the error goes on. `into` is the type expected of the value,
	 * and with `isLine` nobody asks for one, see `line`.
	 */
	@:noinline function evalTry(e:Expr, n:String, t:Null<CType>, ecatch:Expr,
			extra:Array<{v:String, t:Null<CType>, expr:Expr}>, into:Null<CType>, isLine:Bool = false):Dynamic {
		var old:Int = declaredNames.length;
		var failure:Null<haxe.Exception> = null;
		var value:Dynamic = null;

		try {
			if (isLine)
				line(e);
			else
				value = branchAs(expr(e, into), into, e);
		} catch (err:haxe.Exception) {
			failure = err;
		}

		if (failure == null)
			return value;

		var raw:Dynamic = @:privateAccess failure.unwrap();
		if (raw is haxe.ValueException)
			raw = (cast raw : haxe.ValueException).value;

		/** Not a script's to catch: the static it needs is not there yet and its class is started again later. */
		if (raw is Defer)
			rethrow(failure);

		restore(old);

		var held:Dynamic = caughtAs(t, failure, raw);
		if (held != notCaught)
			return runCatch(n, t, ecatch, failure, held, into, isLine);

		if (extra != null) {
			for (c in extra) {
				held = caughtAs(c.t, failure, raw);
				if (held != notCaught)
					return runCatch(c.v, c.t, c.expr, failure, held, into, isLine);
			}
		}

		return rethrow(failure);
	}

	/** What `caughtAs` answers for a clause that does not take the error. */
	static var notCaught(default, never):Dynamic = {};

	/**
	 * What a `catch` clause's variable holds.
	 *
	 * That is the thrown value, or Haxe's own exception around it where the clause asks for one. A type
	 * nothing answers to takes everything.
	 *
	 * @param t The clause's declared type, or null for an untyped one.
	 * @param raised What was caught.
	 * @param raw What was thrown.
	 * @return The value, or `notCaught` when the clause does not take it.
	 */
	function caughtAs(t:Null<CType>, raised:haxe.Exception, raw:Dynamic):Dynamic {
		switch (t) {
			case CTParent(inner):
				return caughtAs(inner, raised, raw);

			case CTPath(path, _):
				var type:Dynamic = null;

				switch (path) {
					case ['Dynamic'] | ['Any']:
						return raw;
					case ['haxe', 'Exception']:
						type = haxe.Exception;
					case ['Exception'] if (!(imports.kept('Exception') is ScriptedClass)):
						type = haxe.Exception;
					default:
						try {
							type = ScriptedTools.resolveType(t, null, this);
						} catch (_:haxe.Exception) {}
						if (type == null && outer != null)
							try {
								type = ScriptedTools.resolveType(t, null, outer);
							} catch (_:haxe.Exception) {}
				}

				if (type == null || Std.isOfType(raw, type))
					return raw;

				return (!(raw is haxe.Exception) && Std.isOfType(raised, type)) ? raised : notCaught;

			case _:
				return raw;
		}
	}

	/**
	 * Runs one `catch` clause with its exception variable bound.
	 *
	 * @param name The exception variable's name.
	 * @param t Its declared type.
	 * @param body The clause.
	 * @param raised What was caught.
	 * @param held What the variable holds.
	 * @param into The type expected of the value, or null.
	 * @param isLine Whether nobody asks for a value, see `line`.
	 * @return The clause's value.
	 */
	function runCatch(name:String, t:Null<CType>, body:Expr, raised:haxe.Exception, held:Dynamic, into:Null<CType>, isLine:Bool):Dynamic {
		var old:Int = declaredNames.length;
		declare(name, (t == null && !(held is haxe.Exception)) ? new CaughtVariable(held, raised) : bindDeclared(held));

		var v:Dynamic = null;
		if (isLine)
			line(body);
		else
			v = branchAs(expr(body, into), into, body);
		restore(old);
		Blame.clear();
		return v;
	}

	/**
	 * Evaluates a metadata wrapper, kept out of `expr` for the same reason `evalTry` is.
	 *
	 * Metadata never appears inside a loop, so this body only ever competed for registers and
	 * instruction cache with the node kinds that do. With `isLine` nobody asks for a value, see `line`.
	 */
	@:noinline function evalMeta(meta:String, args:Array<Expr>, e:Expr, ?t:CType, isLine:Bool = false):Dynamic {
		switch (ExprTools.expr(e)) {
			case EDecl(decl):
				attachMeta(decl, {name: meta, params: args});
			default:
		}

		var isDirect:Bool = meta == ':bypassAccessor';
		var r:Dynamic = null, old:Int = metas.length;
		var bareBefore:Int = bare;
		var failure:Null<haxe.Exception> = null;
		if (isDirect)
			bare++;
		else
			metas.push({name: meta, params: args});

		try {
			if (isLine && !isDirect)
				line(e);
			else
				r = isDirect ? bared(e, t) : expr(e, t);
		} catch (e:haxe.Exception) {
			failure = e;
		}

		metas.resize(old);
		bare = bareBefore;
		if (failure != null)
			rethrow(failure);

		if (meta == OPENING)
			begun = duplicate(locals);

		return r;
	}

	/** How many accesses are still to be made straight to the storage. */
	var bare:Int = 0;

	/**
	 * Evaluates what `@:bypassAccessor` stands before. Each one is about one access, and they are taken in the order in
	 * which the accesses are made: `@:bypassAccessor a.b` is about `a` when that is a field itself, and about `b` when `a` is
	 * a local. Of a change such as `a += 1` the write comes first.
	 *
	 * @param e The expression.
	 * @param t The type the result is expected to take.
	 * @return Its value.
	 */
	function bared(e:Expr, ?t:CType):Dynamic {
		if (bare == 0)
			return expr(e, t);

		switch (e.e) {
			case EParent(inner):
				return bared(inner, t);

			case EMeta(':bypassAccessor', _, inner):
				bare++;
				return bared(inner, t);

			case EIdent(id) if (isAccess(id)):
				return directly(() -> expr(e, t));

			case EField(owner, f, maybe) if (!startsAtPackage(e)):
				var o:Dynamic = bared(owner);
				return bare == 0 ? fromType(o, f, maybe) : directly(() -> fromType(o, f, maybe));

			case EField(owner, f, maybe):
				var o:Dynamic = expr(owner);
				return directly(() -> fromType(o, f, maybe));

			case EBinop('=', target, value) if (!target.e.match(EArray(_, _))):
				return change(target, null, value, 0, false);

			case EBinop(op, target, value) if (changes(op) && !target.e.match(EArray(_, _))):
				return change(target, op, value, 0, false);

			case EUnop(op = '++' | '--', isPrefix, target) if (!target.e.match(EArray(_, _))):
				return change(target, '+=', null, op == '++' ? 1 : -1, !isPrefix);

			case ECall({e: EIdent(_) | EField(_, _, _)}, _):
				bare--;
				return unbared(e, t);

			case _:
				return unbared(e, t);
		}
	}

	/** @return The value of an expression whose accesses are the usual ones. */
	function unbared(e:Expr, ?t:CType):Dynamic {
		var left:Int = bare;
		bare = 0;
		var v:Dynamic = expr(e, t);
		bare = left;
		return v;
	}

	/** Makes one access straight to the storage. */
	function directly(access:Void->Dynamic):Dynamic {
		var left:Int = bare - 1;
		bare = 0;
		metas.push({name: ':bypassAccessor', params: null});
		var v:Dynamic = access();
		metas.pop();
		bare = left;
		return v;
	}

	/**
	 * Writes a variable or a field, the first access of which goes straight to the storage.
	 *
	 * @param target What is written.
	 * @param op The operator of a change such as `+=`, or null when it is an assignment.
	 * @param value What is written or stands on the right side, or null when it is counted.
	 * @param by What it is counted by.
	 * @param isOld Whether what was there before is the answer.
	 * @return What the assignment gives.
	 */
	function change(target:Expr, op:Null<String>, value:Null<Expr>, by:Int, isOld:Bool):Dynamic {
		var owner:Dynamic = null;
		var from:Null<Expr> = null;
		var name:String = '';
		var isBare:Bool = false;

		switch (target.e) {
			case EParent(inner):
				return change(inner, op, value, by, isOld);
			case EIdent(id):
				name = id;
				isBare = isAccess(id);
			case EField(e, f, _):
				owner = owning(startsAtPackage(e) ? expr(e) : bared(e));
				from = e;
				name = f;
				isBare = bare > 0;
			case _:
				return op == null ? assign(target, value) : (value == null ? increment(target, !isOld, by) : evalAssignOp(op, target, value));
		}

		if (isBare)
			bare--;

		var held:Null<Variable> = from == null ? slot(name) : null;
		function reads():Dynamic
			return from != null ? placed(get(owner, name), target, owner) : (held != null ? readLocal(held, name) : resolve(name));

		var before:Dynamic = null;
		if (op != null) {
			before = isBare && bare > 0 ? directly(reads) : reads();
			if (fillsIn(op) && before != null)
				return before;
			if (before is AbstractValue) {
				if (value == null)
					return stepAbstract(target, before, !isOld, by);
				var changed:Dynamic = operateOn(op, target, before, value);
				if (changed != undeclared)
					return changed;
			}
		}

		var given:Dynamic = null;
		if (value != null)
			given = bared(value, op != null && !fillsIn(op) ? null : from != null ? (wantsType(value) ? targetType(owner, name, from) : null) : held?.t);
		if (unwinding)
			return null;

		if (op != null)
			given = value == null ? stepped(before, by, target) : combine(op, before, given, target, value);
		else if (given != null && from != null && !(owner is IScriptedInstance || owner is AbstractValue))
			given = asDeclared(given, fieldType(valueType(from, owner), name), value);

		function writes():Dynamic
			return from != null ? set(owner, name, given) : (held != null ? writeLocal(held, name, given) : setVar(name, given));

		var made:Dynamic = null;
		converting = op == null ? value : null;
		convertingFrom = this;
		if (isBare) {
			bare++;
			made = directly(writes);
		} else
			made = writes();
		converting = null;
		return isOld ? before : made;
	}

	/** @return Whether an operator changes what stands on its left side. */
	static function changes(op:String):Bool {
		return op.length > 1 && StringTools.endsWith(op, '=') && op != '==' && op != '!=' && op != '<=' && op != '>=';
	}

	/** @return Whether a bare name is an access to a field, and not a local, a type or a constructor. */
	function isAccess(id:String):Bool {
		if (id == 'this' || id == 'super' || frameLocals.get(id) != null)
			return false;
		if (frameMembers != null && frameMembers.get(id) != null)
			return true;

		var held:Dynamic = imports.kept(id) ?? variables.kept(id);
		if (held is Reference)
			return switch (cast(held, Reference)) {
				case RProperty(_, _): true;
				case _: false;
			}
		return held == null && !variables.exists(id) && parent != null && parentFields.exists(id);
	}

	/** @return Whether a chain of names begins with a package, which leads to a type before there is a field. */
	function startsAtPackage(e:Expr):Bool {
		return switch (e.e) {
			case EField(owner, _, _): startsAtPackage(owner);
			case EIdent(id): id != 'this' && id != 'super' && slot(id) == null && !isResolvable(id);
			case _: false;
		}
	}

	/** Takes note of where a script is, for an expression that is about to be evaluated. */
	inline function enter(e:Expr):Void {
		if (trackAccess && accessingInterp != this) {
			accessingInterp = this;
			#if hxscript_profile
			interpSwitches++;
			#end
		}
		if (Type.environment != environment)
			Type.environment = environment;

		position = e.pos;

		if (frameLocals == null)
			pushStack(SScript(position.origin));
	}

	/**
	 * Runs an expression nobody asks the value of. Haxe does not make its branches one type then.
	 *
	 * @param e The expression.
	 */
	function line(e:Expr):Void {
		switch (e.e) {
			case EBlock(exprs):
				enter(e);
				evalBlock(exprs, null, true);
			case EIf(econd, e1, e2):
				enter(e);
				if (holds(econd))
					line(e1);
				else if (e2 != null)
					line(e2);
			case ETernary(econd, e1, e2):
				enter(e);
				line(holds(econd) ? e1 : e2);
			case ESwitch(subject, cases, def):
				enter(e);
				evalSwitch(subject, cases, def, null, null, true);
			case ETry(body, n, caught, ecatch, extra):
				enter(e);
				evalTry(body, n, caught, ecatch, extra, null, true);
			case EMeta(meta, args, inner):
				enter(e);
				evalMeta(meta, args, inner, null, true);
			case EParent(inner):
				line(inner);
			case ECall(callee, params):
				enter(e);
				evalCall(callee, params);
			case _:
				expr(e);
		}
	}

	/**
	 * @param v What something gave.
	 * @param from It as it is written.
	 * @return That, or as a number or a truth value where it is declared with nothing but a type parameter that stands for one
	 *         there, or is a part of a structure that is declared as one: 0 or false in the place of null.
	 */
	inline function asParameter(v:Dynamic, from:Expr):Dynamic {
		return (TypeParams.any || Site.parts) && mayStandForMore(v) ? standingFor(v, siteOf(from, from), from, 0) : v;
	}

	/**
	 * @return Whether it is null, a number with a part, a truth value or a list, which are something else where a type parameter
	 *         or a part of a structure stands for a number or a truth value. A whole number is one where a truth value is declared.
	 */
	static inline function mayStandForMore(v:Dynamic):Bool {
		#if hl
		return switch (hl.Type.getDynamic(v).kind) {
			case HF64 | HF32 | HBool | HVoid: true;
			case HI32: Site.truths;
			case HObj: v is hl.types.ArrayDyn;
			case _: false;
		}
		#elseif cpp
		return v == null || switch (untyped v.__GetType()) {
			case 1 | 2 | 5: true;
			case 0xff: Site.truths;
			case _: false;
		}
		#else
		return v == null || Numbers.kind(v) == Numbers.FLOAT || v is Array;
		#end
	}

	/**
	 * @param v Null, a number with a part, a truth value or a list.
	 * @param place Where it is kept what these become.
	 * @param from Something as it is written.
	 * @param out How many steps out of that the expression is that gave it.
	 * @return What it is there, see `Origin.firmRead`.
	 */
	@:noinline function standingFor(v:Dynamic, place:Site, from:Expr, out:Int):Dynamic {
		#if target.static
		if (!place.isRead) {
			var at:Null<Spot> = Config.typedMode ? placeOf(from) : null;
			if (at != null) {
				at = at.out(out);
				var by:Origin = telling(at);
				place.gives = by.firmRead(at);
				if (place.gives == null) {
					place.gives = by.firmList(at);
					place.isListed = place.gives != null;
				}
			}
			place.isRead = true;
		}
		if (place.gives == null)
			return v;
		if (place.isListed) {
			if (v is Array)
				Gaps.close(v, emptyOf(place.gives), isIntType(place.gives));
			return v;
		}
		return v == null ? emptyOf(place.gives) : asBasic(v, place.gives);
		#else
		return v;
		#end
	}

	/** @return A number or a truth value as the number or the truth value of a type, and anything else as it is. */
	function asBasic(v:Dynamic, t:CType):Dynamic {
		return !Numbers.isConvertible(v) || isHeldBy(v, t) || !isBasic(t) && !isBasic(behind(t)) ? v : releasedAs(v, t);
	}

	/**
	 * Evaluates one expression, and whatever it contains.
	 *
	 * The centre of the interpreter: every form the language has is a case here, and everything else
	 * in this class is reached through it. Hot enough that the shape of the switch and the order of
	 * its cases are load-bearing rather than stylistic.
	 *
	 * @param e The expression, or null for an absent one.
	 * @param t The type the result is expected to take, when the caller knows it; used to pick a
	 *        concrete map for an empty literal, and to box a value into an abstract.
	 * @return The value it evaluates to.
	 */
	public function expr(e:Expr, ?t:CType):Dynamic {
		enter(e);
		switch (e.e) {
			case EDecl(decl):
				startDecl(decl);
			case EUsing(path):
				usingType(path);
			case EImport(path, mode):
				importPath(path, mode);
			case EConst(c):
				switch (c) {
					case CInt(v): return v;
					case CFloat(f): return f;
					case CString(s): return s;
					case CReg(p, m): return new EReg(p, m);
				}
			case EIdent(id):
				var l:Variable = slot(id);
				if (l == null)
					return evalGlobal(e, id, t);
				if (ownerClass != null && ownerClass.receivers != null && isOwnMember(id))
					return ownFunction(id);
				return asParameter(readLocal(l, id), e);
			case EVar(n, t, init, get, set, isFinal, isStatic):
				declareVar(e, n, t, init, get, set, isFinal, isStatic);
			case EParent(inner):
				return expr(inner, t);
			case EBlock(exprs):
				return evalBlock(exprs, t, false);
			case EField(owner, f, m):
				return asParameter(standing(resolveField(owner, f, m)), e);
			case EBinop(op, e1, e2):
				return binop(op, e1, e2, t);
			case EUnop(op, prefix, operand):
				return evalUnop(op, prefix, operand);
			case ECall(callee, params):
				return asParameter(evalCall(callee, params, t), e);
			case EIf(econd, e1, e2):
				if (holds(econd))
					return branchAs(expr(e1, t), t, e1);
				return e2 == null ? null : branchAs(expr(e2, t), t, e2);
			case EWhile(econd, body):
				whileLoop(econd, body);
			case EDoWhile(econd, body):
				doWhileLoop(econd, body);
			case EFor(v, it, body):
				forLoop(v, it, body);
			case EForGen(it, body):
				forGen(it, body);
			case EBreak:
				breaking = true;
			case EContinue:
				continuing = true;
			case EReturn(value):
				evalReturn(value);
			case EFunction(params, fexpr, name, ret, id):
				return t == null ? buildFunction(name, params, fexpr, ret, id #if target.static, blanksOver(e, params) #end) : functionFor(e, meantFor(e, t));
			case EArrayDecl(arr):
				return evalArrayDecl(arr, t == null ? null : meantFor(e, t));
			case EArray(owner, index):
				return evalIndex(owner, index);
			case ENew(cl, params):
				return evalNew(e, cl, params, t);
			case EThrow(value):
				throw expr(value);
			case ETry(body, n, caught, ecatch, extra):
				return evalTry(body, n, caught, ecatch, extra, t);
			case EObject(fl):
				return evalObject(fl, t == null ? null : meantFor(e, t));
			case ETernary(econd, e1, e2):
				var way:Expr = holds(econd) ? e1 : e2;
				return branchAs(expr(way, t), t, way);
			case ESwitch(subject, cases, def):
				return evalSwitch(subject, cases, def, t);
			case EMeta(meta, args, inner):
				return evalMeta(meta, args, inner, t);
			case ECast(value, to):
				if (to == null)
					return expr(value, t != null && ScriptedAbstract.converting && ExprTools.isChoice(value) && isAbstractType(t) ? null : t);
				return tryCast(expr(value, to), to);
			case ECheckType(value, to):
				return evalCheck(value, to);
		}

		return null;
	}

	/**
	 * @param e A bare name that is no local variable.
	 * @param id The name.
	 * @param t The type expected of it, or null.
	 * @return What it stands for.
	 */
	@:noinline function evalGlobal(e:Expr, id:String, t:Null<CType>):Dynamic {
		var found:Dynamic = standing((t == null ? constructorAt(e, id) : constructorIn(t, id)) ?? resolve(id));
		if (Reflect.isFunction(found) && ArgumentTools.gathers(nameOf(id)))
			switch (imported(id)) {
				case RProperty(holder, f): found = ArgumentTools.asValue(holder, f, found);
				case _:
			}
		if (!Shapes.any || found == null || found is AbstractValue)
			return asParameter(found, e);

		if (Reflect.isFunction(found))
			noteFunction(found, openValue(e));
		else if (hosted != null && hosted.exists(id)) {
			var held:Null<CType> = inheritedType(id);
			if (held != null && writtenIn.isAbstractType(held))
				return writtenIn.asKept(found, held);
		}
		return asParameter(found, e);
	}

	/**
	 * @param exprs The expressions of a block.
	 * @param t The type expected of the last one, or null.
	 * @param isLine Whether nobody asks for what that one gives, see `line`.
	 * @return What it gave.
	 */
	@:noinline function evalBlock(exprs:Array<Expr>, t:Null<CType>, isLine:Bool):Dynamic {
		var old:Int = declaredNames.length;
		var last:Int = exprs.length - 1;
		var v:Dynamic = null;
		for (i in 0...exprs.length) {
			if (isLine || i < last)
				line(exprs[i]);
			else
				v = branchAs(expr(exprs[i], t), t, exprs[i]);
			if (unwinding)
				break;
		}
		if (Shapes.any && v != null && !unwinding)
			leaving(v, exprs[last]);
		restore(old);
		return v;
	}

	/** @return The type a `return` in front of this one gives the function, where that is of an abstract or holds such values and no type is written, or null. */
	function answerTold(value:Expr):Null<CType> {
		var place:Site = siteOf(value, value);
		if (!place.isPut)
			putInPlace(place, value);
		return place.putAs != null && (isAbstractType(place.putAs) || holdsAbstracts(place.putAs)) ? place.putAs : null;
	}

	/** Leaves the running function with a value, or with none when nothing is written behind `return`. */
	@:noinline function evalReturn(value:Null<Expr>):Void {
		var answer:Dynamic = value == null ? null : converted(value, returns ?? (ScriptedAbstract.converting ? answerTold(value) : null));
		if (value != null && !unwinding && (answer == null || (returns == null || returns.match(CTNamed(LEAVES, _))) && isChanging(answer, value)))
			answer = firmed(answer, value);
		if (!unwinding) {
			if (Shapes.any && value != null) {
				var said:Null<CType> = returns == null || returns.match(CTNamed(LEAVES, _)) ? null : returns;
				answer == null ? leavingEmpty(value, said) : leaving(answer, value, said);
			}
			returnValue = answer;
			returning = true;
		}
	}

	/**
	 * Makes an object. Apart from `expr`, which runs once more for every level of a script and so has to stay small.
	 *
	 * @param e The expression.
	 * @param cl The name of the class.
	 * @param params The arguments as written.
	 * @param t The type expected of it, or null.
	 * @return The object.
	 */
	@:noinline function evalNew(e:Expr, cl:String, params:Array<Expr>, t:Null<CType>):Dynamic {
		told = null;
		var args:Array<Dynamic> = evalArguments(params, e, null, t);
		if (unwinding)
			return null;
		var learned:Null<Told> = told;
		if (args.length == 1 && StringTools.endsWith(cl, 'Vector'))
			args = args.concat(t == null ? blankByUse(e, cl, params[0]) : blankOf(t));
		var hosted:Null<CType> = Shapes.any && t == null && args.length > 0 ? givenHosted(cl, args) : null;
		var made:Dynamic = cnew(cl, args, t);
		if (learned != null && learned.asked != null)
			hear(learned);
		if (learned != null && made is ScriptedAbstractValue)
			(cast made : ScriptedAbstractValue).give([
				for (name in (cast made : ScriptedAbstractValue).owner.params()) learned.given[learned.names.indexOf(name)] ?? CTPath(['Dynamic'], null)
			]);
		#if (hxscript_cppia || hxscript_hl)
		else if (learned != null && !(made is IScriptedInstance))
			noteMade(e, made, learned, t);
		#end
		if (hosted != null)
			Shapes.note(made, hosted);
		if (Shapes.any && t == null && made is IScriptedInstance)
			leaveOpen(e, cast made);
		#if target.static
		if (TypeParams.any && made is IScriptedInstance)
			keepPlace(e, @:privateAccess (cast made : IScriptedInstance).__interp);
		#end
		return made;
	}

	/** Notes where an object of a class with type parameters is made, which tells what is given for them where nothing else does. */
	function keepPlace(e:Expr, of:Null<Interp>):Void {
		if (of == null || of.ownerClass == null || !of.ownerClass.hasParams())
			return;
		of.builtAt = e;
		of.builtBy = (viewed ?? ownerClass)?.interp ?? this;
	}

	/** @return The names of the type parameters of a class of a script. */
	static inline function typeParams(of:ScriptedClass):Array<String> {
		return @:privateAccess of.decl.params;
	}

	/** Leaves open what is given for the type parameters of a new object when nothing tells, which its first use does. */
	function leaveOpen(e:Expr, made:IScriptedInstance):Void {
		var of:Dynamic = declaring(made);
		var own:Null<Interp> = @:privateAccess made.__interp;
		var told:Null<Array<CType>> = own?.typeArgs;
		if (own == null || told != null && !told.contains(null) || !(of is ScriptedClass) || !(cast of : ScriptedClass).hasParams())
			return;
		var names:Array<String> = typeParams(cast of);
		switch (openAt(e, () -> CTPath(['Dynamic', ''], [for (_ in names) Shapes.unknown()]))) {
			case CTPath(_, params): own.typeArgs = told == null ? params : [for (i => one in told) one ?? params[i]];
			case _:
		}
	}

	/**
	 * @param value An expression.
	 * @param to The type written behind it.
	 * @return Its value as that type.
	 */
	@:noinline function evalCheck(value:Expr, to:CType):Dynamic {
		if (!ExprTools.isNewOf(value, to))
			return converted(value, to);
		var made:Dynamic = expr(value, to);
		if (made is ScriptedAbstractValue)
			switch (absolute(to)) {
				case CTPath(_, params): (cast made : ScriptedAbstractValue).give(params, true);
				case _:
			}
		else if (ScriptedAbstract.converting && !(made is IScriptedInstance) || holdsAbstracts(to))
			Shapes.note(made, absolute(to));
		return made;
	}

	/** @return The type of an object of the host with what the values of abstracts its constructor is given tell of its type parameters, or null. */
	function givenHosted(cl:String, args:Array<Dynamic>):Null<CType> {
		if (!Lambda.exists(args, arg -> arg is AbstractValue || Shapes.of(arg) != null))
			return null;

		var type:Dynamic = typeNamed(cl);
		if (!(type is Class))
			return null;

		var path:String = HaxeType.getClassName(type);
		var names:Array<String> = Members.params(path);
		var given:Null<Array<Null<CType>>> = names.length == 0 ? null : switch (Members.member(path, 'new', false)) {
			case t = CTFun(takes, _): TypeParams.toldBy(names, [for (i in 0...takes.length) takenAt(t, i)], args);
			case _: null;
		}
		return given == null ? null : CTPath(path.split('.'), [for (one in given) one ?? CTPath(['Dynamic'], null)]);
	}

	#if (hxscript_cppia || hxscript_hl)
	/**
	 * Notes what is given for the type parameters of a compiled class whose objects do not keep that themselves. What
	 * nothing tells is left open.
	 *
	 * @param e What makes the object, as it is written.
	 * @param made The object.
	 * @param learned What the arguments of the constructor told.
	 * @param t The type expected of it, or null.
	 */
	function noteMade(e:Expr, made:Dynamic, learned:Told, t:Null<CType>):Void {
		var of:Dynamic = declaring(made);
		var names:Null<Array<String>> = of is ScriptedClass ? @:privateAccess (cast of : ScriptedClass).decl.params : null;
		if (names == null || names.length == 0)
			return;

		var given:Array<Null<CType>> = [for (name in names) learned.names.contains(name) ? learned.given[learned.names.indexOf(name)] : null];
		if (!Lambda.exists(given, one -> one != null))
			return;

		var rest:Null<Array<CType>> = null;
		if (t != null)
			rest = classGiven(t, of);
		else if (given.contains(null))
			switch (openAt(e, () -> CTPath(['Dynamic', ''], [for (_ in names) Shapes.unknown()]))) {
				case CTPath(_, params): rest = params;
				case _:
			}
		Shapes.note(made, CTPath((cast of : ScriptedClass).path.split('.'), [for (i => one in given) one ?? (rest == null ? CTPath(['Dynamic'], null) : rest[i])]));
	}
	#end

	/** @return A value as it is handed on, which for a type of a script is what was compiled from it. */
	inline function standing(v:Dynamic):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		return environment != null && environment.substituting && v is IScriptedType ? Type.inForce(v, environment) : v;
		#else
		return v;
		#end
	}

	/** @return What stands in front of a dot, which is what the script declares where the host's type for that is there. */
	inline function owning(v:Dynamic):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		if (environment != null && environment.substituting && (v is Class || v is Enum))
			return environment.declared(v);
		#end
		return Lending.back(v);
	}

	/**
	 * @param id A method of the abstract whose code runs.
	 * @return It as a function on the value that code runs on.
	 */
	function ownFunction(id:String):Dynamic {
		var self:Dynamic = itself();
		var fun:Dynamic = slot(id).r;
		return closure((args, isCalled) -> handOn(null, fun, [self].concat(args), isCalled));
	}

	/**
	 * What a bare name is in the type expected where it stands. Haxe looks there before it looks at what is imported.
	 *
	 * @param t The type.
	 * @param id The name.
	 * @return The constructor of the enum, or the constant of the enum abstract, or null when it has none of that name.
	 */
	function constructorIn(t:CType, id:String):Dynamic {
		switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner):
				return constructorIn(inner, id);

			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Array'] | ['Map'] | ['Void'] | ['Any'], _):
				return null;

			case CTPath(path, _):
				var named:Dynamic = typeNamed(path.length == 1 ? path[0] : path.join('.'));
				if (named == null)
					return null;

				if (named is ScriptedEnum) {
					var at:Int = (cast named : ScriptedEnum).constructNames().indexOf(id);
					return at < 0 ? null : resolveEnumValue(named, at);
				}

				if (named is ScriptedAbstract) {
					var kind:ScriptedAbstract = cast named;
					if (canDefer && !kind.initialized)
						ready(kind, id);
					return kind.constructorFor(id);
				}

				if (TypeTools.isEnumType(named)) {
					var at:Int = Type.getEnumConstructs(named).indexOf(id);
					return at < 0 ? null : resolveEnumValue(named, at);
				}

				return null;

			case _:
				return null;
		}
	}

	/** @return The same for a name nothing else is called by, where only what is written around it tells which type is expected there. */
	function constructorAt(e:Expr, id:String):Dynamic {
		if (!id.isTypeIdentifier() || isResolvable(id))
			return null;

		var t:Null<CType> = switch (typeTold(e)) {
			case CTFun(_, gives): gives;
			case one: one;
		}
		return t == null ? null : constructorIn(t, id);
	}

	/** @return The same for a new vector that does not say what it will hold, which its first use tells. */
	function blankByUse(e:Expr, path:String, length:Expr):Array<Dynamic> {
		#if target.static
		if (typeNamed(path) == hxscript.lib.stdlib.Abstracts.resolve('haxe.ds.Vector')) {
			var blank:Dynamic = Gaps.blank(gapOf(e, length, [], false), [], 0, null);
			if (blank != null)
				return [blank];
		}
		#end
		return [];
	}

	/** @return What the elements of a new vector of a type are, in a list, or an empty one when that is null. */
	function blankOf(t:CType):Array<Dynamic> {
		return #if !target.static [] #else switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): blankOf(inner);
			case CTPath(path, [element]) if (typeNamed(path.join('.')) == hxscript.lib.stdlib.Abstracts.resolve('haxe.ds.Vector')):
				var blank:Dynamic = emptyOf(element);
				blank == null ? [] : [blank];
			case _: [];
		} #end;
	}

	/**
	 * @return Whether what an expression means may depend on the type expected of it: a bare name, a structure, a list, a
	 *         function that leaves its types out, or one of these in a place that hands on its value. Any such place once
	 *         an abstract converts, as it does that by the type of the branch the value comes from.
	 */
	function wantsType(e:Null<Expr>):Bool {
		return e != null && switch (e.e) {
			case EIdent('null' | 'true' | 'false'): false;
			case EIdent(id) | ECall({e: EIdent(id)}, _): slot(id) == null;
			case EObject(_) | EArrayDecl(_) | EFunction(_, _, null, _, _): true;
			case EParent(inner) | EMeta(_, _, inner) | ECast(inner, null): wantsType(inner);
			case ETernary(_, a, b) | EIf(_, a, b) | EBinop('??', a, b): ScriptedAbstract.converting || wantsType(a) || wantsType(b);
			case EBinop(_, _, _): ScriptedAbstract.converting && ExprTools.isChoice(e);
			case EBlock(list): list.length > 0 && wantsType(list[list.length - 1]);
			case ESwitch(_, cases, other): ScriptedAbstract.converting || wantsType(other) || Lambda.exists(cases, one -> wantsType(one.expr));
			case ETry(body, _, _, handler, more): ScriptedAbstract.converting || wantsType(body) || wantsType(handler) || (more != null && Lambda.exists(more, one -> wantsType(one.expr)));
			case _: false;
		}
	}

	/** @return Whether Haxe wants of both sides of an operator what is wanted of the whole: that is an abstract with just one function for it. */
	function isPromoted(op:String, t:CType):Bool {
		var of:Null<ScriptedAbstract> = abstractNamed(t);
		return of != null && (of.operators.get(op)?.length ?? 0) + (of.operators.get('$op=')?.length ?? 0) == 1;
	}

	/** @return What Haxe wants on the right side of a comparison, where that is a choice: the abstract that the left side is of, or null. */
	function wantedBeside(a:Dynamic, e1:Expr, e2:Expr):Null<CType> {
		if (!ScriptedAbstract.converting || a != null && !(a is AbstractValue) || !ExprTools.isChoice(e2))
			return null;
		if (a != null)
			return Shapes.ofBox(a);
		var t:Null<CType> = absentOf(e1) == null ? null : absentType(e1);
		return t == null ? null : writtenIn.absolute(t);
	}

	/**
	 * @param o An object.
	 * @param f A variable of it.
	 * @param owner The object as it is written.
	 * @return The type a script declares it with, by its full path, or null.
	 */
	function targetType(o:Dynamic, f:String, ?owner:Expr):Null<CType> {
		#if (hxscript_cppia || hxscript_hl)
		var source:Null<ScriptedClass> = sourceOf(staticHost(o));
		if (source != null)
			return source.border.typeOf(f);
		#end
		if (o is ScriptedAbstractValue && !isHanded(o, f))
			return settled((cast o : ScriptedAbstractValue).owner.writtenType(f));

		writtenIn = this;
		var t:Null<CType> = o is IScriptedInstance || o is ScriptedClass ? memberType(o, f) : Shapes.any && owner != null ? fieldType(valueType(owner, o), f) : null;
		return t == null ? settled(Members.on(o, f)) : writtenIn == this ? t : writtenIn.absolute(t);
	}

	/**
	 * @param e A condition.
	 * @return Whether it holds.
	 */
	#if hl @:noinline #else inline #end function holds(e:Expr):Bool {
		var v:Dynamic = expr(e);
		if (v == null && ScriptedAbstract.converting)
			v = reboxed(e);
		return v == true || v != null && v != false && isMet(v, e);
	}

	/**
	 * @param v What a condition gives, neither a `Bool` nor null.
	 * @param e The condition.
	 * @return Whether it holds all the same: a number does unless nothing stands in front of its point. A value of an
	 *         abstract is read as the `Bool` it converts to, and out of `Dynamic` as what lies underneath.
	 */
	@:noinline function isMet(v:Dynamic, e:Expr):Bool {
		return Numbers.holds(v is AbstractValue ? (isReleased(e) ? null : AbstractTools.openTo(v, 'Bool')) ?? AbstractTools.underlying(v) : v);
	}

	/**
	 * Declares a local variable.
	 *
	 * @param e The declaration.
	 * @param n Its name.
	 * @param t Its type, if written.
	 * @param init Its first value, if any.
	 * @param get Its getter, for a local property.
	 * @param set Its setter, for one.
	 * @param isFinal Whether it is `final`.
	 * @param isStatic Whether every run of the declaration shares it.
	 */
	@:noinline function declareVar(e:Expr, n:String, t:Null<CType>, init:Null<Expr>, get:Null<String>, set:Null<String>,
			isFinal:Null<Bool>, isStatic:Null<Bool>):Void {
		if (isStatic) {
			declare(n, staticLocal(e, init, t));
			return;
		}

		var v:Dynamic = init == null ? null : expr(init, t);
		if (unwinding)
			return;

		converting = init;
		convertingFrom = this;
		var l:Variable = t == null && init != null ? functionOf(v, init) ?? bindDeclared(v, t) : bindDeclared(v, t);
		converting = null;
		if (init != null) {
			if (t == null)
				noteFirst(l, v, init);
			else if (Shapes.waits)
				tellPlace(init, v, () -> absolute(t));
		} else if (t == null)
			noteLater(l, e);

		if (get != null) {
			l.get = get;
			noteAccessor(get);
		}
		if (set != null) {
			l.set = set;
			noteAccessor(set);
		}
		if (isFinal)
			l.isFinal = isFinal;

		declare(n, l);
	}

	/**
	 * @param v What a variable starts with.
	 * @param init That as written.
	 * @return The variable, which tells what the function in it takes, or null when it is none or nothing here says.
	 */
	function functionOf(v:Dynamic, init:Expr):Null<LocalFunction> {
		switch (init.e) {
			case EFunction(params, body, _, ret, _):
				var made:LocalFunction = new LocalFunction(v, params.length, at -> parameterAt(params, at), ret);
				made.args = params;
				made.body = body;
				return made;

			case EField(owner, f, _) if (Reflect.isFunction(v)):
				var holder:Dynamic = holderOf(owner, f);
				if (holder == null && Shapes.any)
					switch (declaredType(owner)) {
						case CTPath(path, _): holder = writtenIn.typeNamed(path.join('.'));
						case _:
					}
				if (!(holder is ScriptedClass))
					return null;

				var from:ScriptedClass = cast holder;
				return from.isGeneric ? {
					var takes:Array<Null<CType>> = [];
					var count:Int = from.takes(f);
					for (at in 0...count) {
						writtenIn = this;
						takes.push(through(owner, from.argumentType(f, at), f, from));
					}
					var gives:Null<CType> = resultOf(from, f);
					if (gives != null)
						gives = writtenIn.absolute(through(owner, gives, f, from));
					new LocalFunction(v, count, at -> takes[at], TypeParams.mentions(gives) ? null : gives);
				} : new LocalFunction(v, from.takes(f), at -> from.argumentType(f, at));

			case _:
				return null;
		}
	}

	/**
	 * Evaluates a unary operator.
	 *
	 * @param op Its token.
	 * @param prefix Whether it stands in front of its operand.
	 * @param e The operand.
	 * @return The result.
	 */
	@:noinline function evalUnop(op:String, prefix:Bool, e:Expr):Dynamic {
		switch (op) {
			case "!":
				var v:Dynamic = orAbsent(expr(e), e);
				return v is AbstractValue && !isReleased(e) ? abstractUnop("u!", v) : v != true && (v == null || v == false || !isMet(v, e));
			case "-":
				var v:Dynamic = orAbsent(expr(e), e);
				switch (Numbers.kind(v)) {
					case Numbers.INT:
						var n:Int = v;
						if ((Numbers.isUnsure(n) || n == -n) && isFloat(e, false) || n == -n && goesPast(e))
							return negated(n, e);
						return -n;
					case Numbers.FLOAT:
						return negated(v, e);
					case _:
						if (v is AbstractValue)
							return abstractUnop("u-", v);
						#if target.static
						if (v == null)
							return isFloat(e, false) || goesPast(e) ? (Numbers.turned(null) : Dynamic) : (0 : Dynamic);
						#end
						return -(v : Float);
				}
			case "++":
				return increment(e, prefix, 1);
			case "--":
				return increment(e, prefix, -1);
			case "~":
				var v:Dynamic = orAbsent(expr(e), e);
				return (v is AbstractValue) ? abstractUnop("u~", v) : ~Numbers.toBits(v);
			default:
				return error(EInvalidOp(op));
		}
	}

	/**
	 * Evaluates a call. Its target comes first, then the arguments, as Haxe evaluates them.
	 *
	 * @param callee What is called.
	 * @param params The arguments as written.
	 * @return What it answered.
	 */
	@:noinline function evalCall(callee:Expr, params:Array<Expr>, ?t:CType):Dynamic {
		switch (ExprTools.expr(callee)) {
			case EField(owner, f, m):
				return callMember(owner, f, m, callee, params, t);
			case EIdent(id):
				return isOwnMember(id) ? callOnValue(id, params, callee.pos) : callNamed(id, callee, params, t);
			default:
				return callValue(callee, params);
		}
	}

	/**
	 * @param id A method of the abstract whose code runs.
	 * @param params The arguments as written.
	 * @param at Where the call stands.
	 * @return What it answered for the value that code runs on.
	 */
	@:noinline function callOnValue(id:String, params:Array<Expr>, at:Position):Dynamic {
		var args:Array<Dynamic> = evalArguments(params);
		writeBehind(args.length);
		position = at;
		return callOwn(id, [itself()].concat(args));
	}

	/**
	 * @param owner What stands in front of the dot.
	 * @param f The name behind it.
	 * @param m Whether the dot is `?.`.
	 * @param callee The two together.
	 * @param params The arguments as written.
	 * @param t The type expected of the answer, or null.
	 * @return What the function answered.
	 */
	@:noinline function callMember(owner:Expr, f:String, m:Null<Bool>, callee:Expr, params:Array<Expr>, t:Null<CType>):Dynamic {
		var at:Position = callee.pos;
		var obj:Dynamic = owning((besideType ? typeBefore(owner, f) : null) ?? expr(owner));
		if (m)
			cut = obj == null;
		else if (obj == null && cut && isSafe(owner))
			return null;
		else if (obj == null)
			obj = reboxed(owner);

		if (obj == null) {
			if (m)
				return null;

			var alone:Dynamic = aloneIn(owner, f, f);
			if (alone != null) {
				told = null;
				var args:Array<Dynamic> = evalArguments(params, callee, null, t);
				if (unwinding)
					return null;
				position = at;
				var learned:Null<Told> = told;
				var answered:Dynamic = callAlone(alone, args);
				return TypeParams.any || Shapes.any ? asTold(answered, resultType(callee), learned) : answered;
			}

			var holders:Null<Array<Dynamic>> = extensionsOf(null, f, owner);
			if (holders != null)
				return callExtension(holders, null, f, evalArguments(params, callee));

			position = at;
			error(ENullAccess(f));
		}

		if (CaughtVariable.answers(f))
			obj = raisedAround(owner, obj, f);

		if (f == 'match' && params.length == 1) {
			var inside:Dynamic = (obj is ScriptedAbstractValue && !(cast obj : ScriptedAbstractValue).owner.hasField(f)) ? obj.__a : obj;
			if (constructorOf(inside) != null) {
				var mark:Int = declaredNames.length;
				var matched:Bool = matches(params[0], inside, Shapes.any ? inFull(owner, inside) : null);
				restore(mark);
				return matched;
			}
		}

		if (f == 'bind' && Reflect.isFunction(obj))
			return bindArguments(obj, params, owner);

		if (canDefer && obj is IScriptedType && !(cast obj : IScriptedType).initialized)
			ready(obj, f);

		if (ScriptedTypedef.isBringing) {
			var brought:Null<Array<Dynamic>> = broughtAlong(owner, obj, f);
			if (brought != null)
				return callExtension(brought, obj, f, evalArguments(params, callee, obj, t));
		}

		var from:Null<{index:Expr, owner:Dynamic, key:Dynamic}> = elementOf;
		told = null;
		var args:Array<Dynamic> = evalArguments(params, callee, obj, t);
		if (unwinding)
			return null;
		position = at;
		var learned:Null<Told> = told;

		if (f == 'string' && args.length == 1 && obj == Std)
			args[0] = args[0] is AbstractValue ? asKnown(args[0], params[0]) : args[0] ?? asAnything(params[0]);

		if (obj is Array || obj is IMap || obj is List)
			return asGiven(ofElements(owner, obj, f, args), callee, obj, learned);
		var at:Null<Int> = obj is AbstractValue || obj is haxe.ds.GenericStack ? taken.get(f) : null;
		if (at != null && at < params.length && (args[at] == null || obj is haxe.ds.GenericStack && isChanging(args[at], params[at])))
			args[at] = firmed(args[at], params[at]);

		#if (hxscript_cppia || hxscript_hl)
		if (Shapes.any && environment != null && environment.substituting && AbstractTools.isStructure(obj)) {
			var kind:Null<CType> = fieldType(valueType(owner, obj), f);
			if (kind != null) {
				var held:Dynamic = asRead(get(obj, f), kind);
				if (Reflect.isFunction(held))
					return call(obj, held, args);
			}
		}
		#end

		if (obj is ScriptedAbstractValue) {
			reassigned = null;
			var result:Dynamic = fcall(obj, f, args, owner);
			if (reassigned != null) {
				elementOf = from;
				keepReassigned(owner, obj);
			}
			return isLent(obj, f) ? asGiven(result, callee, obj, learned) : result;
		}

		var answered:Dynamic = fcall(obj, f, args, owner);
		return TypeParams.any || Shapes.any ? asGiven(answered, callee, obj, learned) : answered;
	}

	/**
	 * @param id A bare name.
	 * @param callee It as an expression.
	 * @param params The arguments as written.
	 * @param t The type expected of the answer, or null.
	 * @return What the function of that name answered.
	 */
	@:noinline function callNamed(id:String, callee:Expr, params:Array<Expr>, t:Null<CType>):Dynamic {
		var at:Position = callee.pos;
		var fun:Dynamic = (t == null || slot(id) != null) ? null : constructorIn(t, id);
		fun ??= slot(id) == null ? standing(constructorAt(callee, id) ?? resolve(id)) : expr(callee);
		told = null;
		var args:Array<Dynamic> = evalArguments(params, callee, null, t);
		if (unwinding)
			return null;
		position = at;
		var learned:Null<Told> = told;

		if (fun == null) {
			var receiver:Dynamic = memberReceiver(id);
			var shim = resolveCallShim(receiver, id);
			if (shim != null)
				return shim(receiver, unboxed(args));
		} else if (Reflect.isFunction(fun) && (ArgumentTools.isLoose(fun, id, args) || ArgumentTools.gathers(nameOf(id)))) {
			args = completed(id, args);
		}

		#if (js || neko)
		/**
		 * A method read off an object by reflection is not bound to it on these targets, so
		 * calling one with no receiver ran it with `this` null: a bare `greet()` in a script
		 * bound to an object, or `addEventListener(...)` inside a scripted subclass, ended in
		 * a null access. The member's own object is passed instead, as `obj.f()` passes it.
		 *
		 * A scripted subclass also holds its base's methods as locals, read off the instance
		 * as it was built, so a name that is no member mirror is called on `this`. A script's
		 * own functions are closures and ignore the receiver either way.
		 */
		if (Reflect.isFunction(fun))
			return call(memberReceiver(id) ?? variables.get('this'), fun, args);
		#end

		if (Shapes.any && slot(id) != null)
			switch (Shapes.typeOf(slot(id))) {
				case CTFun(takes, ret):
					var held:Dynamic = null;
					if (TypeParams.any && Lambda.exists(takes, TypeParams.mentions))
						held = askAsIs(fun, unboxed(args));
					else if (TypeParams.mentions(ret))
						held = askAll(null, fun, unboxed(args));
					else
						held = call(null, fun, args);
					writtenIn = this;
					return asTold(held, ret, learned);
				case _:
			}

		var answered:Dynamic = call(null, fun, args);
		if (!TypeParams.any && !Shapes.any)
			return answered;
		return asGiven(answered, callee, switch (slot(id) == null ? imported(id) : null) {
			case RProperty(holder, _): holder;
			case _: viewed ?? ownerClass;
		}, learned);
	}

	/**
	 * @param callee An expression that gives a function.
	 * @param params The arguments as written.
	 * @return What the function answered.
	 */
	@:noinline function callValue(callee:Expr, params:Array<Expr>):Dynamic {
		var at:Position = callee.pos;
		var fun:Dynamic = expr(callee);
		var kind:Null<CType> = Shapes.any ? inFull(callee, fun) : null;
		if (kind == null || !kind.match(CTFun(_, _)) || !holdsAbstracts(kind)) {
			var args:Array<Dynamic> = evalArguments(params, callee);
			position = at;
			return call(null, fun, args);
		}

		told = null;
		var args:Array<Dynamic> = openArguments(params, callee, at -> takenAt(kind, at));
		if (unwinding)
			return null;
		position = at;
		var learned:Null<Told> = told;
		var answered:Dynamic = call(null, fun, args);
		writtenIn = this;
		return asTold(answered, switch (kind) {
			case CTFun(_, ret): ret;
			case _: null;
		}, learned);
	}

	/**
	 * @param e An expression.
	 * @param v What it gave.
	 * @param f The name of a function.
	 * @return Those of the types that the typedef it is declared as brings along with `@:using` which have such a function, or
	 *         null when there is none, or the value has one of its own.
	 */
	function broughtAlong(e:Expr, v:Dynamic, f:String):Null<Array<Dynamic>> {
		var alias:Null<ScriptedTypedef> = switch (declaredType(e)) {
			case CTPath(path, _): (writtenIn ?? this).typedefNamed(path.join('.'));
			case _: null;
		};
		writtenIn = this;
		var bound:Null<Array<Dynamic>> = alias?.extensions(environment);
		if (bound == null)
			return null;

		var holders:Array<Dynamic> = [for (t in bound) if (Reflect.isFunction(get(t, f, true))) t];
		return holders.length == 0 || Reflect.isFunction(get(v, f, true)) ? null : holders;
	}

	/** What the arguments of the call being made told about the type parameters of what is called, or null. */
	var told:Null<Told> = null;

	/**
	 * @param v What a function answered.
	 * @param callee The function as written.
	 * @param o What it was called on.
	 * @param learned What its arguments told about its type parameters, or null.
	 * @return That in its box, when a type parameter stands for what the function answers and an abstract is given for it.
	 */
	function asGiven(v:Dynamic, callee:Expr, o:Dynamic, learned:Null<Told>):Dynamic {
		if (v == null || o == null || v is AbstractValue && !(v is ScriptedAbstractValue && (cast v : ScriptedAbstractValue).owner.params().length > 0))
			return v;

		var isKnown:Bool = switch (ExprTools.expr(callee)) {
			case EField(_, f) if (isHanded(o, f)): Shapes.any;
			case kind:
				var of:Dynamic = declaring(o);
				!(of is ScriptedClass) ? Shapes.any : isGeneric(callee, o, null) || Shapes.any && switch (kind) {
					case EField(_, name) | EIdent(name): isFromHost(cast of, name);
					case _: false;
				}
		}
		if (!isKnown)
			return v;

		return asTold(v, resultType(callee, o), learned);
	}

	/** @return Whether a member of a class of a script is one of the class of the host it extends, whose answers are in no box. */
	static function isFromHost(type:ScriptedClass, name:String):Bool {
		var above:Dynamic = type;
		while (above is ScriptedClass && !(cast above : ScriptedClass).declares(name))
			above = (cast above : ScriptedClass).extending;
		return above is Class;
	}

	/**
	 * @param v What a function answered.
	 * @param t The type it is declared to answer, as `writtenIn` reads it, or null.
	 * @param learned What the arguments told about the type parameters in that, or null.
	 * @return It as a script has it, see `asRead`.
	 */
	function asTold(v:Dynamic, t:Null<CType>, learned:Null<Told>):Dynamic {
		if (t == null || v == null || !(v is AbstractValue || TypeParams.mentions(t)))
			return asRead(v, t);
		if (learned != null && learned.asked != null)
			hear(learned);

		var full:CType = writtenIn.absolute(t);
		if (learned != null)
			full = TypeParams.filled(full, learned.names, learned.given);
		if (TypeParams.mentions(full))
			full = TypeParams.completed(full, insideOf(v));
		writtenIn = this;
		if (!(v is AbstractValue))
			return asRead(v, settled(full));

		switch (full) {
			case CTPath(_, params) if (v is ScriptedAbstractValue):
				(cast v : ScriptedAbstractValue).give(params);
			case _:
		}
		return v;
	}

	/**
	 * @param f A function that whoever is no script called.
	 * @param v What it answers.
	 * @return That without a box, around it or inside. What it was of is noted for the script that handed the function over.
	 */
	static function giving(f:Dynamic, v:Dynamic):Dynamic {
		if (v == null || !Shapes.any)
			return AbstractTools.opened(v);

		var t:Null<CType> = v is AbstractValue ? Shapes.ofBox(v) : isHolding(v) ? insideOf(v) : null;
		if (t != null)
			Shapes.gave(f, t);
		return AbstractTools.opened(v);
	}

	/**
	 * Has it noted from now on what a function gives that is an argument of a call.
	 *
	 * @param learned What the arguments of that tell about type parameters, which is added to.
	 * @param t The type the argument is declared with, with full paths.
	 * @param v Its value.
	 */
	static function listen(learned:Told, t:CType, v:Dynamic):Void {
		switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner):
				listen(learned, inner, v);
			case CTFun(_, ret) if (v != null && TypeParams.mentions(ret) && Reflect.isFunction(v)):
				Shapes.forget(v);
				if (learned.asked == null)
					learned.asked = [];
				learned.asked.push({f: v, gives: ret});
			case _:
		}
	}

	/** Adds what the functions among the arguments of a call gave while it ran to what these tell about type parameters. */
	static function hear(learned:Told):Void {
		for (one in learned.asked) {
			var gift:Null<CType> = Shapes.gift(one.f);
			if (gift != null)
				TypeParams.compare(one.gives, gift, learned.names, learned.given);
		}
		learned.asked = null;
	}

	/** @return The type of a value by what is noted for it, or for what was put last into a list, or null. */
	static function insideOf(v:Dynamic):Null<CType> {
		var noted:Null<CType> = Shapes.of(v);
		if (noted != null || !(v is Array) || (cast v : Array<Dynamic>).length == 0)
			return noted;

		var last:Dynamic = (cast v : Array<Dynamic>)[(cast v : Array<Dynamic>).length - 1];
		var t:Null<CType> = last is AbstractValue ? Shapes.ofBox(last) : isHolding(last) ? insideOf(last) : null;
		return t == null ? null : CTPath(['Array'], [t]);
	}

	/** Which argument of a method of a list or a map is an element, by the method's name. */
	public static var taken(default, null):Map<String, Int> = [
		'push' => 0, 'unshift' => 0, 'add' => 0, 'remove' => 0, 'indexOf' => 0, 'lastIndexOf' => 0, 'contains' => 0, 'insert' => 1, 'set' => 1
	];

	/**
	 * Calls a method of a list or a map, whose elements are taken and given as the abstract they are declared as.
	 *
	 * @param owner The list or the map as written.
	 * @param held It.
	 * @param f The method.
	 * @param args Its arguments.
	 * @return What it answered.
	 */
	function ofElements(owner:Expr, held:Dynamic, f:String, args:Array<Dynamic>):Dynamic {
		var at:Null<Int> = f == 'remove' && held is IMap ? null : taken.get(f);
		if (written != null && written.length == args.length) {
			var given:Array<Expr> = written;
			for (i => arg in args)
				if (arg == null ? i != at : isChanging(arg, given[i]) && isUntold(i == at ? heldType(owner, held) : i == 0 && held is IMap ? keyTaken(owner, held) : null))
					args[i] = firmed(arg, given[i], i == at && isSeeking(f));
			if (held is IMap && args.length > 0 && args[0] != null && !(args[0] is AbstractValue) && !isKey(held, args[0])) {
				var t:Null<CType> = settled(keyTaken(owner, held));
				if (t != null)
					args[0] = fitting(args[0], t, given[0], writtenIn);
			}
		}

		if (AbstractTools.nested && args.length > 0 && args[0] is AbstractValue && held is Array) {
			var found:Dynamic = searched(held, f, AbstractTools.underlying(args[0]), AbstractTools.underlying(args[1]));
			if (found != undeclared)
				return found;
		}

		if (at != null && at < args.length) {
			var from:Null<Expr> = written != null && written.length == args.length ? written[at] : null;
			if (StructInit.any && AbstractTools.isStructure(args[at]))
				args[at] = StructInit.taken(args[at], heldType(owner, held), writtenIn);
			var t:Null<CType> = heldType(owner, held);
			if (writtenIn.isAbstractType(t)) {
				if (args[at] != null || from == null || isNothing(from) || !isHandedOn(owner, held, from))
					args[at] = placedAs(args[at], t, from, writtenIn);
				if (AbstractTools.nested && (f == 'remove' || f == 'contains' || f == 'indexOf' || f == 'lastIndexOf'))
					AbstractTools.openInside(held, 0);
			} else {
				if (t != null && args[at] is AbstractValue)
					args[at] = writtenIn.leftFor(args[at], t);
				else if (t != null && args[at] == null)
					args[at] = placedAs(null, from == null || isNothing(from) || isHandedOn(owner, held, from) ? CTPath(['Null'], [t]) : t, from, writtenIn);
				else if (t != null && from != null && (!isSeeking(f) || isBasic(t)) && !(t.match(CTPath(['Null'], _)) && isLeftThere(from, t)))
					args[at] = fitting(args[at], t, from, writtenIn);
				handedInto(args[at], t);
			}
			if (args[at] == null && from != null)
				args[at] = firmed(null, from);
			if (args[at] is AbstractValue)
				AbstractTools.nested = true;
		}
		if (f == 'concat' && AbstractTools.nested && args.length > 0 && args[0] is Array && abstractElement(owner, held) != null)
			AbstractTools.openInside(args[0], 0);
		#if target.static
		if (f == 'resize' && held is Array && args.length == 1 && written != null && written.length == 1 && Numbers.kind(args[0]) == Numbers.INT)
			Gaps.lengthen(held, args[0], gapOf(owner, written[0], held, false));
		#end

		return fcall(held, f, args, owner);
	}

	/**
	 * Looks for a value of an abstract in a list, which may hold its values with and without their boxes.
	 *
	 * @param list The list.
	 * @param f The method that looks for it.
	 * @param v What is underneath the value.
	 * @param from Where to start, or null.
	 * @return What the method answers, or `undeclared` when it is another one.
	 */
	function searched(list:Array<Dynamic>, f:String, v:Dynamic, from:Null<Int>):Dynamic {
		var isBackwards:Bool = f == 'lastIndexOf';
		if (!isBackwards && f != 'indexOf' && f != 'contains' && f != 'remove')
			return undeclared;

		var i:Int = from ?? (isBackwards ? list.length - 1 : 0);
		if (i < 0)
			i += list.length;
		if (isBackwards && i >= list.length)
			i = list.length - 1;
		else if (!isBackwards && i < 0)
			i = 0;

		while (i >= 0 && i < list.length && AbstractTools.underlying(list[i]) != v)
			isBackwards ? i-- : i++;

		var isFound:Bool = i >= 0 && i < list.length;
		if (isFound && f == 'remove')
			list.splice(i, 1);

		return (f == 'contains' || f == 'remove') ? isFound : isFound ? i : -1;
	}

	/** @return What a function is called where it is declared, which an import may have given another name. */
	function nameOf(id:String):String {
		return slot(id) != null ? id : switch (imported(id)) {
			case RProperty(_, f): f;
			case _: id;
		}
	}

	/**
	 * @param id The bare name a function of the host is called by.
	 * @param args What it is called with, fewer than it takes.
	 * @return What to call it with, when the name is one of a host type or of the compiled base.
	 */
	function completed(id:String, args:Array<Dynamic>):Array<Dynamic> {
		var held:Null<Variable> = slot(id);
		if (held != null && !(held is HostMethod) && ArgumentTools.gathers(id))
			return args;

		var receiver:Dynamic = (held is HostMethod) ? (cast held : HostMethod).owner : memberReceiver(id);
		if (receiver != null)
			return ArgumentTools.forMethod(receiver, id, unboxed(args), this);

		var found:Dynamic = held != null ? null : imports.kept(id) ?? variables.kept(id);
		if (found is Reference)
			switch (cast(found, Reference)) {
				case RProperty(holder, f):
					return ArgumentTools.forMethod(holder, f, unboxed(args), this);
				case _:
			}

		return args;
	}

	/**
	 * @param id A bare name in the body of an abstract's method.
	 * @return Whether it is a method of the abstract's values, called on the one running.
	 */
	function isOwnMember(id:String):Bool {
		var around:Null<ScriptedClass> = viewed ?? ownerClass;
		return around != null && around.receivers != null && around.receivers.exists(id) && !frameLocals.exists(id)
			&& frameLocals.exists('this');
	}

	/** @return The value a function of an abstract runs on, as a value of an abstract where it is one of another. */
	function itself():Dynamic {
		var self:Variable = slot('this');
		if (self.a != null)
			return self.a;
		return self.r;
	}

	/**
	 * Calls a method of an abstract from another one, on the value that one runs on, which it may change.
	 *
	 * @param id The method.
	 * @param given Its arguments, the value first.
	 * @return What it answered.
	 */
	function callOwn(id:String, given:Array<Dynamic>):Dynamic {
		reassigned = null;
		var result:Dynamic = ask(null, slot(id).r, unboxed(given));

		if (reassigned != null) {
			var left:Dynamic = reassigned.r;
			reassigned = null;
			store(slot('this'), left);
		}

		return result;
	}

	/**
	 * Evaluates `f.bind(...)`: a function with some of its arguments given, the ones written `_` left open.
	 *
	 * @param fun The function.
	 * @param params The arguments as written.
	 * @param callee The function as written.
	 * @return A function taking the open ones, and whatever follows them.
	 */
	function bindArguments(fun:Dynamic, params:Array<Expr>, callee:Expr):Dynamic {
		var given:Array<Dynamic> = [];
		var open:Array<Int> = [];
		var kind:Null<CType> = Shapes.any ? inFull(callee, fun) ?? openValue(callee) : null;
		var learned:Told = {names: [], given: []};
		if (kind != null)
			TypeParams.name(kind, learned.names);

		for (i => param in params) {
			if (param.e.match(EIdent('_'))) {
				open.push(i);
				given.push(null);
			} else {
				var t:Null<CType> = learned.names.length == 0 ? argumentType(callee, i) ?? takenAt(kind, i) : takenAt(kind, i);
				var v:Dynamic = into(param, t == null ? null : settled(TypeParams.filled(t, learned.names, learned.given)));
				given.push(v);
				if (t != null && learned.names.length > 0)
					tell(learned, t, param, v);
			}
		}

		var made:Dynamic = closure(function(args:Array<Dynamic>, isCalled:Bool):Dynamic {
			var all:Array<Dynamic> = given.copy();
			var from:Null<Array<Null<Expr>>> = written == null || written.length != args.length ? null : [for (_ in given) null];
			for (i => at in open)
				if (i < args.length) {
					all[at] = args[i];
					if (from != null)
						from[at] = written[i];
				}

			if (args.length > open.length) {
				all = all.concat(args.slice(open.length));
				from = from?.concat(written.slice(open.length));
			}
			written = from;
			return call(null, fun, all, isCalled);
		});

		writtenIn = this;
		switch (kind == null ? null : TypeParams.filled(kind, learned.names, learned.given)) {
			case CTFun(takes, ret): noteFunction(made, CTFun([for (at in open) if (at < takes.length) takes[at]].concat(takes.slice(params.length)), ret));
			case _:
		}
		return made;
	}

	/**
	 * The object behind `e.message` and the other members of Haxe's exception, when `e` is the variable of an
	 * untyped `catch` and holds a value of another kind.
	 *
	 * @param owner The expression the member is asked of.
	 * @param held Its value.
	 * @param f The member.
	 * @return The exception around the value, or the value itself when it answers the member.
	 */
	function raisedAround(owner:Expr, held:Dynamic, f:String):Dynamic {
		switch (ExprTools.expr(owner)) {
			case EIdent(id):
				var l:Variable = slot(id);
				if (l is CaughtVariable && l.r == held && (cast l : CaughtVariable).raised != null) {
					var own:Dynamic = (held is String || !Reflect.isObject(held)) ? null : Reflect.getProperty(held, f);
					return own != null ? held : (cast l : CaughtVariable).raised;
				}
			case _:
		}

		return held;
	}

	/**
	 * Reads an element of an array, a map, or an abstract.
	 *
	 * @param owner What it is an element of.
	 * @param index Its index or key.
	 * @return The element.
	 */
	@:noinline function evalIndex(owner:Expr, index:Expr):Dynamic {
		var arr:Dynamic = expr(owner);
		if (arr == null && cut && isSafe(owner))
			return null;
		arr ??= absentIn(owner, null, '[]');

		var key:Dynamic = keyOf(index, owner, arr);
		var v:Dynamic = elementAs(readFrom(arr, key, owner, index), owner, index, arr, key);

		if (v != null && !(v is AbstractValue)) {
			var t:Null<CType> = heldType(owner, arr);
			if (t == null && arr is ScriptedAbstractValue)
				t = indexedType(cast arr);
			v = asRead(v, t);
		}

		if (v is ScriptedAbstractValue)
			elementOf = {index: index, owner: arr, key: key};

		return v;
	}

	/**
	 * Evaluates the index or the key of an element.
	 *
	 * @param at It as it is written.
	 * @param owner What it is an element of, as it is written.
	 * @param held That.
	 * @return It as that takes it: for a map as what its keys are declared as, without its box where no abstract reads the elements.
	 */
	function keyOf(at:Expr, owner:Expr, held:Dynamic):Dynamic {
		if (held is AbstractValue)
			return expr(at);
		if (!isMap(held))
			return AbstractTools.underlying(expr(at));

		var isPlain:Bool = !ScriptedAbstract.converting && !wantsType(at);
		var key:Dynamic = isPlain ? expr(at) : null;
		if (key != null && isKey(held, key) || unwinding)
			return AbstractTools.underlying(key);

		var t:Null<CType> = settled(keyTaken(owner, held));
		var reader:Interp = writtenIn;
		if (!isPlain)
			key = expr(at, t == null || ScriptedAbstract.converting && ExprTools.isChoice(at) && reader.isAbstractType(t) ? null : reader.absolute(t));
		if (t == null && !unwinding && isChanging(key, at))
			key = firmed(key, at);
		if (t == null || unwinding)
			return AbstractTools.underlying(key);

		writtenIn = reader;
		return AbstractTools.underlying(asDeclared(key, t, at));
	}

	/** @return Whether a map takes a key as it is, which has to be a text or an `Int` where its kind of map has those. */
	static function isKey(map:Dynamic, key:Dynamic):Bool {
		return map is haxe.ds.StringMap ? key is String : !(map is haxe.ds.IntMap) || Numbers.kind(key) == Numbers.INT;
	}

	/** @return Whether a method only looks for a value among those a list has, which may be anything there. */
	static inline function isSeeking(f:String):Bool {
		return f == 'contains' || f == 'indexOf' || f == 'lastIndexOf' || f == 'remove';
	}

	/** @return Whether a type is that of a number, a truth value or a text, one of which a value out of `Dynamic` becomes. */
	public static function isBasic(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'], _): true;
			case CTPath(['Null'], [inner]) | CTParent(inner) | CTOpt(inner) | CTNamed(_, inner): isBasic(inner);
			case _: false;
		}
	}

	/** @return What the keys of a map are declared as or noted for, as `writtenIn` reads it, or null. */
	function keyTaken(owner:Expr, held:Dynamic):Null<CType> {
		var t:Null<CType> = valueType(owner, held);
		return writtenIn.keyBehind(t);
	}

	/**
	 * Makes a structure. It holds what is underneath the values of abstracts, and what these were of is noted.
	 *
	 * @param fields Its fields as written.
	 * @param t The type it is meant to be of, or null.
	 * @return It.
	 */
	@:noinline function evalObject(fields:Array<{name:String, e:Expr}>, t:Null<CType>):Dynamic {
		if (StructInit.any && t != null) {
			var of:Null<ScriptedClass> = StructInit.wanted(t, this);
			if (of != null)
				return evalStruct(fields, of);
		}

		var o:Dynamic = {};
		var of:Null<Array<{name:String, t:CType, ?meta:Metadata}>> = null;

		for (field in fields) {
			writtenIn = this;
			var declared:Null<CType> = t == null ? null : settled(fieldType(t, field.name));
			if (declared != null && writtenIn != this)
				declared = writtenIn.absolute(declared);
			var v:Dynamic = expr(field.e, declared);

			if (declared != null && (v == null || v is AbstractValue || isAbstractType(declared)))
				v = v == null && TypeParams.any && isPartBare(field.e) ? null : placedAs(v, declared, field.e, this);
			else if (declared != null && Numbers.kind(v) == Numbers.INT && isFloatType(declared))
				v = (v : Int) + 0.0;
			else if (declared != null)
				v = fitting(v, declared, field.e, this);
			else if (isChanging(v, field.e))
				v = firmed(v, field.e);

			if (v is AbstractValue) {
				of ??= [];
				of.push({name: field.name, t: Shapes.ofBox(v)});
				v = v.__a;
			} else if (Shapes.any && Shapes.of(v) != null) {
				of ??= [];
				of.push({name: field.name, t: Shapes.of(v)});
			} else if (Shapes.any) {
				switch (field.e.e) {
					case EFunction(params, _, null, ret, _):
						var made:CType = CTFun([for (param in params) param.t ?? CTPath(['Dynamic'], null)], ret ?? CTPath(['Dynamic'], null));
						if (holdsAbstracts(made)) {
							of ??= [];
							of.push({name: field.name, t: absolute(made)});
						}
					case _:
				}
			}

			Reflect.setField(o, field.name, v);
		}

		if (of != null)
			Shapes.note(o, CTAnon(of));

		return o;
	}

	/**
	 * Makes an object of a class marked `@:structInit` of what is written as a structure.
	 *
	 * @param fields Its fields as written, which are read in that order.
	 * @param of The class.
	 * @return The object.
	 */
	@:noinline function evalStruct(fields:Array<{name:String, e:Expr}>, of:ScriptedClass):Dynamic {
		if (canDefer && !of.initialized)
			ready(of);

		var params:Array<Argument> = StructInit.parameters(of) ?? [];
		var places:Array<Int> = StructInit.places(of, params, [for (field in fields) field.name]);
		var scope:Interp = StructInit.holder(of).interp;
		var args:Array<Dynamic> = [for (_ in params) null];
		var given:Array<Null<Expr>> = [for (_ in params) null];

		for (i => field in fields) {
			var t:Null<CType> = params[places[i]].t;
			args[places[i]] = expr(field.e, t == null ? null : settled(scope.absolute(t)));
			given[places[i]] = field.e;
			if (unwinding)
				return null;
		}

		written = given;
		writtenBy = this;
		Shapes.absent = null;
		return construct(of, args);
	}

	/**
	 * Builds a function written where a function type is expected. Where it says nothing itself, that tells which of its
	 * values are of an abstract.
	 *
	 * @param e The function as written.
	 * @param t The type.
	 * @return It.
	 */
	function functionFor(e:Expr, t:CType):Dynamic {
		return switch (e.e) {
			case EFunction(params, fexpr, name, ret, id):
				switch (t) {
					case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner):
						functionFor(e, inner);
					case CTPath(_, _) if (behind(t) != null):
						functionFor(e, behind(t));
					case CTFun(takes, gives) if (name == null):
						buildFunction(null, [
							for (i => p in params) {
								var of:Null<CType> = p.t == null && i < takes.length ? meantBy(takes[i]) : null;
								of == null ? p : {
									name: p.name,
									t: of,
									opt: p.opt,
									value: p.value,
									rest: p.rest,
									bare: takes[i].match(CTNamed(UNTOLD, _)) ? BARE : null,
									isNulled: p.isNulled
								};
							}
						], fexpr, ret ?? meantBy(gives) ?? leavingAs(gives), id #if target.static, blanksOf(e, params, takes, ret == null ? gives : null) #end);
					case _:
						buildFunction(name, params, fexpr, ret, id);
				}
			case _:
				expr(e);
		}
	}

	#if target.static
	/**
	 * @param e A function as it is written.
	 * @param params Its parameters.
	 * @param takes What is expected of them.
	 * @param gives What it is expected to answer, or null when it says that itself.
	 * @return What null becomes in those that do not say what they take and in its answer, and what numbers and truth values become,
	 *         or null when all of them take anything. Null stays in one that the function compares with it.
	 */
	function blanksOf(e:Expr, params:Array<Argument>, takes:Array<Null<CType>>, gives:Null<CType>):Null<Blanks> {
		var blanks:Null<Blanks> = null;
		for (i => p in params) {
			if (p.value != null || i >= takes.length)
				continue;

			var blank:Dynamic = p.t != null || p.opt ? null : unsetHere(takes[i]);
			if (blank != null && isAsked(e, p))
				blank = null;
			var kind:Null<CType> = p.t ?? takes[i];
			if (blank != null || unsetHere(Origin.solid(kind)) != null) {
				blanks ??= {takes: [], kinds: [], gives: null};
				blanks.takes[i] = blank;
				blanks.kinds[i] = kind;
			}
		}

		var answer:Dynamic = unsetHere(gives);
		if (answer != null) {
			blanks ??= {takes: [], kinds: [], gives: null};
			blanks.gives = answer;
		}
		return blanks;
	}

	/** @return The same for a function that the script hands on by its name, see `Origin.passedOn`, or null for any other. */
	function blanksOver(e:Expr, params:Array<Argument>):Null<Blanks> {
		var isOpen:Bool = false;
		for (p in params)
			if (p.t == null && p.value == null && p.rest != true)
				isOpen = true;
		if (!isOpen)
			return null;

		var place:Site = siteOf(e, e);
		if (!place.isHeldAsked) {
			var reader:Interp = writtenIn;
			var at:Null<Spot> = placeOf(e);
			place.takes = at == null ? null : telling(at).passedOn(at);
			place.isHeldAsked = true;
			writtenIn = reader;
		}
		return place.takes == null ? null : blanksOf(e, params, place.takes, null);
	}

	/** @return Whether a function that is written somewhere compares one of its parameters with null, or gives it that word. */
	function isAsked(e:Expr, p:Argument):Bool {
		if (p.isAsked == null) {
			var reader:Interp = writtenIn;
			var at:Null<Spot> = placeOf(e);
			p.isAsked = at != null && telling(at).isArgumentAsked(at, p.name);
			writtenIn = reader;
		}
		return p.isAsked;
	}
	#end

	/** What an argument in the type of a function is called that only a type parameter tells the type of, see `bareType`. */
	static inline var UNTOLD:String = '<';

	/** What the answer of a function is called that does not say itself what it answers, see `leavingAs`. */
	static inline var LEAVES:String = '>';

	/**
	 * @param t What a function is expected to answer that does not say it itself.
	 * @return That for the values of abstracts it answers, and for nothing else. Haxe takes such a function for one that
	 *         answers `Dynamic` without converting what it gives.
	 */
	static function leavingAs(t:CType):Null<CType> {
		return !Shapes.any || t.match(CTPath(['Void'], _)) || TypeParams.mentions(t) ? null : CTNamed(LEAVES, isDynamicType(t) ? CTPath(['Any'], null) : t);
	}

	/**
	 * @param e A function as it is written, whose arguments have no types, or anything else.
	 * @param callee What it is handed to.
	 * @param at As which argument.
	 * @param t The type wanted of it there.
	 * @return That, which says which of its arguments only a type parameter tells the type of where the call is written. A list
	 *         that is joined to another one holds null as well where a script writes the word in it.
	 */
	function untold(e:Expr, callee:Expr, at:Int, t:Null<CType>):Null<CType> {
		switch [t, e.e, callee.e] {
			case [CTPath(['Array'], [of]), EArrayDecl(list), EField(_, 'concat', _)] if (isBasic(of) && Lambda.exists(list, one -> isNothing(one))):
				return CTPath(['Array'], [CTPath(['Null'], [of])]);
			case _:
		}
		if (t == null || !isUntypedFunction(e) || !t.match(CTFun(_, _)))
			return t;

		var called:Null<{t:Null<CType>, own:Array<String>}> = bareCallee(callee);
		var bare:Null<CType> = called == null ? null : takenAt(called.t, at);
		writtenIn = this;
		return switch ([t, bare]) {
			case [CTFun(takes, gives), CTFun(known, _)]:
				CTFun([
					for (i => one in takes)
						i < known.length && isOurs(known[i], called.own) ? CTNamed(UNTOLD, one) : one
				], gives);
			case _: t;
		}
	}

	/** @return Whether a type is nothing but a type parameter that is none of those a function called has of its own. */
	static function isOurs(t:CType, own:Array<String>):Bool {
		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(name, _)]): !own.contains(name);
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): isOurs(inner, own);
			case _: false;
		}
	}

	/** @return A type written in a function type when it is of an abstract, else null. */
	function meantBy(t:CType):Null<CType> {
		return switch (t) {
			case CTNamed(_, inner): meantBy(inner);
			case _: isAbstractType(t) || holdsAbstracts(t) ? t : null;
		}
	}

	/** @return Whether an argument is a function with a parameter that has no type. */
	static function isUntypedFunction(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isUntypedFunction(inner);
			case EFunction(args, _, null, _, _): Lambda.exists(args, a -> a.t == null && a.value == null);
			case _: false;
		}
	}

	/**
	 * Evaluates the arguments of a call. An array behind `...` stands for as many of them as it holds.
	 *
	 * @param params The arguments as written.
	 * @param callee What is called with them.
	 * @param on What a method is called on, once that is known.
	 * @param t The type expected of what the call makes, if one is.
	 * @return Their values.
	 */
	function evalArguments(params:Array<Expr>, ?callee:Expr, ?on:Dynamic, ?t:CType):Array<Dynamic> {
		if (callee != null && params.length > 0) {
			var lent:Null<CType> = Shapes.any ? lentCallee(callee, on) : null;
			if (lent != null || TypeParams.any && isGeneric(callee, on, t)) {
				var given:Array<Dynamic> = openArguments(params, callee, at -> lent == null ? argumentType(callee, at, on, t) : takenAt(lent, at));
				if (TypeParams.asks && !unwinding)
					hand(params, given, callee, on, t, told);
				if (on != null)
					lendInto(given, callee, on);
				return given;
			}
		}

		var args:Array<Dynamic> = [];
		var left:Int = 0;

		for (p in params) {
			switch (p.e) {
				case EUnop('...', true, spread):
					var values:Iterator<Dynamic> = makeIterator(expr(spread));
					while (values.hasNext())
						args.push(values.next());
				case EIdent(id) | ECall({e: EIdent(id)}, _) if (callee != null && mayBeConstructor(id)):
					args.push(expr(p, constantType(id, callee, args.length, on, t)));
				case EObject(_) | EArrayDecl(_) | EFunction(_, _, null, _, _) if (callee != null):
					var wanted:Null<CType> = argumentType(callee, args.length + left, on, t);
					while (wanted != null && !mayBe(p, wanted)) {
						var next:Null<CType> = argumentType(callee, args.length + left + 1, on, t);
						if (next == null)
							break;
						wanted = next;
						left++;
					}
					args.push(expr(p, untold(p, callee, args.length, wanted)));
				case EParent(_) | EMeta(_, _, _) | ETernary(_, _, _) | EIf(_, _, _) | ESwitch(_, _, _) | EBlock(_) | ETry(_, _, _, _, _) | EBinop(_, _, _) if (callee != null && wantsType(p)):
					args.push(expr(p, argumentType(callee, args.length, on, t)));
				default:
					args.push(expr(p));
			}
		}

		if (callee != null) {
			if (Shapes.waits && !unwinding && args.length == params.length)
				for (i => p in params)
					tellPlace(p, args[i], () -> argumentType(callee, i, on, t));
			if (args.length == params.length && isConvertible(args))
				convertUntyped(args, params, i -> argumentType(callee, i, on, t));
			if (args.length == params.length && args.length > 0)
				convertReleased(args, params, callee);
			handOver(args, params, callee, on, t);
			if (on != null)
				lendInto(args, callee, on);
			switch (callee.e) {
				case EIdent(id) if (Shapes.any && args.length > 0):
					var l:Null<Variable> = slot(id);
					if (l is LocalFunction)
						(cast l : LocalFunction).learn(args);
				case _:
			}
			if (TypeParams.asks && !unwinding)
				hand(params, args, callee, on, t, null);
		}
		written = params;
		writtenBy = this;
		Shapes.absent = null;
		return args;
	}

	/** @return Whether a value of an abstract is among arguments, or null. */
	static function isConvertible(args:Array<Dynamic>):Bool {
		for (v in args)
			if (v is AbstractValue || v == null #if !target.static && ScriptedAbstract.converting #end)
				return true;
		return false;
	}

	/**
	 * Has a value of an abstract, or null, become what a function that does not say what it takes does with it first.
	 *
	 * @param args The arguments.
	 * @param params They as written.
	 * @param takes Tells the type an argument is declared with, by its place, or null.
	 */
	@:noinline function convertUntyped(args:Array<Dynamic>, params:Array<Expr>, takes:Int->Null<CType>):Void {
		for (i => v in args)
			if (v == null ? isFirm(params[i]) : v is AbstractValue && takes(i) == null)
				args[i] = firmed(v, params[i]);
	}

	/**
	 * Has a number, a truth value or a text out of `Dynamic` become what a function takes that is held where its type is
	 * written. The function itself may not say that.
	 *
	 * @param args The arguments.
	 * @param params They as written.
	 * @param callee The function as written.
	 */
	@:noinline function convertReleased(args:Array<Dynamic>, params:Array<Expr>, callee:Expr):Void {
		var place:Site = siteOf(callee, callee);
		if (!place.isHeldAsked) {
			place.takes = takenWhereHeld(callee, params);
			place.isHeldAsked = true;
		}
		if (place.takes == null)
			return;

		for (i => t in place.takes)
			if (t != null && args[i] != null && !(args[i] is AbstractValue))
				args[i] = fitting(args[i], t, params[i], this);
	}

	/** @return What a function takes that is held where its type is written, for the arguments that get something out of `Dynamic`, or null for none. */
	function takenWhereHeld(callee:Expr, params:Array<Expr>):Null<Array<Null<CType>>> {
		if (!Lambda.exists(params, isReleased))
			return null;

		var at:Null<Spot> = placeOf(callee);
		var held:Null<CType> = at == null ? null : telling(at).heldAs(at);
		var out:Null<Array<Null<CType>>> = null;
		for (i => param in params) {
			if (!isReleased(param))
				continue;
			var t:Null<CType> = takenAt(held, i);
			if (TypeParams.isName(t)) {
				var given:Null<Spot> = placeOf(param);
				t = given == null ? null : telling(given).taken(given);
			}
			if (isBasic(t) || isBasic(behind(t))) {
				out ??= [];
				out[i] = t;
			}
		}
		return out;
	}

	/** @return Whether null from there becomes something else where it is put, see `firmed`. */
	function isFirm(from:Expr):Bool {
		if (isNothing(from) || !Config.typedMode)
			return false;

		var place:Site = siteOf(from, from);
		if (!place.isPut)
			putInPlace(place, from);
		return place.put != null || place.putAs != null && ScriptedAbstract.converting;
	}

	/**
	 * Converts the arguments of a function of the host to what that takes: a value of an abstract to something else, and
	 * something else to one.
	 */
	function handOver(args:Array<Dynamic>, params:Array<Expr>, callee:Expr, on:Dynamic, wanted:Null<CType>):Void {
		var of:Null<CType> = null;
		var isMaking:Bool = switch (ExprTools.expr(callee)) {
			case EField(_, f): Members.isMaking(f);
			case EIdent('super'): Members.isMaking('new');
			case ENew(_, _): Members.isMaking('new') || wanted != null;
			case EIdent(id): Members.isMaking(id);
			case _: false;
		}
		for (i in 0...args.length) {
			var isBox:Bool = args[i] is ScriptedAbstractValue;
			if (!isBox && (!isMaking || args[i] == null || args[i] is AbstractValue))
				continue;

			of ??= hostFunction(callee, on, wanted);
			if (of == null) {
				if (isHeld(callee, on))
					handHeld(args, i, callee, on, wanted);
				return;
			}
			var t:Null<CType> = settled(takenAt(of, i));
			if (!isBox)
				args[i] = AbstractTools.underlying(madeForHost(args[i], params.length == args.length ? params[i] : null, t));
			else if (t != null && (!isDynamicType(t) || isAnyType(t) || (on != Std && (cast args[i] : ScriptedAbstractValue).owner.wayToAny() != null)))
				args[i] = toHost(args[i], t);
		}
	}

	/** Has a list or a map take a class of a script, or look for it, the way the host has it where classes are declared in there. */
	function lendInto(args:Array<Dynamic>, callee:Expr, on:Dynamic):Void {
		for (i => v in args)
			if (v is ScriptedClass && (on is Array || on is IMap))
				switch (ExprTools.expr(callee)) {
					case EField(owner, _) if (isClassType(heldType(owner, on))): args[i] = Lending.within(on, v);
					case _: return;
				}
	}

	/** @return Whether a function that is called is held as a value, so that where it is held says what it takes. */
	function isHeld(callee:Expr, on:Dynamic):Bool {
		return switch (ExprTools.expr(callee)) {
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				l != null && !(l is LocalFunction) && (frameLocals.get(id) != null || (viewed ?? ownerClass)?.methodType(id) == null);
			case EField({e: EIdent('super')}, _) | ENew(_, _): false;
			case EField(_, f):
				var holder:Dynamic = declaring(on);
				holder is ScriptedClass ? (cast holder : ScriptedClass).methodType(f) == null : AbstractTools.isStructure(on);
			case _: true;
		}
	}

	/**
	 * Converts values of abstracts on their way into a function that is held as a value to what is declared where it is held.
	 *
	 * @param args The arguments.
	 * @param from The first of them that may be a value of an abstract.
	 * @param callee The function as written.
	 * @param on What it is called on, where that is known.
	 * @param wanted The type expected of what it answers, or null.
	 */
	function handHeld(args:Array<Dynamic>, from:Int, callee:Expr, on:Dynamic, wanted:Null<CType>):Void {
		for (i in from...args.length)
			if (args[i] is ScriptedAbstractValue) {
				var t:Null<CType> = argumentType(callee, i, on, wanted) #if target.static ?? takenAt(typeTold(callee), i) #end;
				if (t != null && !writtenIn.isAbstractType(t))
					args[i] = writtenIn.leftFor(args[i], t);
				writtenIn = this;
			}
	}

	/**
	 * @param v A value of no abstract.
	 * @param e What it was written as, or null.
	 * @param t What the host takes for it, or null.
	 * @return The value of an abstract that functions of that make of it where one is taken, the class the host has for a script's where a class
	 *         is, else it. One that is of the type underneath already is only converted when its type is known to be that.
	 */
	function madeForHost(v:Dynamic, e:Null<Expr>, t:Null<CType>):Dynamic {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTNamed(_, inner): madeForHost(v, e, inner);
			case CTPath(path, given):
				var named:Dynamic = typeNamed(path.join('.'));
				if (!(named is ScriptedAbstract))
					return lentFor(v, t);
				if (!isReady(cast named) || !(cast named : ScriptedAbstract).isMade())
					return v;
				var kind:Null<CType> = e == null ? null : fullType(e);
				if (kind == null && (cast named : ScriptedAbstract).isBeneath(v))
					return v;
				(cast named : ScriptedAbstract).fromValue(v, given, kind);
			case _: lentFor(v, t);
		}
	}

	/**
	 * @param v A value for something that is no interpreted script.
	 * @param t What that takes, or null.
	 * @return The class the host has for a script's where one is taken, everything else as it is. In a list, a map or a structure they
	 *         take the place of those of the script, and a function answers them.
	 */
	function lentFor(v:Dynamic, t:Null<CType>):Dynamic {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): lentFor(v, inner);
			case CTPath(['Class'], _): Lending.given(v);
			case CTFun(_, ret): isClassType(ret) && Reflect.isFunction(v) ? closure((args, isCalled) -> Lending.given(handOn(null, v, args, isCalled))) : v;
			case CTAnon(_) | CTPath(_, _):
				if (isClassType(elementBehind(t)))
					Lending.filled(v);
				else if (AbstractTools.isStructure(v))
					for (name in HaxeReflect.fields(v)) {
						var held:Dynamic = HaxeReflect.field(v, name);
						if (held is ScriptedClass && isClassType(memberKind(t, name)))
							HaxeReflect.setField(v, name, Lending.given(held));
					}
				v;
			case _: v;
		}
	}

	/** @return Whether a type is that of a class, of several, of a structure that has one or of a function that answers one. */
	function holdsClasses(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): holdsClasses(inner);
			case CTPath(['Class'], _): true;
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Void'] | ['Any'], _): false;
			case CTFun(_, ret): isClassType(ret);
			case CTAnon(fields): Lambda.exists(fields, field -> isClassType(field.t));
			case CTPath(path, _):
				if (isClassType(elementType(t)))
					return true;
				var alias:Null<ScriptedTypedef> = typedefNamed(path.join('.'));
				alias != null && (alias.stands == null ? Lambda.exists(alias.structFieldTypes ?? [], field -> isClassType(field.t)) : holdsClasses(alias.stands));
			case _: false;
		}
	}

	/** @return Whether a type is that of a class. */
	static function isClassType(t:Null<CType>):Bool {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): isClassType(inner);
			case CTPath(['Class'], _): true;
			case _: false;
		}
	}

	/** @return A value of an abstract as something of the host takes it that is declared to be of a type. */
	function toHost(v:AbstractValue, t:Null<CType>):Dynamic {
		return switch (t) {
			case _ if (!(v is ScriptedAbstractValue)): AbstractTools.underlying(v);
			case null: AbstractTools.underlying(v);
			case CTPath(['Null'], [CTPath(path, _)]) | CTPath(path, _) if (path.join('.') == (cast v : ScriptedAbstractValue).owner.path): AbstractTools.underlying(v);
			case _: AbstractTools.underlying(leftFor(v, t));
		}
	}

	/** @return The type of the constructor of a class of the host, with what the type expected of it gives for type parameters. */
	function hostMaker(type:Class<Dynamic>, wanted:Null<CType>):Null<CType> {
		var t:Null<CType> = Members.of(type, 'new');
		var names:Array<String> = t == null || wanted == null ? [] : Members.params(HaxeType.getClassName(type));
		var given:Null<Array<CType>> = names.length == 0 ? null : classGiven(wanted, type);
		return given == null || given.length != names.length ? t : TypeParams.filled(t, names, given);
	}

	/** @return The type a type names, null left out. */
	function enumNamed(t:CType):Dynamic {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): enumNamed(inner);
			case CTPath(path, _): typeNamed(path.join('.'));
			case _: null;
		}
	}

	/** @return The type of a constructor of an enum of the host, or null when it takes nothing or the enum is none of the host. */
	static function enumMaker(type:Dynamic, name:String):Null<CType> {
		return TypeTools.isEnumType(type) ? Members.member(HaxeType.getEnumName(type), name, true) : null;
	}

	/** @return The type of the constructor of an enum of the host that a bare name is imported as, or null. */
	function madeBy(id:String):Null<CType> {
		return switch (imports.kept(id)) {
			case found if (found is Reference):
				switch (cast(found, Reference)) {
					case REnumValue(t, i) if (TypeTools.isEnumType(t)): enumMaker(t, HaxeType.getEnumConstructs(t)[i]);
					case _: null;
				}
			case _: null;
		}
	}

	/** @return The type of a function of the host by the way it is called, or null for every other one. */
	function hostFunction(callee:Expr, on:Dynamic, wanted:Null<CType>):Null<CType> {
		var around:Null<ScriptedClass> = viewed ?? ownerClass;
		return switch (ExprTools.expr(callee)) {
			case ENew(path, _):
				var type:Dynamic = typeNamed(path);
				type is Class ? hostMaker(cast type, wanted) : null;
			case EIdent(id) if (wanted != null && slot(id) == null && constructorIn(wanted, id) != null):
				enumMaker(enumNamed(wanted), id);
			case EIdent('super'):
				around == null || around.extending is ScriptedClass ? null : inheritedType('new');
			case EIdent(id):
				if (frameLocals.get(id) != null)
					null;
				else
					switch (imported(id)) {
						case RProperty(holder, f): holder is Class ? Members.of(cast holder, f, true) : null;
						case _ if (madeBy(id) != null): madeBy(id);
						case _: around == null || around.methodType(id) != null ? null : inheritedType(id);
					}
			case EField({e: EIdent('super')}, f):
				var base:Dynamic = around?.extending;
				base is ScriptedClass && (cast base : ScriptedClass).methodType(f) != null ? null : inheritedType(f);
			case EField(_, f) if (f.isTypeIdentifier() && TypeTools.isEnumType(on)):
				enumMaker(on, f);
			case EField(_, f):
				var holder:Dynamic = declaring(on);
				if (holder is ScriptedClass)
					(cast holder : ScriptedClass).methodType(f) != null ? null : hostedIn(cast holder, f, on is IScriptedInstance ? @:privateAccess (cast on : IScriptedInstance).__interp?.typeArgs : null);
				else
					on == null || on is AbstractValue ? null : Members.on(on, f);
			case _: null;
		}
	}

	/**
	 * @param id A bare name that may be a constant.
	 * @param callee What is called.
	 * @param at As which argument it is written.
	 * @param on What a method is called on, once that is known.
	 * @param wanted The type expected of what the call makes, or null.
	 * @return The type of the first argument from there on that has a constant called so, else of the one at that place.
	 */
	function constantType(id:String, callee:Expr, at:Int, on:Dynamic, wanted:Null<CType>):Null<CType> {
		var first:Null<CType> = argumentType(callee, at, on, wanted);
		var t:Null<CType> = first;
		while (t != null) {
			if (constructorIn(t, id) != null)
				return t;
			t = argumentType(callee, ++at, on, wanted);
		}
		return first;
	}

	/**
	 * @return The type of what is called where that is a function of the library with type parameters, or one kept in a
	 *         variable that takes or answers values of abstracts. Null for all others.
	 */
	function lentCallee(callee:Expr, on:Dynamic):Null<CType> {
		if (on is IScriptedInstance || on is ScriptedClass)
			return switch (ExprTools.expr(callee)) {
				case EField(owner, f): keptFunction(through(owner, memberType(on, f), f, declaring(on), on));
				case _: null;
			}
		if (on is ScriptedEnum)
			return null;

		return switch (ExprTools.expr(callee)) {
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				if (l != null) {
					writtenIn = this;
					var t:Null<CType> = asMine(Shapes.typeOf(l), id);
					var place:Null<Site> = t == null || writtenIn != this ? null : siteOf(callee, t);
					if (place == null)
						keptFunction(t);
					else {
						if (!place.isAsked) {
							place.full = keptFunction(t);
							place.isAsked = true;
						}
						place.full;
					}
				} else {
					switch (imported(id)) {
						case RProperty(holder, f) if (holder is Class): lentType(HaxeType.getClassName(holder), f, [], true);
						case _: null;
					}
				}
			case _ if (on == null):
				null;
			case EField(_, f) if (on is AbstractValue && !isLent(on, f) || on is ScriptedAbstract && !(isReady(cast on) && (cast on : ScriptedAbstract).isOpen(f))):
				null;
			case EField(owner, f) if (isHanded(on, f) || !(declaring(on) is ScriptedClass)):
				var t:Null<CType> = calledType(owner, on, f);
				var place:Null<Site> = owner.site;
				if (t == null || Members.on(on, f) != null)
					null;
				else if (place != null && place.isAsked && writtenIn == this && Shapes.isOne(place.called, t))
					place.full ??= absolute(t);
				else
					writtenIn.absolute(t);
			case _: null;
		}
	}

	/** @return Whether a function called on a value of an abstract is one with type parameters, or one of the type underneath. */
	static function isLent(on:Dynamic, f:String):Bool {
		return on is ScriptedAbstractValue && ((cast on : ScriptedAbstractValue).owner.isOpen(f) || (cast on : ScriptedAbstractValue).owner.passesOn(f));
	}

	/** @return Whether something is a value of an abstract that hands a field on to the type underneath. */
	static inline function isHanded(on:Dynamic, f:String):Bool {
		return on is ScriptedAbstractValue && (cast on : ScriptedAbstractValue).owner.passesOn(f);
	}

	/** @return The type of a variable, as `writtenIn` reads it, with full paths, where that is a function with values of abstracts among what it takes or answers. */
	function keptFunction(t:Null<CType>):Null<CType> {
		var full:Null<CType> = switch (t) {
			case CTFun(_, _): t;
			case CTPath(['Null'], [CTFun(args, ret)]) | CTOpt(CTFun(args, ret)) | CTParent(CTFun(args, ret)): CTFun(args, ret);
			case CTPath(['Null'], [CTParent(CTFun(args, ret))]): CTFun(args, ret);
			case _: null;
		}
		return full != null && writtenIn.holdsAbstracts(full) ? writtenIn.absolute(full) : null;
	}

	/**
	 * Evaluates the arguments of a call of something with type parameters. What is given for one argument tells the type
	 * of the others that name the same type parameter. A function that does not say what it takes is read last.
	 *
	 * @param params The arguments as written.
	 * @param callee What is called with them.
	 * @param takes Tells the type an argument is declared with, by its place, with full paths.
	 * @return Their values.
	 */
	function openArguments(params:Array<Expr>, callee:Expr, takes:Int->Null<CType>):Array<Dynamic> {
		var args:Array<Dynamic> = [];
		var learned:Null<Told> = null;
		var late:Null<Array<{at:Int, e:Expr, t:CType}>> = null;
		var isSought:Bool = switch (callee.e) {
			case EField(_, f, _): isSeeking(f);
			case _: false;
		}

		for (i => p in params) {
			switch (p.e) {
				case EUnop('...', true, spread):
					var list:Dynamic = expr(spread);
					var one:Null<CType> = takes(args.length);
					if (one != null && TypeParams.mentions(one)) {
						learned ??= {names: [], given: []};
						TypeParams.name(one, learned.names);
						tell(learned, CTPath(['Array'], [one]), spread, list);
					}
					var values:Iterator<Dynamic> = makeIterator(list);
					while (values.hasNext())
						args.push(values.next());
					continue;
				case _:
			}

			var t:Null<CType> = takes(args.length);
			if (t == null || !TypeParams.mentions(t)) {
				args.push(isSought && i == 0 && !isBasic(t) && !isAbstractType(t) && isReleased(p) || isLeftThere(p, t) ? expr(p) : into(p, untold(p, callee, args.length, t)));
				continue;
			}

			learned ??= {names: [], given: []};
			TypeParams.name(t, learned.names);
			var wanted:CType = TypeParams.filled(t, learned.names, learned.given);
			if (i < params.length - 1 && isUntypedFunction(p) && isAsking(wanted)) {
				(late ??= []).push({at: args.length, e: p, t: t});
				args.push(null);
				continue;
			}

			var v:Dynamic = isLeftThere(p, wanted) ? expr(p) : into(p, untold(p, callee, args.length, settled(wanted)));
			args.push(v);
			tell(learned, t, p, v);
			listen(learned, t, v);
		}

		for (one in late ?? []) {
			var v:Dynamic = into(one.e, untold(one.e, callee, one.at, TypeParams.filled(one.t, learned.names, learned.given)));
			args[one.at] = v;
			listen(learned, one.t, v);
		}

		if (learned != null && args.length == params.length && !unwinding)
			for (i => p in params)
				if (!isNothing(p) && isReleased(p) && !(isSought && i == 0) && TypeParams.mentions(takes(i)))
					args[i] = firmed(args[i], p);

		if (Shapes.waits && !unwinding) {
			if (learned != null)
				keepOpen(learned);
			if (args.length == params.length)
				for (i => p in params)
					tellPlace(p, args[i], function():Null<CType> {
						var t:Null<CType> = takes(i);
						return t == null || learned == null ? t : TypeParams.filled(t, learned.names, learned.given);
					});
		}
		if (args.length == params.length && isConvertible(args))
			convertUntyped(args, params, takes);
		told = learned;
		written = params;
		writtenBy = this;
		Shapes.absent = null;
		return args;
	}

	/**
	 * @param from Something that is given to a function, as it is written.
	 * @param t What that takes there.
	 * @return Whether it stays what it is where it comes out of `Dynamic`, see `Origin.isLeftThere`.
	 */
	function isLeftThere(from:Expr, t:Null<CType>):Bool {
		if (!isBasic(t) || !isReleased(from))
			return false;

		var place:Site = siteOf(from, from);
		if (place.isLeftThere == null) {
			var reader:Interp = writtenIn;
			var at:Null<Spot> = placeOf(from);
			place.isLeftThere = at != null && telling(at).isLeftThere(at);
			writtenIn = reader;
		}
		return place.isLeftThere;
	}

	/** @return Whether null stays null that is written for a part of a structure, see `Origin.isPartBare`. */
	@:noinline function isPartBare(from:Expr):Bool {
		var place:Site = siteOf(from, from);
		if (place.isLeftThere == null) {
			var at:Null<Spot> = placeOf(from);
			place.isLeftThere = at != null && telling(at).isPartBare(at);
		}
		return place.isLeftThere;
	}

	/** @return Whether the type of a function mentions a type parameter among what it takes. */
	static function isAsking(t:CType):Bool {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): isAsking(inner);
			case CTFun(args, _): Lambda.exists(args, TypeParams.mentions);
			case _: false;
		}
	}

	/**
	 * Takes note of what an argument tells about type parameters.
	 *
	 * @param learned What is known of them, which is added to.
	 * @param t The type the argument is declared with, with full paths.
	 * @param e The argument as written.
	 * @param v Its value.
	 */
	function tell(learned:Told, t:CType, e:Expr, v:Dynamic):Void {
		if (Shapes.waits && Lambda.exists(namesIn(t), Shapes.isUnknown) && hasBare(e))
			return;
		var of:Null<CType> = v is AbstractValue ? Shapes.ofBox(v) : settled(valueType(e, v)) ?? (Reflect.isFunction(v) ? functionType(e) : null);
		if (of == null) {
			writtenIn = this;
			of = literalType(e) ?? numbersIn(e) ?? Ways.shownBy(v);
		}
		if (of == null)
			return;
		if (!(v is AbstractValue)) {
			var reader:Interp = writtenIn;
			of = reader.absolute(of);
			if (isHolding(v) && Shapes.of(v) == null && !TypeParams.mentions(of) && reader.holdsAbstracts(of))
				Shapes.note(v, of);
		}
		TypeParams.compare(t, TypeParams.mentions(of) ? fitted(of, TypeParams.filled(t, learned.names, learned.given)) : of, learned.names, learned.given, false, true);
	}

	/**
	 * @param of The type of a function with type parameters of its own.
	 * @param t The type wanted of it.
	 * @return It with what the arguments it is to be called with give for them. What is not known of is left as anything.
	 */
	static function fitted(of:CType, t:CType):CType {
		var takes:Null<Array<CType>> = switch (t) {
			case CTFun(args, _) | CTPath(['Null'], [CTFun(args, _)]) | CTOpt(CTFun(args, _)) | CTParent(CTFun(args, _)): args;
			case _: null;
		}
		return switch (of) {
			case CTFun(args, ret) if (takes != null):
				var names:Array<String> = [];
				TypeParams.name(of, names);
				var given:Array<Null<CType>> = [for (_ in names) null];
				for (i => arg in args)
					if (i < takes.length && !TypeParams.mentions(takes[i]))
						TypeParams.compare(arg, takes[i], names, given);
				var full:CType = TypeParams.filled(ret, names, given);
				CTFun([for (_ in args) CTPath(['Dynamic'], null)], TypeParams.mentions(full) ? CTPath(['Dynamic'], null) : full);
			case _: of;
		}
	}

	/** @return The type of a function a script writes or names, as `writtenIn` reads it, or null. */
	function functionType(e:Expr):Null<CType> {
		writtenIn = this;
		return switch (ExprTools.expr(e)) {
			case EParent(inner) | EMeta(_, _, inner): functionType(inner);
			case EFunction(params, _, _, ret, _): Externs.ofFunction(params, ret #if target.static ?? resultTold(e) #end);
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				l is LocalFunction ? (cast l : LocalFunction).type() : (viewed ?? ownerClass)?.methodType(id);
			case EField(owner, f):
				var holder:Dynamic = holderOf(owner, f);
				holder is ScriptedClass ? (cast holder : ScriptedClass).methodType(f) : openValue(e);
			case _: null;
		}
	}

	#if target.static
	/** @return The type of what a function gives that does not say so, as all that is written tells it, or null where that leaves something open. */
	function resultTold(e:Expr):Null<CType> {
		return switch (typeTold(e)) {
			case CTFun(_, gives) if (!TypeParams.mentions(gives)): gives;
			case _: null;
		}
	}
	#end

	/**
	 * @param literal A structure, a list, a map or a function as it is written.
	 * @param t A type, with full paths.
	 * @return Whether it can be of that type. If not, the argument it is meant for is one further on.
	 */
	function mayBe(literal:Expr, t:CType):Bool {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): mayBe(literal, inner);
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'], _): false;
			case CTPath(['Array'] | ['Map'] | ['List'] | ['haxe', 'ds', _], _): literal.e.match(EArrayDecl(_)) || !literal.e.match(EObject(_) | EFunction(_, _, _, _, _));
			case CTFun(_, _): !literal.e.match(EArrayDecl(_) | EObject(_));
			case CTAnon(_): !literal.e.match(EArrayDecl(_) | EFunction(_, _, _, _, _));
			case _: true;
		}
	}

	/**
	 * @param literal A list, a map, a structure or a function as it is written.
	 * @param t The type wanted where it stands.
	 * @return The type it is made for: where an abstract is wanted, the only one of its kind which that takes, else `t`.
	 */
	function meantFor(literal:Expr, t:CType):CType {
		return Shapes.any && isAbstractType(t) ? takenAs(literal, t, 0) ?? t : t;
	}

	/**
	 * @param literal A list, a map, a structure or a function as it is written.
	 * @param t A type it may be meant for.
	 * @param depth How many abstracts led to that.
	 * @return The type it is of then, or null when it is of another kind or that cannot be told.
	 */
	function takenAs(literal:Expr, t:CType, depth:Int):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): takenAs(literal, inner, depth);
			case CTPath(['Array'] | ['Map'] | ['List'] | ['haxe', 'ds', _], _): literal.e.match(EArrayDecl(_)) ? t : null;
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Any'], _): null;
			case CTFun(_, _): literal.e.match(EFunction(_, _, _, _, _)) ? t : null;
			case CTAnon(_): literal.e.match(EObject(_)) ? t : null;
			case CTPath(path, params):
				var meant:Null<CType> = behind(t);
				var named:Dynamic = meant == null ? typeNamed(path.length == 1 ? path[0] : path.join('.')) : null;
				if (meant != null)
					takenAs(literal, meant, depth);
				else if (named is ScriptedAbstract && depth < 5 && isReady(cast named))
					(cast named : ScriptedAbstract).takenAs(literal, params == null ? null : params.map(absolute), depth + 1);
				else
					null;
			case _: null;
		}
	}

	/** What `calledOf` found the function to be called, or null for a constructor. */
	var calledName:Null<String> = null;

	/** @return The type that what is called belongs to, or null when nothing tells it by its name. */
	function calledOf(callee:Expr, on:Dynamic):Dynamic {
		calledName = null;
		var holder:Dynamic = switch (ExprTools.expr(callee)) {
			case ENew(path, _): typeNamed(path);
			case EIdent('super'): (viewed ?? ownerClass)?.extending;
			case EIdent(id):
				switch (slot(id) == null ? imported(id) : null) {
					case RProperty(from, f):
						calledName = f;
						from;
					case _:
						calledName = id;
						viewed ?? ownerClass;
				}
			case EField({e: EIdent('this' | 'super')}, f):
				calledName = f;
				viewed ?? ownerClass;
			case EField(owner, f):
				calledName = f;
				on == null ? holderOf(owner, f) : declaring(on);
			case _: null;
		}
		return holder is ScriptedTypedef ? (cast holder : ScriptedTypedef).alias : holder;
	}

	/** @return Whether what is called may take something whose type a type parameter stands for, see `evalArguments`. */
	function isGeneric(callee:Expr, on:Dynamic, t:Null<CType>):Bool {
		if (t != null)
			switch (ExprTools.expr(callee)) {
				case EIdent(id) if (id != 'super' && slot(id) == null && enumGiven(t) != null): return true;
				case _:
			}

		var holder:Dynamic = calledOf(callee, on);
		var name:Null<String> = calledName;
		if (holder is ScriptedClass)
			return (cast holder : ScriptedClass).isGeneric || name != null && (cast holder : ScriptedClass).isOpenFunction(name);
		if (holder is ScriptedAbstract)
			return name == null && (cast holder : ScriptedAbstract).params().length > 0;
		return t != null && (holder is ScriptedEnum || Externs.enumOf(holder) != null) && enumGiven(t) != null;
	}

	/** @return What a type gives for the type parameters of an enum of a script or of the library, with full paths, or null when it names none. */
	function enumGiven(t:Null<CType>):Null<Array<CType>> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): enumGiven(inner);
			case CTPath(path, params):
				var name:String = path.length == 1 ? path[0] : path.join('.');
				if (typedefNamed(name) != null)
					enumGiven(behind(t));
				else {
					var named:Dynamic = params == null || params.length == 0 ? null : typeNamed(name);
					named is ScriptedEnum || Externs.enumOf(named) != null ? params.map(absolute) : null;
				}
			case _: null;
		}
	}

	/** @return Whether a name may be a constructor of the enum expected where it stands, which comes before an imported one. */
	inline function mayBeConstructor(id:String):Bool {
		return id.isTypeIdentifier() && slot(id) == null && !isTypeValue(imports.kept(id));
	}

	/**
	 * @param callee What is called.
	 * @param at Which of its arguments.
	 * @param on What a method is called on, once that is known.
	 * @param made The type expected of what the call makes, if one is.
	 * @return The type a script declares that argument with, with full paths, or null.
	 */
	function argumentType(callee:Expr, at:Int, ?on:Dynamic, ?made:CType):Null<CType> {
		var around:Null<ScriptedClass> = viewed ?? ownerClass;

		switch (ExprTools.expr(callee)) {
			case EIdent('super'):
				var base:Dynamic = around?.extending;
				if (!(base is ScriptedClass))
					return settled(takenAt(inheritedType('new'), at));
				return ofBase((cast base : ScriptedClass).argumentType('new', at), cast base, 'new');

			case EIdent(id):
				var l:Null<Variable> = slot(id);
				if (l is LocalFunction)
					return (cast l : LocalFunction).takes(at);
				if (l != null && Shapes.typeOf(l) != null) {
					writtenIn = this;
					return asMine(takenAt(Shapes.typeOf(l), at), id);
				}
				var given:Null<Array<CType>> = TypeParams.any && made != null ? enumGiven(made) : null;
				if (given != null)
					return ofConstructor(made, id, at, given);

				var named:Dynamic = around != null && (around.declares(id) || around.hasMember(id)) ? null : imports.kept(id);
				if (named != null && isTypeValue(named))
					named = imports.kept(id + BESIDE_TYPE) ?? named;
				switch (named) {
					case null:
					case found if (found is Reference):
						switch (cast(found, Reference)) {
							case REnumValue(t, i) if (t is ScriptedEnum):
								return (cast t : ScriptedEnum).argumentType((cast t : ScriptedEnum).constructNames()[i], at);
							case RProperty(holder, f) if (holder is ScriptedClass):
								return (cast holder : ScriptedClass).argumentType(f, at);
							case RProperty(holder, f) if (holder is Class):
								return settled(takenAt(lentType(HaxeType.getClassName(holder), f, [], true) ?? Members.of(cast holder, f, true), at));
							case REnumValue(t, i) if (TypeTools.isEnumType(t)):
								return settled(takenAt(enumMaker(t, HaxeType.getEnumConstructs(t)[i]), at));
							case _:
								return null;
						}
					case _:
				}
				if (made != null && l == null && constructorIn(made, id) != null)
					return settled(takenAt(enumMaker(enumNamed(made), id), at));
				writtenIn = this;
				return asMine(around?.argumentType(id, at), id) ?? settled(takenAt(inheritedType(id), at));

			case ENew(path, _):
				var type:Dynamic = typeNamed(path);
				if (type is ScriptedAbstract) {
					if (!isReady(cast type))
						return null;
					var made:Null<Array<CType>> = classGiven(made, type);
					var t:Null<CType> = (cast type : ScriptedAbstract).impl.argumentType(ScriptedAbstract.CTOR, at);
					return t == null || made == null ? t : TypeParams.filled(t, (cast type : ScriptedAbstract).params(), made);
				}
				if (type is Class)
					return settled(takenAt(hostMaker(cast type, made), at));
				if (!(type is ScriptedClass))
					return null;
				var t:Null<CType> = (cast type : ScriptedClass).argumentType('new', at);
				return TypeParams.isOpen(t) ? TypeParams.seen(t, TypeParams.home(cast type, 'new'), cast type, classGiven(made, cast type)) : t;

			case EParent(inner):
				return argumentType(inner, at, on, made);

			case EFunction(params, _, _, _, _):
				var t:Null<CType> = parameterAt(params, at);
				return t == null ? null : absolute(t);

			case EField({e: EIdent('super')}, f):
				var base:Dynamic = around?.extending;
				var t:Null<CType> = base is ScriptedClass ? ofBase((cast base : ScriptedClass).argumentType(f, at), cast base, f) : null;
				return t ?? settled(takenAt(inheritedType(f), at));

			case EField({e: EIdent('this')}, f):
				writtenIn = this;
				return asMine(around?.argumentType(f, at), f) ?? settled(takenAt(inheritedType(f), at));

			case EField(owner, f):
				var named:Dynamic = on ?? namedBy(owner, f);
				var holder:Dynamic = isHanded(named, f) ? named : declaring(named);
				if (holder is ScriptedEnum) {
					var given:Null<Array<CType>> = TypeParams.any && made != null ? enumGiven(made) : null;
					return given == null ? (cast holder : ScriptedEnum).argumentType(f, at) : ofConstructor(made, f, at, given);
				}
				if (TypeParams.any && Externs.enumOf(holder) != null) {
					var given:Null<Array<CType>> = made == null ? null : enumGiven(made);
					return given == null ? null : ofConstructor(made, f, at, given);
				}
				if (f.isTypeIdentifier() && TypeTools.isEnumType(holder))
					return settled(takenAt(enumMaker(holder, f), at));
				if (holder is ScriptedClass) {
					writtenIn = this;
					return through(owner, (cast holder : ScriptedClass).argumentType(f, at), f, cast holder, on)
						?? settled(takenAt(hostedOn(owner, f, cast holder, on), at));
				}
				var t:Null<CType> = settled(takenAt(calledType(owner, on ?? holder, f), at));
				return t == null ? null : writtenIn.absolute(t);

			case _:
				var t:Null<CType> = takenAt(declaredType(callee), at);
				return t == null ? null : writtenIn.absolute(t);
		}
	}

	/** @return A type that a base of the class this runs for is written with, as it is for the instance. */
	function ofBase(t:Null<CType>, base:ScriptedClass, f:String):Null<CType> {
		return TypeParams.isOpen(t) ? TypeParams.seen(t, TypeParams.home(base, f), ownerClass, typeArgs) : t;
	}

	/** @return What an argument of an enum constructor is declared to be, with what a type gives for type parameters in it. */
	function ofConstructor(t:CType, name:String, at:Int, given:Array<CType>):Null<CType> {
		var named:Dynamic = switch (absolute(t)) {
			case CTPath(['Null'], [CTPath(path, _)]) | CTPath(path, _): typeNamed(path.join('.'));
			case _: null;
		}
		if (!(named is ScriptedEnum)) {
			var lent:Null<EnumDecl> = Externs.enumOf(named);
			var kind:Null<CType> = lent == null ? null : Externs.takenBy(lent, name, at);
			return kind == null ? null : TypeParams.filled(kind, lent.params, given);
		}
		var found:Null<CType> = (cast named : ScriptedEnum).argumentType(name, at);
		return TypeParams.isOpen(found) ? TypeParams.filled(found, @:privateAccess (cast named : ScriptedEnum).decl.params, given) : found;
	}

	/** @return What a type gives for the type parameters of a class or an abstract, with full paths, or null when it is of another one. */
	function classGiven(t:Null<CType>, type:Dynamic):Null<Array<CType>> {
		return t == null ? null : switch (absolute(t)) {
			case CTPath(['Null'], [CTPath(path, params)]) | CTPath(path, params) if (params != null && typeNamed(path.join('.')) == type): params;
			case full:
				var meant:Null<CType> = behind(full);
				meant == null ? null : classGiven(meant, type);
		}
	}

	/** @return What something walked or indexed is declared to hold, with the full path of every type in it, or null. */
	function elementWanted(e:Expr, ?v:Dynamic):Null<CType> {
		var t:Null<CType> = settled(heldType(e, v));
		return t == null ? null : writtenIn.absolute(t);
	}

	/**
	 * @param owner A list or a map as it is written.
	 * @param held It.
	 * @param e What is put into it.
	 * @return What is wanted there. That is nothing for a choice put into a map of an abstract, which Haxe converts as a whole:
	 *         the function that writes to a map is looked for by the type of what is written.
	 */
	function wantedAt(owner:Expr, held:Dynamic, e:Expr):Null<CType> {
		var t:Null<CType> = elementWanted(owner, held);
		return t != null && !(held is Array) && ScriptedAbstract.converting && ExprTools.isChoice(e) && isAbstractType(t) ? null : t;
	}

	/**
	 * @param params What a function takes.
	 * @param at Which of its arguments, where the last parameter may take any number of them.
	 * @return The type that is declared with, or null.
	 */
	public static function parameterAt(params:Array<Argument>, at:Int):Null<CType> {
		var last:Int = params.length - 1;
		if (at > last && (last < 0 || !(params[last].rest == true || isRestType(params[last].t))))
			return null;

		var t:Null<CType> = params[at > last ? last : at].t;
		return isRestType(t) ? elementType(t) : t;
	}

	/**
	 * @param t The type of a function.
	 * @param at Which of its arguments.
	 * @return The type of that, or null.
	 */
	public static function takenAt(t:Null<CType>, at:Int):Null<CType> {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): takenAt(inner, at);
			case CTFun(args, _) if (args.length > 0):
				switch (args[at < args.length ? at : args.length - 1]) {
					case CTNamed(_, last) | last if (isRestType(last)): elementType(last);
					case _ if (at >= args.length): null;
					case CTNamed(name, _) if (Shapes.isUnknown(name)): args[at];
					case CTNamed(_, CTOpt(inner)) | CTNamed(_, inner) | CTOpt(inner): inner;
					case inner: inner;
				}
			case _: null;
		}
	}

	/**
	 * @param owner What a method is called on.
	 * @param f The method.
	 * @return The class of a script declaring its methods, or the enum of a script it names, or null.
	 */
	function holderOf(owner:Expr, f:String):Dynamic {
		return declaring(namedBy(owner, f));
	}

	/**
	 * @param named An object or a type.
	 * @return The class of a script declaring its members, or itself when it is anything else.
	 */
	function declaring(named:Dynamic):Dynamic {
		if (named is ScriptedAbstractValue)
			return (cast named : ScriptedAbstractValue).owner.impl;
		if (named is ScriptedAbstract)
			return isReady(cast named) ? (cast named : ScriptedAbstract).impl : null;
		if (named is IScriptedInstance)
			return @:privateAccess (cast named : IScriptedInstance).__base;
		#if (hxscript_cppia || hxscript_hl)
		if (named != null && environment != null && environment.substituting)
			return (environment.sourceOf(named) : Dynamic) ?? named;
		#end
		return named;
	}

	/**
	 * @param e An expression.
	 * @param behind The name behind the dot that follows it.
	 * @return What the variable it names holds or the type it names, found without evaluating it, or null for any other.
	 */
	function namedBy(e:Expr, behind:String):Dynamic {
		return switch (ExprTools.expr(e)) {
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				l != null ? l.whole() : isValueBefore(id, behind) ? null : imports.kept(id) ?? packageType(id);
			case EField(_, _, _):
				var path:Null<String> = ScriptedClass.dotted(e);
				path == null || !path.isTypeIdentifier() && path.indexOf('.') < 0 ? null : typeNamed(path);
			case _:
				null;
		}
	}

	/**
	 * The slot of a `static var`, which every run of its declaration shares.
	 *
	 * @param declaration The declaration.
	 * @param init Its first value, evaluated the first time only.
	 * @param t Its type.
	 * @return The slot.
	 */
	@:noinline function staticLocal(declaration:Expr, init:Null<Expr>, t:Null<CType>):Variable {
		staticLocals ??= new haxe.ds.ObjectMap();

		var slot:Variable = staticLocals.get(declaration);
		if (slot == null) {
			var v:Dynamic = init == null ? null : expr(init, t);
			slot = bindDeclared(v, t);
			if (t == null && init != null)
				noteFirst(slot, v, init);
			staticLocals.set(declaration, slot);
		}

		return slot;
	}

	/** The slots of the `static var`s that were reached, by declaration; null until there is one. */
	var staticLocals:haxe.ds.ObjectMap<Expr, Variable> = null;

	/**
	 * Resolves a field-access chain (`a.b.c`) as a whole, so a leading run of names can name a type
	 * (or package path) before member access begins. The chain is queued and, once the outermost call
	 * is reached, walked left to right: names resolve against captures/locals/imports or the type
	 * collection, then remaining segments are field accesses.
	 *
	 * @param e The base expression of the chain.
	 * @param f The field being accessed on it.
	 * @param m Whether this is a null-safe (`?.`) access.
	 * @return The resolved value, or null while an inner call defers to the outermost one.
	 */
	function resolveField(e:Expr, f:String, m:Bool = false):Dynamic {
		if (resolveFields.length == 0 && (!isNamed(e) || Inlined.methods != null && hasInlined(e, f) && isValued(e)))
			return fieldOf(e, f, m);
		if (!Shapes.any || resolveFields.length > 0)
			return resolvePath(e, f, m);

		switch (ExprTools.expr(e)) {
			case EField(_, _, _):
				var t:Null<CType> = declaredType(e);
				if (t != null && writtenIn.isAbstractType(t))
					return fieldOf(e, f, m);
			case EIdent(id):
				var l:Null<Variable> = slot(id);
				if (l == null ? hosted != null && hosted.exists(id) : !m && l.r == null && l.a == null && absentIn(e, f, '.') != null)
					return fieldOf(e, f, m);
			case _:
		}

		var v:Dynamic = resolvePath(e, f, m);
		if (v == null || v is AbstractValue)
			return v;

		var t:Null<CType> = declaredType({e: EField(e, f, m), pos: position});
		if (t != null && writtenIn.isAbstractType(t))
			return writtenIn.asKept(writtenIn.lying(v, t), t);
		if (Reflect.isFunction(v))
			noteFunction(v, t ?? methodValue(e, null, f));
		return v;
	}

	/** @return Whether a chain of names leads to a value for sure, or to a type at most in its first name. */
	function isValued(e:Expr):Bool {
		return switch (ExprTools.expr(e)) {
			case EIdent(id): id == 'this' || slot(id) != null;
			case _: !startsAtPackage(e);
		}
	}

	/** @return Whether an expression is a name or a chain of names, which may lead to a type. */
	static function isNamed(e:Expr):Bool {
		return switch (e.e) {
			case EIdent(_): true;
			case EField(owner, _, _): isNamed(owner);
			case _: false;
		}
	}

	/**
	 * Reads a field of what an expression gives.
	 *
	 * @param e The expression, which is no chain of names.
	 * @param f The field.
	 * @param m Whether the access is null-safe.
	 * @return The value.
	 */
	function fieldOf(e:Expr, f:String, m:Bool):Dynamic {
		var o:Dynamic = expr(e);
		if (m)
			cut = o == null;
		if (o == null && !m)
			o = absentIn(e, f, '.');
		if (o == null) {
			var alone:Dynamic = m ? null : aloneIn(e, f, 'get_$f');
			if (alone != null)
				return asRead(ask(null, alone, [null]), declaredType({e: EField(e, f, m), pos: position}));
			var extension:Dynamic = m ? null : extensionValue(null, f, e);
			if (extension != null)
				return extension;
			if (!m && Config.strictNullAccess)
				error(ENullAccess(f));
			return null;
		}

		var v:Dynamic = fromType(o, f, m, e);
		if (!Shapes.any || v == null || v is AbstractValue)
			return v;

		var t:Null<CType> = placeType(o, {e: EField(e, f, m), pos: position});
		if (t == null && Reflect.isFunction(v))
			noteFunction(v, methodValue(e, o, f));
		return asRead(t != null && writtenIn.isAbstractType(t) ? writtenIn.lying(v, t) : v, t);
	}

	/**
	 * Notes of what type a function is that is taken as a value, where values of abstracts are among what it takes or answers.
	 *
	 * @param v The function.
	 * @param t Its type, as `writtenIn` reads it, or null.
	 */
	function noteFunction(v:Dynamic, t:Null<CType>):Void {
		if (t == null || TypeParams.mentions(t) || !writtenIn.holdsAbstracts(t))
			return;
		Shapes.note(v, writtenIn.absolute(t));
	}

	/** @return The type of a method taken as a value, with full paths, also when it mentions type parameters, or null. */
	function openValue(e:Expr):Null<CType> {
		var t:Null<CType> = switch (ExprTools.expr(e)) {
			case EField(owner, f): methodValue(owner, null, f);
			case EIdent(id) if (slot(id) == null): switch (imported(id)) {
					case RProperty(holder, f): methodOf(holder, f);
					case _: asMine((viewed ?? ownerClass)?.methodType(id), id);
				}
			case _: null;
		}
		return t == null ? null : writtenIn.absolute(t);
	}

	/** @return The type of a static function of a class of a script or of the library, with full paths, or null. */
	function methodOf(holder:Dynamic, f:String):Null<CType> {
		writtenIn = this;
		return holder is ScriptedClass ? (cast holder : ScriptedClass).methodType(f) : holder is Class ? lentType(HaxeType.getClassName(holder), f, [], true) : null;
	}

	/**
	 * @param owner What a method is of, as it is written.
	 * @param on That itself, where it is known.
	 * @param f The method.
	 * @return Its type there, as `writtenIn` reads it, or null when nothing here knows it.
	 */
	function methodValue(owner:Expr, on:Dynamic, f:String):Null<CType> {
		on ??= namedBy(owner, f);
		var holder:Dynamic = on is AbstractValue || on is ScriptedAbstract ? null : declaring(on);
		if (on == null)
			switch (declaredType(owner)) {
				case CTPath(['Null'], [CTPath(path, _)]) | CTPath(path, _): holder = writtenIn.typeNamed(path.join('.'));
				case _:
			}

		if (!(holder is ScriptedClass))
			return calledType(owner, on, f);

		var from:ScriptedClass = cast holder;
		var t:Null<CType> = f == 'new' ? CTFun([for (at in 0...from.takes(f)) from.argumentType(f, at) ?? CTPath(['Dynamic'], null)], CTPath(from.path.split('.'), null)) : from.methodType(f);
		writtenIn = this;
		return t == null ? null : through(owner, t, f, from, on);
	}

	/** How often any `using` was named or dropped, which tells whether what was found out about them still holds. */
	static var usingsAt:Int = 0;

	/** Under a name the type whose function a `using` brings for anything, or null for none, as it was found out at `anythingAt`. */
	var takingAnything:Null<Map<String, Dynamic>> = null;

	/** What `usingsAt` was then. */
	var anythingAt:Int = -1;

	/**
	 * Haxe asks what a `using` brings for anything before a value that is declared `Dynamic`.
	 *
	 * @param from A value as it is written, or null where nothing says.
	 * @param f The name of a function.
	 * @return The type that brings it for that value, or null where the value itself comes first.
	 */
	function broughtFirst(from:Null<Expr>, f:String):Dynamic {
		if (from == null || usings.length == 0 && (outer == null || outer.usings.length == 0))
			return null;
		if (takingAnything == null || anythingAt != usingsAt) {
			takingAnything = new Map();
			anythingAt = usingsAt;
		}

		if (!takingAnything.exists(f))
			takingAnything.set(f, telling().takingAnything(f));
		var by:Dynamic = takingAnything.get(f);
		return by != null && Origin.isUntyped(typeTold(from)) ? by : null;
	}

	/** Whether the last `?.` evaluated found null, which is what everything after it in the same chain answers then. */
	var cut:Bool = false;

	/** @return Whether there is a `?.` in a chain of accesses and calls. */
	static function isSafe(e:Expr):Bool {
		return switch (e.e) {
			case EField(owner, _, m): m || isSafe(owner);
			case ECall(callee, _): isSafe(callee);
			case EArray(owner, _): isSafe(owner);
			case EMeta(_, _, inner): isSafe(inner);
			case _: false;
		}
	}

	/**
	 * Resolves a dotted access, see `resolveField`.
	 *
	 * @param e The receiver.
	 * @param f The field.
	 * @param m Whether it is null-safe.
	 * @return The value.
	 */
	function resolvePath(e:Expr, f:String, m:Bool):Dynamic {
		if (m && resolveFields.length == 0) {
			var base:Dynamic = expr(e);
			cut = base == null;
			return cut ? null : fromType(base, f, true, e);
		}

		final canResolve = (resolveFields.length == 0);

		if (canResolve) {
			switch (ExprTools.expr(e)) {
				case EIdent(id):
					var base:Dynamic = null;
					var l:Variable = slot(id);
					if (l != null) {
						base = readLocal(l, id);
						if (l is CaughtVariable && base != null && CaughtVariable.answers(f))
							base = raisedAround(e, base, f);
					} else if (hosted != null && hosted.exists(id)) {
						base = readMember(parent, id);
					} else {
						var found:Dynamic = imports.kept(id);
						if (found == null)
							found = variables.kept(id);
						else if (besideType && isTypeValue(found))
							found = typeBefore(e, f) ?? imports.kept(id + BESIDE_TYPE) ?? found;
						if (found != null)
							base = resolveMirror(found);
					}

					/**
					 * Through `fromType`, because an import answered here may be an enum and a
					 * constructor of one reads like a static without being one. This is the short
					 * path, taken whenever a chain's first segment is a name already in scope, and it
					 * answered by reflection alone: `haxe.ds.Option.None` is resolved segment by
					 * segment and was built, `Option.None` after importing it came through here and
					 * was not.
					 *
					 * On HashLink that was a null where the constructor belonged, with nothing said
					 * about it. `Option.Some(3)` was right throughout, being a call rather than a
					 * read, which is what made it look like a problem with the name.
					 */
					if (base != null)
						return fromType(base, f, m, e) ?? nestedType(base, id, f);

					var extension:Dynamic = l == null ? null : extensionValue(null, f, e);
					if (extension != null)
						return extension;
				default:
			}
		}

		resolveFields.unshift(m ? RMaybe(f) : RNormal(f));
		switch (ExprTools.expr(e)) {
			case EIdent(id):
				resolveFields.unshift(RNormal(id));
			case EField(_, _, _):
				expr(e);
			default:
				resolveFields.unshift(RExpr(e));
		}

		if (!canResolve)
			return null;

		var __tempResolveFields:Array<Resolve> = resolveFields;
		resolveFields = [];

		var got:Dynamic = null,
			gotType:TypeInfo = null,
			namedHolder:Dynamic = null,
			unknown:Null<String> = null;

		/**
		 * Whether `got` holds a value rather than a path still being resolved. A null value is then an
		 * object with no fields, not a prefix of a longer type name. Without `Config.strictNullAccess`,
		 * `h.kept` with `h` null is still looked up as a type called `h.kept`, finds nothing, and reads
		 * as null, which scripts rely on.
		 */
		var valued:Bool = false;

		var fullProp:String = '';
		var last:Int = __tempResolveFields.length - 1;
		for (i => prop in __tempResolveFields) {
			var field:String, maybe:Bool;

			switch (prop) {
				case RNormal(f):
					field = f;
					maybe = false;
				case RMaybe(f):
					field = f;
					maybe = true;
				case RExpr(e):
					got = expr(e);
					valued = true;
					continue;
			}

			if (got == null && valued && i == last && !maybe) {
				var extension:Dynamic = extensionValue(null, field, e);
				if (extension != null)
					return extension;
			}

			if (got == null && valued && Config.strictNullAccess) {
				if (maybe)
					return null;
				error(ENullAccess(field));
			}

			if (got == null) {
				fullProp = (fullProp.length == 0 ? field : '$fullProp.$field');

				if (i == 0) {
					if (slot(field) != null) {
						got = getLocal(field);
						valued = true;
					} else if (isResolvable(field)) {
						got = besideType ? ahead(field, __tempResolveFields[1]) : resolve(field);
						valued = true;
					} else if (field == 'std' && __tempResolveFields.length > 1) {
						/** `std.Type` and `std.haxe.Json` name what is outside any package, whatever else has the name here. */
						fullProp = '';
						continue;
					} else {
						unknown = field;
					}

					if (got != null || (valued && Config.strictNullAccess))
						continue;
				}

				var info = (TypeCollection.main.fromPath(fullProp) ?? environment?.types.fromPath(fullProp));

				if (info != null) {
					unknown = null;
					gotType = info[0];

					if (i == __tempResolveFields.length - 1)
						got = gotType.resolve(environment);
				} else if (gotType != null) {
					var t = gotType.resolve(environment);
					got = fromType(t, field, maybe);
					valued = true;
				} else if (namedHolder != null) {
					got = fromType(namedHolder, field, maybe);
					valued = true;
				} else {
					/**
					 * A fully-qualified path the index does not carry, resolved by name.
					 *
					 * Writing `haxe.Json.stringify(o)` with no import is ordinary Haxe and was an
					 * `Unknown identifier: haxe` here, because the only paths a chain could be
					 * resolved by were the ones some macro had put in the index. The runtime knows
					 * about a great many more, and asking it is what the compiled backends already
					 * did, so this is also what stops the two disagreeing about which types exist.
					 *
					 * Held rather than used, exactly as a type found in the index is, so that a
					 * longer path still gets its turn: `haxe.ds.Option` resolving does not settle
					 * whether `haxe.ds.Option.None` is a longer type name or a field of that one.
					 *
					 * Last, and only once nothing else has answered, so it costs nothing on the path
					 * a resolvable name already takes.
					 */
					var named:Dynamic = typeNamed(fullProp);

					if (named != null) {
						unknown = null;

						if (i == __tempResolveFields.length - 1)
							got = named;
						else
							namedHolder = named;
					}
				}
			} else {
				/**
				 * Through `fromType`, because what a chain has already resolved may be an enum, and a
				 * constructor of one reads like a static without being one. `haxe.ds.Option.None` was
				 * built and `Option.None` after importing it was not: the first is a path resolved
				 * segment by segment, the second an import answered whole, and only the first reached
				 * the question that builds the value.
				 *
				 * On HashLink that showed as a null where the constructor belonged, with nothing said
				 * about it. `Option.Some(3)` was right throughout, being a call rather than a read,
				 * which is what made it look like a problem with the name.
				 */
				got = fromType(got, field, maybe, i == last ? e : null) ?? (i == 1 ? nestedType(got, fullProp, field) : null);
			}
		}

		if (unknown != null) {
			got = borrowed(unknown);
			if (got == null)
				error(EUnknownVariable(unknown));

			got = resolveMirror(got);
			for (i in 1...__tempResolveFields.length)
				switch (__tempResolveFields[i]) {
					case RNormal(field): got = fromType(got, field, false);
					case RMaybe(field): got = fromType(got, field, true);
					case RExpr(_):
				}
		}

		return got;
	}

	/**
	 * Finds a type written after the module it is in, which has a type of its own name as well.
	 *
	 * @param holder What the first name stands for.
	 * @param module The first name.
	 * @param name The second, which `holder` has no value for.
	 * @return The type, or null when it is none.
	 */
	function nestedType(holder:Dynamic, module:String, name:String):Dynamic {
		if (!module.isTypeIdentifier() || !name.isTypeIdentifier() || slot(module) != null)
			return null;

		return (holder is IScriptedType || TypeTools.isClass(holder) || TypeTools.isEnumType(holder)) ? typeNamed('$module.$name') : null;
	}

	/**
	 * Finds a metadata entry among the metas gathered for the current declaration.
	 *
	 * @param name The metadata name (e.g. `:bypassAccessor`).
	 * @return The entry, or null if absent.
	 */
	inline function getMeta(name:String):MetadataEntry {
		var entry:MetadataEntry = null;

		for (meta in metas) {
			if (meta.name == name) {
				entry = meta;
				break;
			}
		}

		return entry;
	}

	/**
	 * Whether a value matches a `switch` pattern value, including structural enum equality (scripted
	 * and native).
	 *
	 * @param v The value being switched on.
	 * @param with The pattern value.
	 * @return True if they match.
	 */
	public static function matchValues(v:Dynamic, with:Dynamic):Bool {
		v = AbstractTools.underlying(v);
		with = AbstractTools.underlying(with);

		#if (hxscript_cppia || hxscript_hl)
		if (v is IScriptedType || with is IScriptedType)
			return Type.inForce(v) == Type.inForce(with) || Lending.areOne(v, with);
		#end

		if (asNumbers(v, with) ? (v : Float) == (with : Float) : Type.isSame(v, with)) {
			return true;
		} else if (v is ICustomEnumValueType || with is ICustomEnumValueType) {
			return Type.enumEq(v, with);
		} else if (Reflect.isEnumValue(v) && Type.getEnum(v) != null && Type.getEnum(with) != null) {
			return Type.enumEq(v, with);
		}

		return Lending.areOne(v, with);
	}

	/**
	 * Whether a value satisfies a type annotation, without coercing it or raising an error.
	 *
	 * This is the test `tryCast` makes, separated out so a structural shape can be checked field by
	 * field: `tryCast` reports which field is wrong and throws, while a plain `is` only needs the
	 * yes or no. Outside typed mode nothing is checked, matching `tryCast`.
	 *
	 * @param v The value to test.
	 * @param t The annotation to test it against.
	 * @param looked The structures it is in, or null.
	 * @return True if the value satisfies the annotation.
	 */
	public function matchesType(v:Dynamic, t:CType, ?looked:Looked):Bool {
		return !Config.typedMode || isOf(v, t, looked);
	}

	/** @return Whether a value is a number or a truth value that becomes what a part of a structure is declared as when that is read. */
	public function isReadAs(v:Dynamic, t:CType):Bool {
		return #if target.static Numbers.isConvertible(v) && emptyOf(Origin.solid(t)) != null #else false #end;
	}

	/**
	 * Whether a value is of a type, whatever `Config.typedMode` says.
	 *
	 * @param v The value.
	 * @param t The type, or null, which matches anything.
	 * @param looked The structures it is in, or null.
	 * @return Whether it is, a null being of every type.
	 */
	public function isOf(v:Dynamic, t:Null<CType>, ?looked:Looked):Bool {
		switch (t) {
			case null:
				return true;
			case CTParent(inner):
				return isOf(v, inner, looked);
			case CTOpt(inner):
				return v == null || isOf(v, inner, looked);
			case CTPath(['Null'], params) if (params != null && params.length > 0):
				return v == null || isOf(v, params[0], looked);
			case CTIntersect(types):
				for (part in types)
					if (!isOf(v, part, looked))
						return false;
				return true;
			case CTAnon(fields):
				if (v == null)
					return true;
				if (!TypeTools.isPlain(v)) {
					for (f in fields)
						if (!ExprTools.isOptionalField(f) && !TypeTools.answers(v, f.name))
							return false;
					return true;
				}
				if (looked != null && !looked.enter(v, fields))
					return true;
				for (f in fields) {
					if (!TypeTools.answers(v, f.name)) {
						if (ExprTools.isOptionalField(f))
							continue;
						return false;
					}
					var held:Dynamic = Reflect.kept(v, f.name);
					if (looked == null && isHolding(held))
						looked = new Looked(v, fields);
					if (!isOf(held, f.t, looked) && (looked?.isReading != true || !isReadAs(held, f.t)))
						return false;
				}
				looked?.leave();
				return true;
			case CTFun(_, _):
				return v == null || Reflect.isFunction(v);
			case CTPath(p, _):
				if (v == null)
					return true;

				var path:String = (p.length == 1 ? p[0] : p.join('.'));
				switch (path) {
					case 'Dynamic' | 'Any' | 'Void' | 'Class' | 'Enum':
						return true;
					case 'Int':
						return Std.isOfType(v, Int);
					case 'Float':
						return Std.isOfType(v, Float);
					case 'Bool':
						return Std.isOfType(v, Bool);
					case 'String':
						return Std.isOfType(v, String);
					case 'Map' | 'IMap':
						return v is IMap;
					case 'EnumValue':
						return Reflect.isEnumValue(v);
					case 'haxe.Constraints.Function' | 'haxe.Function':
						return Reflect.isFunction(v);
					default:
				}

				var rt:Dynamic = typeNamed(path);
				if (rt == null) {
					var info = TypeCollection.main.fromPath(path);
					if (info != null)
						rt = info[0].compilePath().resolve();
				}

				if (rt == null)
					return !isPosInfos(t) || AbstractTools.isStructure(v) && TypeTools.answers(v, 'lineNumber');

				if (rt is ScriptedAbstract) {
					var kind:ScriptedAbstract = cast rt;
					return isValueOf(kind, v) || (!(v is AbstractValue) && isReady(kind) && (kind.accepts(v) || isOf(v, kind.underlying, looked)));
				}

				if (rt is ScriptedTypedef) {
					var td:ScriptedTypedef = cast rt;
					return !td.structural || td.structFields == null || td.matchesStructure(v, looked);
				}

				if (rt is Class || rt is ScriptedClass || rt is ScriptedInterface || rt is Enum || rt is ScriptedEnum)
					return Std.isOfType(v, rt);

				return true;
			default:
				return true;
		}
	}

	/**
	 * Checks a non-null value against a core type in typed mode, coercing where Haxe allows it
	 * implicitly. Split out of `tryCast` so the fast path and the general path share one definition.
	 *
	 * @param e The value to check.
	 * @param path The core type name.
	 * @return The value, widened to `Float` where that is the implicit conversion.
	 * @throws InterpException If the value is not of that type.
	 */
	function castCoreType(e:Dynamic, path:String):Dynamic {
		switch (path) {
			case 'Int':
				if (Numbers.kind(e) == Numbers.INT)
					return e;
				if (Std.isOfType(e, Int))
					return Std.int(e);
				if (Numbers.isConvertible(e) && (isUnchecked() || isBareGiven()))
					return Numbers.toInt(e);
				return error(ECustom('${AbstractTools.resolveName(e)} should be Int'));
			case 'Float':
				if (Numbers.kind(e) == Numbers.FLOAT)
					return Numbers.widened(e);
				if (Std.isOfType(e, Int))
					return (e : Int) + 0.0;
				if (Std.isOfType(e, Float))
					return e;
				if (Numbers.isConvertible(e) && (isUnchecked() || isBareGiven()))
					return Numbers.toFloat(e);
				return error(ECustom('${AbstractTools.resolveName(e)} should be Float'));
			case 'Bool':
				if (Std.isOfType(e, Bool))
					return e;
				if (Numbers.isConvertible(e) && (isUnchecked() || isBareGiven()))
					return Numbers.toBool(e);
				return error(ECustom('${AbstractTools.resolveName(e)} should be Bool'));
			case 'String':
				if (Std.isOfType(e, String))
					return e;
				if (isUnchecked())
					return textOf(e);
				return error(ECustom('${AbstractTools.resolveName(e)} should be String'));
			default:
				if (e is IMap)
					return e;
				return error(ECustom('${AbstractTools.resolveName(e)} should be Map'));
		}
	}

	/**
	 * Builds the slot for an annotated binding: applies the declared type, boxes an abstract, and records the
	 * type so later writes are checked against it.
	 *
	 * @param v The evaluated initial value.
	 * @param t The declared type, or null when the binding is unannotated.
	 * @return The slot to store.
	 */
	public function bindDeclared(v:Dynamic, ?t:CType):Variable {
		if (t != null)
			v = tryCast(v, t);

		var l:Variable = (AbstractTools.isAbstract(v) ? {ref: v.__a, a: v} : {ref: v});
		if (t != null)
			l.t = t;
		return l;
	}

	/**
	 * @param v What a method is called on.
	 * @param t What an extension of that name takes first.
	 * @return Whether it takes that value.
	 */
	function receives(v:Dynamic, t:CType):Bool {
		if (v == null)
			return true;
		if (!typeMatches(v, t))
			return false;

		return switch (t) {
			case CTParent(inner) | CTOpt(inner) | CTPath(['Null'], [inner]): receives(v, inner);
			case CTPath(['Float'], _): v is Float;
			case CTAnon(fields):
				for (field in fields)
					if (!ExprTools.isOptionalField(field) && TypeTools.lacks(v, field.name))
						return false;
				true;
			case CTPath(path, _):
				var named:Dynamic = typeNamed(path.join('.'));
				var stands:Null<CType> = named is ScriptedTypedef ? (cast named : ScriptedTypedef).stands : null;
				stands == null || (cast named : ScriptedTypedef).checker.receives(v, stands);
			case _: true;
		}
	}

	/**
	 * Whether a value satisfies a declared type, without throwing.
	 *
	 * @param v The value to test.
	 * @param t The declared type, or null (which matches anything).
	 * @return Whether `v` would pass `tryCast` against `t`.
	 */
	function typeMatches(v:Dynamic, ?t:CType):Bool {
		if (t == null || v == null)
			return true;
		try {
			tryCast(v, t);
			return true;
		} catch (_:Dynamic)
			return false;
	}

	/**
	 * Coerces a value to a declared type, or throws if it cannot hold it.
	 *
	 * This is the single enforcement point for typed mode: annotations, arguments, returns, `cast`
	 * and abstract boxing all arrive here, and `typeMatches` is the same test without the throw, so
	 * checking a type and enforcing one cannot drift apart.
	 *
	 * @param e The value to coerce.
	 * @param type The declared type, or null to accept anything.
	 * @return The value, boxed or widened where the type requires it.
	 */
	/** The declared type needs the full walk, which is everything `castPlan` does not shortcut. */
	static inline var CAST_SLOW:Int = 0;

	/** It names something that takes any value as it is. */
	static inline var CAST_PASS:Int = 1;

	/** It names `Int`. */
	static inline var CAST_INT:Int = 2;

	/** It names `Float`, which an `Int` widens into. */
	static inline var CAST_FLOAT:Int = 3;

	/** It names `Bool`. */
	static inline var CAST_BOOL:Int = 4;

	/** It names `String`. */
	static inline var CAST_STRING:Int = 5;

	/** It names `Map` or `IMap`. */
	static inline var CAST_MAP:Int = 6;

	/**
	 * Enforces a slot's declared type on a value, remembering how rather than working it out again.
	 *
	 * **A typed write was paying a map miss for its own annotation.** `tryCast` resolves the written
	 * name against `imports` on every store, to see whether an import shadows it, and for `Int` or
	 * `String` that is a miss every time. Skipping the whole of `tryCast` measured `varTyped` at 106ms
	 * against 64, and `varTypedObj` at 117 against 61, so it is the entire cost of annotating a
	 * variable.
	 *
	 * What makes remembering sound is that the answer only depends on the annotation, which cannot
	 * change, and on the import table, which can. `Bindings.stamp` moves whenever that table or
	 * anything it falls back to does, so a plan is used only while it is still true and worked out
	 * again when it is not.
	 *
	 * The plan is an integer rather than the written name, so the test a core type really is costs an
	 * integer switch instead of a chain of string comparisons.
	 *
	 * @param l The slot being written.
	 * @param v The value.
	 * @return The value as its declared type takes it.
	 */
	function enforce(l:Variable, v:Dynamic):Dynamic {
		var now:Int = imports.stamp();

		if ((l.castState >>> 3) != now || l.castState < 0)
			l.castState = (now << 3) | planCast(l);

		var plan:Int = l.castState & 7;
		if (plan == CAST_INT && Numbers.kind(v) == Numbers.INT)
			return v;

		/**
		 * A boxed abstract takes neither shortcut, because `tryCast` reaches for its underlying value
		 * before doing anything else with it and that is not a decision the annotation can carry.
		 */
		if (!(v is AbstractValue)) {
			if (v == null && ScriptedAbstract.converting) {
				var made:Dynamic = ofNothing(l.t);
				if (made != null)
					return made;
			}

			if (plan == CAST_PASS)
				return v;

			if (plan != CAST_SLOW) {
				if (!Config.typedMode)
					return v;
				if (v == null)
					return filled(l.t);

				/**
				 * The test a core type really is, and no string anywhere. `castCoreType` decides which
				 * type it was asked about by comparing the name, which is a chain of string compares on
				 * hxcpp and was most of what a typed write cost. It is still what builds the complaint,
				 * since that path is not the hot one.
				 */
				switch (plan) {
					case CAST_INT:
						if (Numbers.kind(v) == Numbers.INT)
							return v;
					case CAST_FLOAT:
						var kind:Int = Numbers.kind(v);
						if (kind == Numbers.FLOAT)
							return Numbers.widened(v);
						if (kind == Numbers.INT)
							return (v : Int) + 0.0;
					case CAST_BOOL:
						if (v is Bool)
							return v;
					case CAST_STRING:
						if (v is String)
							return v;
					case _:
						if (v is AnyMap)
							settle(v, l.t);
						if (v is IMap)
							return v;
				}

				return castCoreType(v, CORE_NAMES[plan]);
			}
		}

		return tryCast(v, l.t);
	}

	/**
	 * Works out how a slot's declared type enforces itself, against the import table as it stands.
	 *
	 * Only a plain one-segment name is shortcut, which is what `var x:Int` and `var s:String` are.
	 * Anything wrapped, parameterised or dotted keeps the full walk, so the shortcut can only ever be
	 * taken for the shapes it was checked against.
	 *
	 * @param l The slot.
	 * @return Its plan.
	 */
	function planCast(l:Variable):Int {
		switch (l.t) {
			case CTPath(p, _) if (p.length == 1):
				var path:String = p[0];

				/** Something imported under that name is what `tryCast` prefers, so leave it to it. */
				if (imports.kept(path) != null)
					return CAST_SLOW;

				return switch (path) {
					case 'Dynamic' | 'Any' | 'Void' | 'Class' | 'Enum': CAST_PASS;
					case 'Int': CAST_INT;
					case 'Float': CAST_FLOAT;
					case 'Bool': CAST_BOOL;
					case 'String': CAST_STRING;
					case 'Map' | 'IMap': CAST_MAP;
					default: CAST_SLOW;
				}

			case _:
				return CAST_SLOW;
		}
	}

	/**
	 * What the instance's own class imports under a type name an ancestor's module gives no meaning to.
	 *
	 * @param path The type as written.
	 * @return The type, or null when the names seen are the instance's own class's or its module has none.
	 */
	inline function outerType(path:String):Dynamic {
		return (outer == null || packageType(path) != null) ? null : outer.imports.kept(path);
	}

	/** @return A value as the type a typedef stands for takes it. */
	function throughTypedef(e:Dynamic, t:ScriptedTypedef):Dynamic {
		return t.checker.tryCast(e, t.stands);
	}

	/** Tells a map made without a type which one it is, when the type of a place it is put into does. */
	inline function settle(v:Dynamic, t:CType):Void {
		var map:AnyMap = cast v;
		if (map.made() == null)
			map.settle(emptyMap(t));
	}

	/** The name each core-type plan stands for, for the complaint when a value is not one. */
	static var CORE_NAMES:Array<String> = ['', '', 'Int', 'Float', 'Bool', 'String', 'Map'];

	/** @return A value of an abstract where a type that is none is wanted: by the way out of it Haxe finds, else what lies underneath. */
	function leftFor(e:AbstractValue, t:CType):Dynamic {
		if (keepsBoxes(t))
			return e;
		if (isDynamicType(t))
			return e is ScriptedAbstractValue && !isAnyType(t) ? (cast e : ScriptedAbstractValue).asDynamic() : AbstractTools.underlying(e);

		var made:Dynamic = e is ScriptedAbstractValue ? AbstractTools.leave(cast e, absolute(t), this) : AbstractTools.NOWHERE;
		return AbstractTools.underlying(made == AbstractTools.NOWHERE ? e : made);
	}

	/**
	 * @param e A value.
	 * @param t A type that only the first use of its place told.
	 * @return The value as that, or as it is where it is nothing of that, which Haxe would refuse.
	 */
	function asLearned(e:Dynamic, t:CType):Dynamic {
		var made:Dynamic = try tryCast(e, t) catch (failure:InterpException) e;
		if (!(made is ScriptedAbstractValue) || (e is ScriptedAbstractValue && (cast e : ScriptedAbstractValue).owner == (cast made : ScriptedAbstractValue).owner))
			return made;

		var box:ScriptedAbstractValue = cast made;
		return box.owner.isOver(box.boxed) ? made : e;
	}

	function tryCast(e:Dynamic, ?type):Dynamic {
		if (e == null && type != null && ScriptedAbstract.converting) {
			var made:Dynamic = ofNothing(type);
			if (made != null)
				return made;
		}

		switch (type) {
			case null:
				return e;
			case CTNamed(name, inner) if (Shapes.isUnknown(name)):
				return e is AbstractValue || !isUnchecked() ? asLearned(e, inner) : tryCast(e, inner);
			case CTNamed(LEAVES, inner):
				return e is AbstractValue ? leftFor(cast e, inner) : e;
			case CTParent(inner) | CTNamed(_, inner):
				return tryCast(e, inner);
			case CTOpt(inner):
				return (e == null) ? e : tryCast(e, inner);
			case CTPath(['Null'], params) if (params != null && params.length > 0):
				return (e == null) ? e : tryCast(e, params[0]);
			case CTIntersect(types):
				for (part in types)
					e = tryCast(e, part);
				return e;
			case CTPath(['Dynamic'], [CTNamed(_, by)]):
				return e == null || e is AbstractValue || by.match(CTPath(['Dynamic'], _)) ? e : (madeOf(e, by) : Dynamic) ?? e;
			case CTPath(p, params):
				var path:String = (p.length == 1 ? p[0] : p.join('.'));
				var t:Dynamic = meant(imports.kept(path));

				if ((path == 'Dynamic' || path == 'Any') && !(t is IScriptedType))
					return e is ScriptedAbstractValue && path == 'Dynamic' ? (cast e : ScriptedAbstractValue).asDynamic() : AbstractTools.underlying(e);

				if (t == null) {
					if (!(e is AbstractValue)) {
						switch (path) {
							case 'Dynamic' | 'Any' | 'Void' | 'Class' | 'Enum':
								return e;
							case 'Int' | 'Float' | 'Bool' | 'String' | 'Map' | 'IMap':
								if (!Config.typedMode)
									return e;
								if (e is AnyMap)
									settle(e, type);
								return e == null ? filled(type) : Origin.isPart(type) && Numbers.kind(e) == Numbers.INT ? e : castCoreType(e, path);
							default:
						}
					}

					t = typeNamed(path);
					if (t == null) {
						var info = TypeCollection.main.fromPath(path);
						if (info != null)
							t = info[0].compilePath().resolve();
					}
				}

				if (t is ScriptedTypedef && (cast t : ScriptedTypedef).stands != null) {
					var full:Null<CType> = params == null || params.length == 0 ? null : (cast t : ScriptedTypedef).meaning(params.map(absolute));
					return full == null ? throughTypedef(e, cast t) : tryCast(e, full);
				}

				if (t is ScriptedAbstract) {
					var named:ScriptedAbstract = cast t;
					if (!isReady(named))
						ready(named);

					if (e == null)
						return emptied(type);
					var given:Null<Array<CType>> = givenIn(type, named);
					var made:ScriptedAbstractValue = null;
					var from:Null<CType> = named.isMade() || named.isChoosing() ? sourceType(type) : null;
					var isAny:Bool = !(e is AbstractValue) && named.isMade() && isFromAny(from);
					if (isAny || !(e is AbstractValue) && isUnchecked()) {
						made = isAny || isBareCast() ? named.taking(e, given) : named.fromAny(e, given);
					} else if (named.isChoosing()) {
						made = named.fromValue(e, given, shownBy(e, from), isLiteral());
					} else {
						made = named.fromValue(e, given);
					}
					return made.given != null ? made : made.give(given);
				}

				if (e is ScriptedAbstractValue) {
					var made:Dynamic = AbstractTools.leave(cast e, absolute(type), this);
					if (made != AbstractTools.NOWHERE)
						e = AbstractTools.underlying(made);
				}

				if (e is AbstractValue && TypeTools.isClass(t)) {
					var r:Dynamic = (cast e : AbstractValue).resolveTo(Type.getClassName(t));
					if (r != null)
						return r;
					var held:Dynamic = AbstractTools.underlying(e);
					if (!isOf(held, type))
						throw 'Can\'t cast ${AbstractTools.resolveName(e)} to $path';
					return held;
				}

				if (!Config.typedMode)
					return e;
				if (e == null)
					return filled(type);

				switch (path) {
					case 'Dynamic' | 'Any' | 'Void' | 'Class' | 'Enum':
						return e;
					case 'Int' | 'Float' | 'Bool' | 'String' | 'Map' | 'IMap':
						if (e is AbstractValue) {
							var held:Dynamic = AbstractTools.underlying(e);
							if (held == null || isOf(held, type))
								return castCoreType(held, path);
						}
						return Origin.isPart(type) && Numbers.kind(e) == Numbers.INT ? e : castCoreType(e, path);
					default:
						if (t == null)
							return e;
						if (e is AbstractValue)
							e = AbstractTools.underlying(e);
						if (t is ScriptedTypedef) {
							var td:ScriptedTypedef = cast t;
							if (td.structural && td.structFields != null && !td.matchesStructure(e) && !isUnchecked() && !isDeclaredAs(e, type)
								&& !td.matchesStructure(e, new Looked(null, null, true)))
								return error(ECustom('${AbstractTools.resolveName(e)} should be $path'));
							return e;
						}
						if ((t is Class
							|| t is ScriptedClass
							|| t is ScriptedInterface
							|| t is Enum
							|| t is ScriptedEnum)
							&& !Std.isOfType(e, t)) {
							if (StructInit.any && t is ScriptedClass && StructInit.isOn(cast t) && AbstractTools.isStructure(e))
								return StructInit.made(cast t, e, this);
							var meant:Dynamic = e is ICustomEnumValueType || HaxeReflect.isEnumValue(e) ? remade(e, t) : null;
							return meant ?? error(ECustom('${AbstractTools.resolveName(e)} should be ${hxscript.error.Hint.typeName(t)}'));
						}
						return e;
				}
			case CTAnon(fields):
				if (e is AbstractValue)
					e = leftFor(e, type);
				if (!Config.typedMode || e == null)
					return e;
				if (!TypeTools.isPlain(e)) {
					for (f in fields)
						if (!ExprTools.isOptionalField(f) && !TypeTools.answers(e, f.name))
							return isUnchecked() || isDeclaredAs(e, type) ? e : error(ECustom('${AbstractTools.resolveName(e)} should have field ${f.name}'));
					return e;
				}
				for (f in fields) {
					if (!TypeTools.answers(e, f.name)) {
						if (ExprTools.isOptionalField(f))
							continue;
						if (isUnchecked() || isDeclaredAs(e, type))
							return e;
						return error(ECustom('${AbstractTools.resolveName(e)} should have field ${f.name}'));
					}
					var held:Dynamic = Reflect.kept(e, f.name);
					if (!matchesType(held, f.t) && !isReadAs(held, f.t) && !matchesType(held, f.t, new Looked(null, null, true)))
						return isUnchecked() || isDeclaredAs(e, type) ? e :
							error(ECustom('field ${f.name} of ${AbstractTools.resolveName(e)} should be ${new Printer().typeToString(f.t)}'));
				}
				return e;
			case CTFun(_, _):
				if (e is AbstractValue)
					e = leftFor(e, type);
				if (!Config.typedMode || e == null || Reflect.isFunction(e))
					return e;
				return error(ECustom('${AbstractTools.resolveName(e)} should be a function'));
			default:
				return e;
		}
	}

	/**
	 * Makes a value of the enum a type names out of one another enum's constructor of the same name made, where the
	 * script wrote only that name.
	 *
	 * @param v The value.
	 * @param t The enum it should be of.
	 * @return It, or null when the script did not leave open which enum it means.
	 */
	function remade(v:Dynamic, t:Dynamic):Dynamic {
		var given:Null<Expr> = converting ?? (arriving == null ? null : arriving[arrivingAt]);
		var id:Null<String> = given == null ? null : switch (ExprTools.expr(given)) {
			case EIdent(id) | ECall({e: EIdent(id)}, _): id;
			case _: null;
		}

		if (id == null || constructorOf(v) != id || !(t is ScriptedEnum || TypeTools.isEnumType(t))
			|| Type.getEnumConstructs(t).indexOf(id) < 0)
			return null;

		return Type.createEnum(t, id, Type.enumParameters(v));
	}

	/**
	 * Runs a `do`/`while` loop.
	 *
	 * @param econd The continuation condition.
	 * @param e The body expression.
	 * @param into The comprehension it adds to, when it is part of one.
	 */
	function doWhileLoop(econd:Expr, e:Expr, ?into:Comprehension):Void {
		var old:Int = declaredNames.length;
		do {
			if (!loopRun(e, into))
				break;
		} while (holds(econd));
		restore(old);
	}

	/**
	 * Runs a `while` loop.
	 *
	 * @param econd The continuation condition.
	 * @param e The body expression.
	 * @param into The comprehension it adds to, when it is part of one.
	 */
	function whileLoop(econd:Expr, e:Expr, ?into:Comprehension):Void {
		var old:Int = declaredNames.length;
		while (holds(econd)) {
			if (!loopRun(e, into))
				break;
		}
		restore(old);
	}

	/**
	 * Asks a value for what walks it: nothing when it does that itself, or else its own method, or one a `using` brings.
	 *
	 * @param v The value.
	 * @param by The method.
	 * @return What the method gave, or the value.
	 */
	function walkedBy(v:Dynamic, by:String):Dynamic {
		if (v == null)
			return broughtWalk(v, by);

		if (!(v is Float || v is Bool)) {
			if (Reflect.field(v, 'hasNext') != null && Reflect.field(v, 'next') != null)
				return v;

			var own:Dynamic = Reflect.field(v, by);
			if (own != null)
				return ask(v, own, []);
		}

		var holders:Null<Array<Dynamic>> = extensionsOf(v, by);
		return holders == null ? v : callExtension(holders, v, by, []);
	}

	/**
	 * @param v A text, which Haxe has no way of its own to walk, or null.
	 * @param by The method that walks something.
	 * @return What a `using` other than that of `StringTools` walks it with, or null.
	 */
	function broughtWalk(v:Dynamic, by:String):Dynamic {
		var holders:Null<Array<Dynamic>> = extensionsOf(v, by);
		if (holders == null)
			return null;

		holders.remove(StringTools);
		return holders.length == 0 ? null : callExtension(holders, v, by, []);
	}

	/**
	 * Produces an iterator for a value, accepting arrays, iterables, and iterators.
	 *
	 * @param v The value to iterate.
	 * @return An iterator over it.
	 * @throws InterpException If the value cannot be iterated.
	 */
	function makeIterator(v:Dynamic):Iterator<Dynamic> {
		if (v is Array)
			return (v : Array<Dynamic>).iterator();

		if (v is IntIterator) {
			var range:Iterator<Int> = (v : IntIterator);
			return cast range;
		}

		if (v is ScriptedAbstractValue)
			return makeIterator(Iterators.ofAbstract(cast v, false) ?? broughtWalk(v, 'iterator') ?? Iterators.byIndex(cast v) ?? AbstractTools.underlying(v));

		if (v is String) {
			var brought:Null<Iterator<Dynamic>> = broughtWalk(v, 'iterator');
			if (brought != null)
				return brought;
		}

		var known:Null<Iterator<Dynamic>> = Iterators.of(v);
		if (known != null)
			return known;

		v = walkedBy(v, 'iterator');

		var has:Dynamic = Reflect.field(v, 'hasNext');
		var next:Dynamic = Reflect.field(v, 'next');

		if (has == null || next == null)
			error(EInvalidIterator(v));

		/**
		 * A scripted object is handed back wrapped, because finding its methods and calling them are
		 * two different questions. `Reflect` here is the library's own and looks in the instance's
		 * slots, so both were found; the loop then calls `hasNext` on the value directly, which is a
		 * native dynamic call that knows nothing about those slots. The lookup succeeded and the call
		 * did not, which read as `Null Function Pointer` rather than as anything to do with
		 * iterating. Nothing else needs the wrapper, so nothing else pays for it.
		 */
		return isWrapped(v) ? new SlotIterator(has, next) : v;
	}

	/**
	 * @param v Something with a `hasNext` and a `next`.
	 * @return Whether a loop cannot call these on it directly: HashLink does not call what a variable holds, which is where
	 *         a compiled class keeps a function that can be given another value.
	 */
	inline function isWrapped(v:Dynamic):Bool {
		return #if hl isOfScript(v) #else v is IScriptedInstance #end;
	}

	/**
	 * Produces a key-value iterator for a value, accepting maps, arrays, and key-value iterables.
	 *
	 * @param v The value to iterate.
	 * @return A key-value iterator over it.
	 * @throws InterpException If the value cannot be key-value iterated.
	 */
	function makeKeyValueIterator(v:Dynamic):KeyValueIterator<Dynamic, Dynamic> {
		if (v is ScriptedAbstractValue) {
			return makeKeyValueIterator(Iterators.ofAbstract(cast v, true) ?? broughtWalk(v, 'keyValueIterator') ?? AbstractTools.underlying(v));
		}

		if (v is String) {
			var brought:Null<KeyValueIterator<Dynamic, Dynamic>> = broughtWalk(v, 'keyValueIterator');
			if (brought != null)
				return brought;
		}

		var known:Null<KeyValueIterator<Dynamic, Dynamic>> = Iterators.ofPairs(v);
		if (known != null)
			return known;

		v = walkedBy(v, 'keyValueIterator');

		var has:Dynamic = Reflect.field(v, 'hasNext');
		var next:Dynamic = Reflect.field(v, 'next');

		if (has == null || next == null)
			error(EInvalidIterator(v));

		return isWrapped(v) ? new SlotIterator(has, next) : v;
	}

	/**
	 * Runs a `for (n in it)` loop, binding the loop variable each iteration.
	 *
	 * @param n The loop variable name.
	 * @param it The iterable expression.
	 * @param e The body expression.
	 * @param into The comprehension it adds to, when it is part of one.
	 */
	function forLoop(n:String, it:Expr, e:Expr, ?into:Comprehension):Void {
		var walked:Dynamic = expr(it) ?? reboxed(it);
		var items:Iterator<Dynamic> = makeIterator(walked);
		var old:Int = declaredNames.length;
		var within:Null<CType> = valueType(it, walked);
		var held:Null<CType> = writtenIn.elementBehind(within) ?? (!Shapes.any ? null : walked is ScriptedAbstractValue ? writtenIn.elementBehind(walkerIn(within ?? Shapes.ofBox(walked), 'iterator')) : isOfScript(walked) ? walkedType(it, walked) : null);
		var from:Interp = writtenIn;
		var t:Null<CType> = from.isAbstractType(held) ? held : null;
		var shape:Null<CType> = from.shapeOf(held);
		var isNoted:Bool = shape != null && from.holdsAbstracts(held);
		var noted:Int = from.isFloatType(held) ? Variable.FLOATING : isHoldingFloats(it) ? Variable.UNSURE : -1;
		var bare:Bool = t != null && isWalkedBare(it, 'value');
		declare(n, {ref: null});

		while (items.hasNext()) {
			var l:Variable = from.bindHeld(Lending.back(items.next()) ?? (walked is Array ? null : nothingOf(it, false)), t, shape, isNoted);
			if (noted != -1)
				l.castState = noted;
			if (bare)
				l.t = BARE;
			locals.set(n, l);

			if (!loopRun(e, into))
				break;
		}

		restore(old);
	}

	/** @return Whether only a type parameter tells what walking something gives, the `key` or the `value`, see `bareType`. */
	function isWalkedBare(it:Expr, part:String):Bool {
		var t:Null<CType> = bareType(it);
		return t != null && TypeParams.isName(part == 'key' ? writtenIn.keyBehind(t) : writtenIn.elementBehind(t));
	}

	/**
	 * @param it Something walked, as it is written.
	 * @param o It, an object of a script's class.
	 * @return The type of what walking it gives, by what its methods are declared to answer, as `writtenIn` reads it, or null.
	 */
	function walkedType(it:Expr, o:Dynamic):Null<CType> {
		var from:Dynamic = declaring(o);
		if (!(from is ScriptedClass))
			return null;

		writtenIn = this;
		var t:Null<CType> = through(it, resultOf(cast from, 'iterator'), 'iterator', cast from, o);
		if (t != null)
			return writtenIn.elementBehind(t);
		return settled(through(it, resultOf(cast from, 'next'), 'next', cast from, o));
	}

	/**
	 * @param it Something walked by key and value, as it is written.
	 * @param o It.
	 * @param part Which of the two, `key` or `value`.
	 * @return The type of that, as `writtenIn` reads it, or null.
	 */
	function pairedType(it:Expr, o:Dynamic, part:String):Null<CType> {
		var within:Null<CType> = valueType(it, o);
		var known:Null<CType> = part == 'key' ? writtenIn.keyBehind(within) : writtenIn.elementBehind(within);
		if (known != null || !Shapes.any)
			return known;

		var walker:Null<CType> = null;
		if (o is ScriptedAbstractValue) {
			walker = walkerIn(within ?? Shapes.ofBox(o), 'keyValueIterator');
		} else if (isOfScript(o)) {
			var from:Dynamic = declaring(o);
			writtenIn = this;
			walker = from is ScriptedClass ? through(it, resultOf(cast from, 'keyValueIterator'), 'keyValueIterator', cast from, o) : null;
		}

		return switch (walker) {
			case null: null;
			case CTPath(['KeyValueIterator'], [key, value]): part == 'key' ? key : value;
			case _: fieldType(writtenIn.elementBehind(walker), part);
		}
	}

	/** @return Whether a value is an object of a class of a script, interpreted or compiled. */
	inline function isOfScript(o:Dynamic):Bool {
		return o is IScriptedInstance #if (hxscript_cppia || hxscript_hl) || sourceOf(o) != null #end;
	}

	/**
	 * Binds a value walked by a loop.
	 *
	 * @param v The value.
	 * @param t Its type when that is an abstract, or null.
	 * @param shape Its type otherwise, or null when nothing needs to know.
	 * @param isNoted Whether there are values of abstracts in it, so that the value is to be known by that type wherever it goes.
	 * @return The slot.
	 */
	function bindHeld(v:Dynamic, t:Null<CType>, shape:Null<CType>, isNoted:Bool):Variable {
		var l:Variable = (t == null ? null : boxedLoop(v, t)) ?? bindDeclared(v, t);
		if (shape != null && isHolding(v)) {
			if (isNoted)
				Shapes.note(v, shape);
			Shapes.mark(l, shape);
		}
		return l;
	}

	/** @return The slot of a value walked that is one of an abstract of a script already, whatever it is kept as, or null. */
	function boxedLoop(v:Dynamic, t:CType):Null<Variable> {
		var boxed:Null<ScriptedAbstractValue> = v == null ? null : madeOf(v, t);
		if (boxed == null)
			return null;

		var l:Variable = {ref: (boxed.boxed : Dynamic), a: boxed};
		l.t = t;
		return l;
	}

	/**
	 * @param t A type as this module writes it, or null.
	 * @return It with the full path of every type in it, for a variable of another module, or null when no structure
	 *         holds a value of an abstract.
	 */
	function shapeOf(t:Null<CType>):Null<CType> {
		return switch (t) {
			case null | CTPath(['Int'] | ['Bool'] | ['String'], _): null;
			case _: !Shapes.any || isFloatType(t) || isAbstractType(t) ? null : absolute(t);
		}
	}

	/** @return A type with the full path of every type in it, and with what a typedef that is no structure stands for. */
	function absolute(t:CType):CType {
		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(name, by)]) if (!by.match(CTPath(['Dynamic'], null))): CTPath(['Dynamic'], [CTNamed(name, absolute(by))]);
			case CTPath(['Int'] | ['Float'] | ['Bool'] | ['String'] | ['Dynamic'] | ['Void'] | ['Any'], _): t;
			case CTPath(path, params):
				var name:String = path.length == 1 ? path[0] : path.join('.');
				var inner:Null<Array<CType>> = params == null ? null : params.map(absolute);
				var alias:Null<ScriptedTypedef> = typedefNamed(name);
				var stands:Null<CType> = alias == null || alias.structFieldTypes != null ? null : alias.meaning(inner);
				if (stands != null)
					stands;
				else {
					var named:Dynamic = (alias : Dynamic) ?? typeNamed(name);
					var full:Null<String> = named == null ? null : TypeTools.pathOf(named);
					CTPath(full == null ? path : full.split('.'), inner);
				}
			case CTFun(args, ret): CTFun(args.map(absolute), absolute(ret));
			case CTAnon(fields): CTAnon([for (field in fields) {name: field.name, t: absolute(field.t), meta: field.meta}]);
			case CTParent(inner): CTParent(absolute(inner));
			case CTOpt(inner): CTOpt(absolute(inner));
			case CTNamed(name, inner): CTNamed(name, absolute(inner));
			case CTIntersect(types): CTIntersect(types.map(absolute));
			case _: t;
		}
	}

	/**
	 * Runs a `for (k => v in it)` loop, whose names the parser leaves in the iterable.
	 *
	 * @param it The iterable expression with the names in front.
	 * @param e The body expression.
	 * @param into The comprehension it adds to, when it is part of one.
	 */
	@:noinline function forGen(it:Expr, e:Expr, ?into:Comprehension):Void {
		ExprTools.getKeyIterator(it, function(vk:String, vv:String, items:Expr):Void {
			if (vk == null) {
				position = items.pos;
				error(ECustom('Invalid for expression'));
			}

			forKeyValueLoop(vk, vv, items, e, into);
		});
	}

	/**
	 * Runs a `for (k => v in it)` loop, binding both key and value each iteration.
	 *
	 * @param vk The key variable name.
	 * @param vv The value variable name.
	 * @param it The key-value iterable expression.
	 * @param e The body expression.
	 * @param into The comprehension it adds to, when it is part of one.
	 */
	function forKeyValueLoop(vk:String, vv:String, it:Expr, e:Expr, ?into:Comprehension):Void {
		var walked:Dynamic = expr(it);
		var items:KeyValueIterator<Dynamic, Dynamic> = makeKeyValueIterator(walked);
		var old:Int = declaredNames.length;
		var keyed:Null<CType> = Shapes.any ? pairedType(it, walked, 'key') : null;
		var fromKey:Interp = writtenIn;
		var tKey:Null<CType> = fromKey.isAbstractType(keyed) ? keyed : null;
		var shapeKey:Null<CType> = fromKey.shapeOf(keyed);
		var isKeyNoted:Bool = shapeKey != null && fromKey.holdsAbstracts(keyed);
		var bareKey:Bool = tKey != null && isWalkedBare(it, 'key');
		var held:Null<CType> = pairedType(it, walked, 'value');
		var from:Interp = writtenIn;
		var t:Null<CType> = from.isAbstractType(held) ? held : null;
		var shape:Null<CType> = from.shapeOf(held);
		var isNoted:Bool = shape != null && from.holdsAbstracts(held);
		var noted:Int = from.isFloatType(held) ? Variable.FLOATING : isHoldingFloats(it) ? Variable.UNSURE : -1;
		var bare:Bool = t != null && isWalkedBare(it, 'value');
		declare(vk, {ref: null});
		declare(vv, {ref: null});

		while (items.hasNext()) {
			var item:Dynamic = items.next();
			var k:Variable = fromKey.bindHeld(Lending.back(item.key), tKey, shapeKey, isKeyNoted);
			if (bareKey)
				k.t = BARE;
			var l:Variable = from.bindHeld(Lending.back(item.value) ?? (walked is Array ? null : nothingOf(it, false)), t, shape, isNoted);
			if (noted != -1)
				l.castState = noted;
			if (bare)
				l.t = BARE;
			locals.set(vk, k);
			locals.set(vv, l);

			if (!loopRun(e, into))
				break;
		}

		restore(old);
	}

	/**
	 * Runs one loop-body iteration, absorbing `break`/`continue` (a `return` still propagates).
	 *
	 * @param e The body to run.
	 * @param into The comprehension it adds to, when it is part of one.
	 * @return True to continue looping, false if the body broke.
	 */
	inline function loopRun(e:Expr, into:Null<Comprehension>):Bool {
		if (into == null)
			line(e);
		else
			collect(e, into);

		continuing = false;
		var goes:Bool = !breaking && !returning;
		breaking = false;
		return goes;
	}

	/**
	 * @param o A value.
	 * @return Whether it is a map.
	 */
	inline function isMap(o:Dynamic):Bool {
		return (o is IMap);
	}

	/**
	 * @param map A map.
	 * @param key The key.
	 * @return The mapped value.
	 */
	inline function getMapValue(map:Dynamic, key:Dynamic):Dynamic {
		return cast(map, haxe.Constraints.IMap<Dynamic, Dynamic>).get(key);
	}

	/**
	 * @param map A map.
	 * @param key The key.
	 * @param value The value to store.
	 */
	inline function setMapValue(map:Dynamic, key:Dynamic, value:Dynamic):Void {
		cast(map, haxe.Constraints.IMap<Dynamic, Dynamic>).set(key, value);
	}

	/**
	 * Builds the right kind of map for an object literal used as a map, picking the implementation
	 * from the key types (int, string, enum, or object).
	 *
	 * @param keys The keys.
	 * @param values The values, positionally matched to keys.
	 * @return The constructed map.
	 */
	function makeMap(keys:Array<Dynamic>, values:Array<Dynamic>):Dynamic {
		var isAllString:Bool = true;
		var isAllInt:Bool = true;
		var isAllObject:Bool = true;
		var isAllEnum:Bool = true;
		for (key in keys) {
			isAllString = isAllString && (key is String);
			isAllInt = isAllInt && (key is Int);
			isAllObject = isAllObject && Reflect.isObject(key);
			isAllEnum = isAllEnum && Reflect.isEnumValue(key);
		}

		if (isAllInt || isAllString || isAllEnum || isAllObject) {
			var made:haxe.Constraints.IMap<Dynamic, Dynamic> = AnyMap.forKey(keys[0]);
			for (i => key in keys)
				made.set(key, values[i]);
			return made;
		}

		error(ECustom("Invalid map keys " + keys));
		return null;
	}

	/**
	 * Rejects reads/writes of a script-declared `private` member from outside the declaring class.
	 * Access is automatically given if the read/write site has the `@:privateAccess` metadata.
	 * Active when either `Config.strictAccess` or `Config.typedMode` is on (typed mode enforces access
	 * the way Haxe does); native fields carry no access information at runtime and are never checked.
	 *
	 * @param o The object being accessed.
	 * @param f The field name.
	 * @throws InterpException If the field is private, the caller isn't in the declaring class, and @:privateAccess is not used.
	 */
	inline function checkAccess(o:Dynamic, f:String):Void {
		if (!Config.strictAccess && !Config.typedMode)
			return;

		var owner:Null<ScriptedClass> = ScriptedAccess.declaringClass(o);
		#if (hxscript_cppia || hxscript_hl)
		if (owner == null && o != null && environment != null && environment.substituting)
			owner = environment.sourceOf(o);
		#end
		if (owner == null)
			return;

		var declaring:ScriptedClass = owner.privateOwnerOf(f);
		if (declaring == null)
			return;

		if (getMeta(':privateAccess') != null)
			return;

		if (!declaring.lets(ownerClass, f, runningMember()))
			error(ECustom('Cannot access private field $f of ${declaring.path}'));
	}

	#if (hxscript_cppia || hxscript_hl)
	/**
	 * Rejects a write from outside to a variable of a compiled class that only its own class may write, which the
	 * compiled class itself says nothing about.
	 *
	 * @param o The class or the object.
	 * @param f The field.
	 */
	function checkWritable(o:Dynamic, f:String):Void {
		var type:Dynamic = (o is Class || o is ScriptedClass) ? o : HaxeType.getClass(o);
		if (type is Class) {
			var path:String = hxscript.compile.Built.writtenAs(HaxeType.getClassName(type));
			type = environment.compiled.get(path) == type ? environment.resolve(path) : null;
		}
		if (!(type is ScriptedClass))
			return;

		var keeper:Null<ScriptedClass> = (cast type : ScriptedClass).keeperOf(f);
		if (keeper == null || !environment.compiled.exists(keeper.path) || getMeta(':privateAccess') != null
			|| keeper.lets(ownerClass, f, runningMember()))
			return;

		throw 'This expression cannot be accessed for writing';
	}
	#end

	/** @return The name of the member that what runs is written in, or null outside of one. */
	function runningMember():Null<String> {
		return switch (writtenAt()) {
			case SMethod(_, name): name;
			case _: null;
		}
	}

	/**
	 * How many static initialisers are running that are worked out again once every type has started, when they turn out
	 * to need one that waits for them.
	 */
	public static var deferring:Int = 0;

	/** The class a first value is being worked out for, which takes its own statics as they are by then. */
	public static var filling:Null<ScriptedClass> = null;

	/**
	 * Makes sure that a type can be used, and starts it when its turn has not come yet.
	 *
	 * @param t The type.
	 * @param field What of it is used, or null to make an object.
	 * @throws Defer While the first value of a static is worked out that can wait, for a type that needs it itself.
	 * @throws InterpException When something stopped the type.
	 */
	function ready(t:IScriptedType, ?field:String):Void {
		if (!t.initialized && !t.initializing && !t.failed && t.module != null)
			t.module.startType(environment, t);

		var held:Null<ScriptedClass> = (t is ScriptedAbstract) ? (cast t : ScriptedAbstract).impl : (t is ScriptedClass) ? cast t : null;
		if (held == null || !held.usable) {
			if (t.initialized)
				return;
		} else if (held.isReady(field) || deferring == 0 || (held == filling && !held.waits(field)))
			return;

		if (deferring > 0 && !t.failed)
			throw DDefer;

		error(ECustom(t.failure ?? 'Type ${t.path} is not initialized'));
	}

	/** @return Whether an abstract can tell what it declares. It is started for that when its turn has not come yet. */
	function isReady(of:ScriptedAbstract):Bool {
		if (of.impl == null && !of.initializing && !of.failed && of.module != null)
			of.module.startType(environment, of);
		return of.impl != null;
	}

	/**
	 * Reads field `f` of `o`, honouring properties, `super` mirrors, `:bypassAccessor`, and static
	 * `_Fields_` hosts. Defers if the target is an uninitialized scripted type.
	 *
	 * @param o The object to read from.
	 * @param f The field name.
	 * @param maybe Whether this is a null-safe (`?.`) access (returns null instead of erroring on a null object).
	 * @return The field value.
	 */
	function get(o:Dynamic, f:String, maybe:Bool = false):Dynamic {
		if (canDefer && o is IScriptedType && (deferring > 0 || !o.initialized))
			ready(o, f);

		checkAccess(o, f);

		if (o == null) {
			if (!maybe) {
				error(ENullAccess(f));
			} else {
				return null;
			}
		}

		if (f == 'new' && (o is ScriptedClass || o is Class || o is ScriptedTypedef)) {
			var made:Dynamic = o;
			return closure((args, isCalled) -> construct(made, takenByMaker(made, args), null, isCalled));
		}

		o = staticHost(o);

		if (o is ScriptedAbstractValue) {
			var under:Dynamic = handedOn(cast o, f);
			var alone:Dynamic = under == null ? aloneUnder(cast o, f, 'get_$f') : null;
			if (alone != null)
				return ask(null, alone, [null]);
			return under == null ? (cast o : ScriptedAbstractValue).owner.getField((cast o : ScriptedAbstractValue).boxed, f, (cast o : ScriptedAbstractValue).inner()) : get(under, f, maybe);
		}

		if (o is ScriptedAbstract)
			return getStatic(cast o, f, maybe);

		if (o is ScriptedEnum) {
			var at:Int = (cast o : ScriptedEnum).constructNames().indexOf(f);
			if (at >= 0)
				return resolveEnumValue(o, at);
		}

		if (o is Reference) {
			switch (cast(o, Reference)) {
				case RSuper(locals, _, _):
					if (locals == null) {
						error(EHasNoSuper);
					} else if (locals.exists('get_' + f) && (!locals.exists(f) || locals.get(f).get == 'get')) {
						return fcall(o, 'get_' + f, []);
					} else if (locals.exists(f)) {
						return locals.get(f).whole();
					} else {
						/**
						 * A member of the compiled base with no runtime form, so nothing bound it as a
						 * super member. Being `extern inline`, it is not one a subclass could override,
						 * so `super.f(...)` and `this.f(...)` are the same call, and its shim is asked
						 * with the instance.
						 */
						var shimmed:Dynamic = shimClosure(variables.get('this'), f);
						if (shimmed != null)
							return shimmed;

						var self:Dynamic = parent;
						var holders:Null<Array<Dynamic>> = extensionsOf(self, f);
						if (holders != null)
							return closure((args, isCalled) -> callExtension(holders, self, f, args, isCalled));

						error(EUnknownVariable(f));
					}
				default:
			}
		}

		var bypassAccessor:Bool = (getMeta(':bypassAccessor') != null);
		var prop:Dynamic = (if (bypassAccessor) {
			Reflect.kept(o, f);
		} else {
			#if php
			try {
				Reflect.keptProperty(o, f);
			} catch (e:Dynamic) {
				Reflect.kept(o, f);
			}
			#else
			Reflect.keptProperty(o, f);
			#end
		});

		#if cpp
		if (prop == null && o is Class)
			prop = TypeCollection.constant(o, f);
		#end

		if (prop == null && o is AbstractValue && AbstractTools.forwards(o, f)) {
			var boxed:Dynamic = AbstractTools.underlying(o);
			var forwarded:Dynamic = Reflect.keptProperty(boxed, f);

			if (Reflect.isFunction(forwarded))
				return closure((args, isCalled) -> handOn(boxed, forwarded, unboxed(args), isCalled));

			if (forwarded == null && resolveCallShim(boxed, f) != null)
				return closure((args, _) -> fcall(boxed, f, args));

			return forwarded;
		}

		if (prop == null && hasField(o, f) == false) {
			var fields = getFieldsClass((o is Class || o is ScriptedClass) ? Type.getClassName(o) : Type.getEnumName(o));
			if (fields != null)
				return (bypassAccessor ? Reflect.kept(fields, f) : Reflect.keptProperty(fields, f));
		}

		if (hxscript.debug.Metrics.on)
			hxscript.debug.Metrics.reads++;

		#if hl
		prop = Elements.read(o, f, prop);
		#end

		#if (hxscript_cppia || hxscript_hl)
		var crossing:Null<Crossing> = crossingOf(o, f);
		if (crossing != null)
			return crossing.isFunction && prop != null && !crossing.isPlain ? crossing.around(o, prop) : crossing.back(boolean(o, f, prop));
		#end

		return Lending.back(boolean(o, f, prop));
	}

	/**
	 * @param type A class or an abstract.
	 * @param args What its constructor is given where that is a value.
	 * @return What it takes of that. Haxe declares such a function with the types alone, so that null is a number or a truth value there and not
	 *         what the constructor has for an argument that is left out.
	 */
	function takenByMaker(type:Dynamic, args:Array<Dynamic>):Array<Dynamic> {
		#if target.static
		if (args.contains(null)) {
			var t:Null<CType> = telling().factory(staticHost(type));
			for (i => arg in args)
				args[i] = arg ?? emptyOf(takenAt(t, i));
		}
		#end
		return args;
	}

	/**
	 * Reads what belongs to a script's abstract itself.
	 *
	 * @param named The abstract.
	 * @param f The name.
	 * @param maybe Whether null is an answer too.
	 * @return The value.
	 */
	function getStatic(named:ScriptedAbstract, f:String, maybe:Bool):Dynamic {
		if (f == 'new')
			return Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic return named.create(takenByMaker(named, args)));

		var host:Dynamic = named.hasField(f) ? null : named.staticOwner(f);
		if (host != null)
			return get(host, f, maybe);

		return getMeta(':bypassAccessor') != null ? Reflect.kept(named.impl, f) : Reflect.keptProperty(named.impl, f);
	}

	/**
	 * @param v A value being matched.
	 * @return The constructor it was made with, or null when it is not an enum value at all.
	 */
	function constructorOf(v:Dynamic):Null<String> {
		/**
		 * Asked before reading, not caught after. `Type.enumConstructor` on something that is not an
		 * enum value is not a throw on every target: on hxcpp it ends the process, so a `try` around
		 * it is a guard that does not guard.
		 */
		if (v == null || !((v is ICustomEnumValueType) || HaxeReflect.isEnumValue(v)))
			return null;

		return Type.enumConstructor(v);
	}

	/**
	 * @param e A pattern's callee.
	 * @return The bare upper-case name it is, when that name resolves to nothing and so can only be
	 *         a constructor of whatever is being matched.
	 */
	function patternName(e:Expr):Null<String> {
		return switch (ExprTools.expr(e)) {
			case EIdent(id) if (id.isTypeIdentifier() && !isResolvable(id)): id;
			case _: null;
		}
	}

	/**
	 * Reads a member off something a path resolved to, which may be an enum.
	 *
	 * `haxe.ds.Option.None` reads like a static and is not one: reflection finds nothing on the enum,
	 * so the read answered null and the script got a null where Haxe gives a value. It is built here
	 * instead, the way a scripted enum's constructor already is.
	 *
	 * **Only where a type is known to be what was resolved.** The obvious place for this was the end
	 * of `get`, and that was wrong twice over: it ran on every field read that came back empty, which
	 * is not rare, and `Type.getEnumConstructs` on something that is not an enum ends the hxcpp
	 * process rather than throwing. Two asserted cases died of it.
	 *
	 * @param t The resolved type.
	 * @param f The member's name.
	 * @param maybe Whether the access was null-safe.
	 * @param from What it is read off, as it is written, or null where nothing says.
	 * @return The member, or the enum value when the name is one of its constructors.
	 */
	function fromType(t:Dynamic, f:String, maybe:Bool, ?from:Expr):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		t = owning(t);
		#end
		if (f.isTypeIdentifier() && t is Enum && TypeTools.isEnumType(t)) {
			var at:Int = HaxeType.getEnumConstructs(t).indexOf(f);
			if (at >= 0)
				return resolveEnumValue(t, at);
		}
		var read:Dynamic = get(t, f, maybe);

		if (read != null) {
			var first:Dynamic = broughtFirst(from, f);
			if (first != null)
				return closure((args, isCalled) -> callExtension([first], t, f, args, isCalled));
			return ArgumentTools.gathers(f) && Reflect.isFunction(read) ? ArgumentTools.asValue(t, f, read) : read;
		}
		if (t == null)
			return null;

		var extension:Dynamic = extensionValue(t, f, from);
		if (extension != null || t is IScriptedType)
			return extension;

		/**
		 * `is Enum` rather than asking reflection anything, because reflection is what is dangerous
		 * here. `Type.getEnumName` stood in this place and it ends the hxcpp process for a value that
		 * is not an enum, which was survivable only while this was reached with a resolved type and
		 * nothing else. It is now reached with whatever a name in scope resolved to, and the first
		 * ordinary thing to arrive was a scripted instance with a null field: `t.maybe == null` took
		 * the process down. A value test cannot.
		 */
		if (!(t is Enum))
			return read;

		/**
		 * **A class passes that test on hxcpp**, where a class and an enum are the same runtime object,
		 * and `getEnumConstructs` of a class lists its statics. So a static that held null was found
		 * among them and built as an enum value: a script read `Screen.matchedHitVisual` as a var-args
		 * function rather than null, and `!= null` said it was set. Asked of the name only once the
		 * value test has passed, which keeps reflection off anything that is not a type.
		 */
		if (!TypeTools.isEnumType(t))
			return read;

		var names:Array<String> = HaxeType.getEnumConstructs(t);
		if (names == null)
			return read;

		var at:Int = names.indexOf(f);
		return at < 0 ? read : resolveEnumValue(t, at);
	}

	#if (hxscript_cppia || hxscript_hl)
	/**
	 * @param o What a member is read from, written to or called on.
	 * @param f The member.
	 * @return How its values go between this code and the class it is compiled in, or null when they go as they are.
	 */
	inline function crossingOf(o:Dynamic, f:String):Null<Crossing> {
		return sourceOf(o)?.border.member(f);
	}

	/** @return The class of a script that a class or an object was compiled from, or null for any other. */
	inline function sourceOf(o:Dynamic):Null<ScriptedClass> {
		return o == null || environment == null || !environment.substituting ? null : environment.sourceOf(o);
	}
	#end

	/**
	 * Restores a `Bool` that compiled code handed back as an `Int`.
	 *
	 * @param o The receiver the value came from, either a compiled class or an instance of one.
	 * @param f The member it came from.
	 * @param v The value as reflection produced it.
	 * @return The value, as a `Bool` when that is what it was declared.
	 */
	function boolean(o:Dynamic, f:String, v:Dynamic):Dynamic {
		#if hxscript_cppia
		if (!Std.isOfType(v, Int) || environment == null || !environment.substituting)
			return v;

		var cls:Dynamic = (o is Class) ? o : HaxeType.getClass(o);

		while (cls != null) {
			var name:String = hxscript.compile.Built.writtenAs(HaxeType.getClassName(cls));
			if (name != null && environment.booleansOf(name).exists(f))
				return (v : Int) != 0;

			cls = HaxeType.getSuperClass(cls);
		}
		#end

		return v;
	}

	/**
	 * Writes field `f` of `o`, honouring properties, `:bypassAccessor`, and static `_Fields_` hosts.
	 * Unwraps a boxed abstract value, and defers if the target is an uninitialized scripted type.
	 *
	 * @param o The object to write to.
	 * @param f The field name.
	 * @param v The value to store.
	 * @return What the assignment answers: what its setter returned, else the stored value.
	 */
	function set(o:Dynamic, f:String, v:Dynamic):Dynamic {
		if (hxscript.debug.Metrics.on)
			hxscript.debug.Metrics.writes++;

		if (o == null)
			error(ENullAccess(f));

		if (canDefer && o is IScriptedType && !o.initialized)
			ready(o);

		checkAccess(o, f);
		#if (hxscript_cppia || hxscript_hl)
		if (environment != null && environment.substituting)
			checkWritable(o, f);
		#end

		o = staticHost(o);

		if (o is ScriptedAbstractValue) {
			var under:Dynamic = handedOn(cast o, f);
			var alone:Dynamic = under == null ? aloneUnder(cast o, f, 'set_$f') : null;
			if (alone != null)
				return ask(null, alone, [null, v]);
			return under == null ? (cast o : ScriptedAbstractValue).owner.setField((cast o : ScriptedAbstractValue).boxed, f, v) : set(under, f, v);
		}

		if (o is ScriptedAbstract) {
			var named:ScriptedAbstract = cast o;
			var host:Dynamic = named.hasField(f) ? null : named.staticOwner(f);
			if (host != null)
				return set(host, f, v);
			o = named.impl;
		} else if (o is Reference) {
			switch (cast(o, Reference)) {
				case RSuper(locals, _, _) if (locals != null && locals.exists('set_' + f)):
					return fcall(o, 'set_' + f, [v]);
				case RSuper(_, _, _):
					return setVar(f, v);
				case _:
			}
		}

		#if (hxscript_cppia || hxscript_hl)
		var crossing:Null<Crossing> = crossingOf(o, f);
		if (crossing != null && !crossing.isFunction)
			v = crossing.put(v, converting, convertingFrom);
		#end

		if (AbstractTools.isAbstract(v)) {
			var held:Null<Variable> = slotOf(o, f);
			var reader:Interp = o is ScriptedClass ? (cast o : ScriptedClass).interp : held == null ? this : @:privateAccess (cast o : IScriptedInstance).__interp;
			if (held == null)
				v = toHost(v, settled(Members.on(o, f)));
			else if (!reader.keepsBoxes(held.t))
				v = reader.leftFor(v, held.t);
		}

		var bypassAccessor:Bool = (getMeta(':bypassAccessor') != null);

		if (Reflect.field(o, f) == null) {
			#if cpp
			if (TypeTools.isClass(o))
				TypeCollection.keepConstant(o, f, v);
			#end

			if (hasField(o, f) == false) {
				var fields:Dynamic = getFieldsClass((o is Class || o is ScriptedClass) ? Type.getClassName(o) : Type.getEnumName(o));
				/**
				 * A host static property with no storage: the class lists its setter and not the
				 * property, so the write found nowhere to go and was dropped without a word.
				 */
				if (fields == null && !(!bypassAccessor && o is Class && Type.getClassFields(o).contains('set_' + f)))
					return v;

				o = fields ?? o;
			}
		}

		if (bypassAccessor)
			Reflect.setField(o, f, v);
		else
			v = Fields.assign(o, f, v);
		return #if (hxscript_cppia || hxscript_hl) crossing != null && !crossing.isFunction ? crossing.back(v) : #end v;
	}

	/**
	 * Whether a class/enum value has a static field or constructor named `f`.
	 *
	 * @param o A class or enum value.
	 * @param f The field/constructor name.
	 * @return True/false for classes and enums, or null when `o` is neither.
	 */
	inline function hasField(o:Dynamic, f:String):Null<Bool> {
		if (o is ScriptedClass && (cast o : ScriptedClass).declares(f)) {
			return true;
		} else if (o is Class || o is ScriptedClass) {
			return Type.getClassFields(o).contains(f);
		} else if (o is Enum || o is ScriptedEnum) {
			return Type.getEnumConstructs(o).contains(f);
		} else {
			return null;
		}
	}

	/**
	 * Resolves the generated `_Fields_` host class that holds a module's top-level fields.
	 *
	 * @param path The owning type's name.
	 * @return The `_Fields_` host class, or null if there isn't one.
	 */
	inline function getFieldsClass(path:String):Dynamic {
		if (path.endsWith('_Fields_'))
			return null;

		var pack = path.substr(0, path.lastIndexOf('.') + 1);
		var name = path.substr(path.lastIndexOf('.') + 1);

		return TypeTools.resolve('${pack}_$name.${name}_Fields_', environment);
	}

	/**
	 * Finds an emulation shim (`Config.callShims`) for method `f` on `o`, walking up `o`'s superclass
	 * chain so a shim registered on a base class covers subclasses too. Handles `o` being a class value
	 * (static-method shims) or an instance.
	 *
	 * @param o The receiver (class value or instance).
	 * @param f The method name.
	 * @return The shim closure, or null if none is registered.
	 */
	static function resolveCallShim(o:Dynamic, f:String):(Dynamic, Array<Dynamic>) -> Dynamic {
		if (o == null)
			return null;

		var cls:Dynamic = (o is Class) ? o : HaxeType.getClass(o);
		while (cls != null) {
			var name:String = HaxeType.getClassName(cls);
			if (name != null) {
				var shim = Config.callShims.get(name + '.' + f);
				if (shim != null)
					return shim;
			}
			cls = HaxeType.getSuperClass(cls);
		}
		return null;
	}

	/**
	 * @param box A value of an abstract.
	 * @param f A field that is asked of it.
	 * @return What has that field where the abstract hands it on: the value underneath, or that as a value of the abstract
	 *         this one is declared over. Null when it is asked of the abstract itself.
	 */
	static function handedOn(box:ScriptedAbstractValue, f:String):Dynamic {
		if (box.boxed == null || !box.owner.passesOn(f))
			return null;

		var under:Null<ScriptedAbstractValue> = box.below();
		if (under != null)
			return under.owner.answers(f) ? under : null;
		return #if (js || neko) null #else box.owner.ops.exists('.') ? null : box.boxed #end;
	}

	/**
	 * Calls method `f` on `o`: reads the method and invokes it, falling back to a `using` extension
	 * method and then to a registered call shim (for inline-extern methods with no runtime form).
	 *
	 * @param o The receiver.
	 * @param f The method name.
	 * @param args The call arguments (boxed abstracts are unwrapped first).
	 * @param from The receiver as it is written, or null where nothing says.
	 * @return The call result.
	 * @throws InterpException If no method, extension, or shim can be found.
	 */
	function fcall(o:Dynamic, f:String, args:Array<Dynamic>, ?from:Expr):Dynamic {
		o = staticHost(o);

		if (o == Std && f == 'string' && args.length == 1 && args[0] is ScriptedAbstractValue)
			return Std.string(args[0]);

		var first:Dynamic = broughtFirst(from, f);
		if (first != null)
			return callExtension([first], o, f, args);

		if (o == null) {
			var holders:Null<Array<Dynamic>> = extensionsOf(o, f, from);
			if (holders != null)
				return callExtension(holders, o, f, args);
		}

		if (f == 'push' && args.length == 1 && #if hl o is hl.types.ArrayDyn #else o is Array #end && !(args[0] is AbstractValue)) {
			if (hxscript.debug.Metrics.on)
				hxscript.debug.Metrics.calls++;
			#if hl
			Elements.fitArguments(o, f, args);
			#end
			passing = null;
			written = null;
			return (o : Array<Dynamic>).push(args[0]);
		}

		#if (hxscript_cppia || hxscript_hl)
		var crossing:Null<Crossing> = o == null ? null : crossingOf(o, f);
		if (crossing != null && crossing.isFunction && (!crossing.isPlain || crossing.isMeeting(args))) {
			checkAccess(o, f);
			var answered:Null<CType> = crossing.answered(args);
			return crossing.back(boolean(o, f, call(o, Reflect.keptProperty(o, f), crossing.into(args))), answered);
		}
		#end

		if (o is ScriptedAbstractValue) {
			var box:ScriptedAbstractValue = cast o;
			var impl:ScriptedClass = box.owner.impl;
			if (impl.receivers != null && impl.receivers.exists(f)) {
				checkAccess(o, f);
				writeBehind(args.length);
				return ask(null, box.owner.own(f), unboxed([box.inner()].concat(args)));
			}
		}

		if (o is ScriptedAbstractValue) {
			var under:Dynamic = handedOn(cast o, f);
			if (under != null && Reflect.isFunction(get(under, f)))
				return fcall(under, f, args);
			var alone:Dynamic = under == null ? aloneUnder(cast o, f, f) : null;
			if (alone != null)
				return callAlone(alone, args);
		}

		if (f.isTypeIdentifier() && o is Enum && TypeTools.isEnumType(o)) {
			var at:Int = Type.getEnumConstructs(o).indexOf(f);
			if (at >= 0)
				return createLent(o, at, args);
		}

		var fun:Dynamic = get(o, f);

		if (o != Std || f != 'string') {
			unboxed(args);
		}

		if (o is Class) {
			var shim = resolveCallShim(o, f);
			if (shim != null)
				return shim(o, args);
		}

		if (!Reflect.isFunction(fun)) {
			/**
			 * A constructor of a host enum, which is not a field of the enum on every target: hxcpp
			 * answers with a function and HashLink answers with nothing, so asking the enum to make
			 * one is what agrees everywhere.
			 */
			if (TypeTools.isEnumType(o) || o is ScriptedEnum) {
				var at:Int = Type.getEnumConstructs(o).indexOf(f);
				if (at >= 0)
					return Type.createEnum(o, f, args);
			}

			var holders:Null<Array<Dynamic>> = extensionsOf(o, f, from);
			if (holders != null)
				return callExtension(holders, o, f, args);

			if (isHandingOn(o, f)) {
				var under:Dynamic = (cast o : ScriptedAbstractValue).under();
				return fcall(under, f, args, under == null ? from : null);
			}

			if (Intrinsics.has(o, f))
				return Intrinsics.call(o, f, args);

			var shim = resolveCallShim(o, f);
			if (shim != null)
				return shim(o, args);

			var members:Array<String> = hxscript.error.Hint.membersOfValue(o);
			if (members.length > 0 && members.indexOf(f) < 0)
				error(EUnknownField(o, f));

			error(ECustom('Cannot call ' + hxscript.error.Hint.typeName(o) + '.' + f));
		}

		if (o is Reference && parent is IScriptedInstance)
			switch (cast o : Reference) {
				case RSuper(locals, _, _):
					return boolean(o, f, superCall(cast parent, f, fun, args, locals?.get(f) is HostMethod));
				case _:
			}

		if (ArgumentTools.isLoose(fun, f, args))
			args = ArgumentTools.forMethod(o, f, args, this);

		#if hl
		if (o is hl.types.ArrayBase || o is hl.types.ArrayDyn)
			Elements.fitArguments(o, f, args);
		#end

		if (AbstractTools.nested && takesInside(o, f))
			for (arg in args)
				if (arg != null)
					AbstractTools.openInside(arg);

		if ((o is Array || o is List || o == Lambda) && KEEPING.contains(f))
			return askAll(o, fun, args);

		#if cpp
		if (args.length > 0 && o is Array && Intrinsics.searches(f, args[0]))
			return Intrinsics.search(o, f, args);
		#end

		return boolean(o, f, call(o, fun, args));
	}

	/**
	 * @param o The receiver of a call.
	 * @param f The method.
	 * @return Whether compiled code looks into the arguments of it. An array or a map of a script only keeps them.
	 */
	function takesInside(o:Dynamic, f:String):Bool {
		if (o is IScriptedInstance)
			return slotOf(o, f) is HostMethod;

		return !(o is IScriptedType || o is Array || o is IMap || AbstractTools.isStructure(o));
	}

	/**
	 * Finds the types brought in with `using` that can be asked for a method.
	 *
	 * @param o The receiver, which becomes the first argument.
	 * @param f The method's name.
	 * @param from The receiver as it is written, or null where nothing says.
	 * @param known Its type, or null when that is still to be told by how it is written.
	 * @return Those with a static of that name taking such a receiver, as far as that is known, or null for none.
	 */
	function extensionsOf(o:Dynamic, f:String, ?from:Expr, ?known:CType):Null<Array<Dynamic>> {
		var holders:Null<Array<Dynamic>> = null;
		var extensions:Array<Dynamic> = usings;

		if (o == null && (from != null || known != null)) {
			var t:Null<CType> = known ?? shownAs(o, from);
			var told:Null<Array<Dynamic>> = t == null ? null : telling().forNull(t, f, runningMember());
			if (told != null)
				return told.length == 0 ? null : told;
		}

		var bound:Null<Array<Dynamic>> = (o is ScriptedEnumValue || o is IScriptedInstance || o is ScriptedAbstractValue || o is ScriptedEnum
			|| o is ScriptedClass #if (hxscript_cppia || hxscript_hl) || (environment != null && environment.substituting) #end) ? boundExtensions(o) : null;
		if (bound != null)
			for (t in bound)
				if (Reflect.isFunction(get(t, f, true)))
					(holders ??= []).push(t);

		while (extensions != null) {
			for (t in extensions) {
				if (!Reflect.isFunction(get(t, f, true)))
					continue;

				if (t is ScriptedClass) {
					var kind:ScriptedClass = cast t;
					var expected:Null<CType> = kind.staticArgType(f);
					if ((kind.receivers != null && kind.receivers.exists(f)) || (expected != null && !kind.interp.receives(o, expected)))
						continue;
				} else if (o != null && !ArgumentTools.takesFirst(t, f, o))
					continue;

				holders ??= [];
				holders.push(t);
			}

			extensions = (outer != null && extensions == usings) ? outer.usings : null;
		}

		return holders == null || holders.length == 1 ? holders : narrowed(holders, o, f, known ?? (from == null ? null : shownAs(o, from)));
	}

	/**
	 * @param holders Several types with a function for a value.
	 * @param o That value.
	 * @param f The function.
	 * @param t The type the value is written as, which Haxe chooses by, or null when nothing says.
	 * @return The one Haxe takes, or where that is not known those whose constraints the value fits, or all of them when it fits none.
	 */
	function narrowed(holders:Array<Dynamic>, o:Dynamic, f:String, t:Null<CType>):Array<Dynamic> {
		var within:Null<ScriptedClass> = viewed ?? ownerClass;
		if (getMeta(':privateAccess') == null) {
			var offered:Array<Dynamic> = [for (t in holders) if (!(t is ScriptedClass) || (cast t : ScriptedClass).offers(f, within, runningMember())) t];
			if (offered.length == 1)
				return offered;
			if (offered.length > 0)
				holders = offered;
		}

		var by:Dynamic = t == null ? null : telling().bringing(t, f, runningMember());
		if (by != null && holders.contains(by))
			return [by];

		var fitting:Array<Dynamic> = [for (t in holders) if (!(t is ScriptedClass) || (cast t : ScriptedClass).interp.fits(o, (cast t : ScriptedClass).staticArgType(f))) t];
		return fitting.length == 0 ? holders : fitting;
	}

	/** @return Whether a value fits what the type parameters of a type are constrained to, a list by the first thing in it as well. */
	function fits(v:Dynamic, t:Null<CType>):Bool {
		if (v == null || !TypeParams.mentions(t))
			return true;

		var bound:CType = TypeParams.bounded(t);
		return receives(v, bound) && switch (bound) {
			case CTPath(['Array'], [inner]) if (v is Array && (v : Array<Dynamic>).length > 0): receives((v : Array<Dynamic>)[0], inner);
			case _: true;
		}
	}

	/**
	 * A method brought in with `using`, read without calling it.
	 *
	 * @param o The receiver.
	 * @param f The method's name.
	 * @param from The receiver as it is written, or null where nothing says.
	 * @return A function calling it on the receiver, or null when there is none or the receiver may have a field of that
	 *         name that is merely null.
	 */
	function extensionValue(o:Dynamic, f:String, ?from:Expr):Dynamic {
		var first:Dynamic = o == null ? broughtFirst(from, f) : null;
		var holders:Null<Array<Dynamic>> = first != null ? [first] : (from != null && ScriptedTypedef.isBringing ? broughtAlong(from, o, f) : null) ?? extensionsOf(o, f, from);
		if (holders == null) {
			var under:Dynamic = isHandingOn(o, f) ? (cast o : ScriptedAbstractValue).under() : null;
			return under == null ? null : extensionValue(under, f);
		}
		if (first == null && !isWithout(o, f, from))
			return null;

		return closure((args, isCalled) -> callExtension(holders, o, f, args, isCalled));
	}

	/** @return Whether a value is one of an abstract that hands a name on to what it is underneath. */
	static function isHandingOn(o:Dynamic, f:String):Bool {
		return o is ScriptedAbstractValue && (cast o : ScriptedAbstractValue).owner.forwards(f);
	}

	/**
	 * @param o A value.
	 * @param by The class whose function a `using` brings for it.
	 * @param f The function.
	 * @return What that takes first: the value, or what it is underneath where only that fits.
	 */
	static function firstGiven(o:Dynamic, by:ScriptedClass, f:String):Dynamic {
		if (!(o is ScriptedAbstractValue))
			return o;

		var takes:Null<CType> = takenAt(by.methodType(f), 0);
		var on:Dynamic = o;
		while (takes != null && on is ScriptedAbstractValue && !Ways.isTaken(Shapes.ofBox(on), takes, by.interp))
			on = (cast on : ScriptedAbstractValue).under();
		return on;
	}

	/**
	 * @param o A value.
	 * @param f A name.
	 * @param from The value as it is written, or null where nothing says.
	 * @return Whether the value has no member of that name itself, which for null and a structure the type tells that it is
	 *         written as.
	 */
	function isWithout(o:Dynamic, f:String, from:Null<Expr>):Bool {
		var isMissing:Null<Bool> = TypeTools.isWithout(o, f);
		if (isMissing != null)
			return isMissing;

		var t:Null<CType> = from == null ? null : typeTold(from);
		return t != null && telling().isWithout(t, f);
	}

	/**
	 * @param o A value of a script's enum or abstract, an object of a script's class, or one of these types.
	 * @return The types its declaration brings along with `@:using`, or null for none.
	 */
	function boundExtensions(o:Dynamic):Null<Array<Dynamic>> {
		if (o is ScriptedEnumValue || o is ScriptedEnum) {
			var base:Dynamic = o is ScriptedEnum ? o : (cast o : ScriptedEnumValue).typeGetEnum();
			return base == null ? null : (cast base : ScriptedEnum).extensions(environment);
		}
		if (o is ScriptedAbstractValue)
			return (cast o : ScriptedAbstractValue).owner.impl.extensions(environment);
		if (o is ScriptedClass)
			return (cast o : ScriptedClass).extensions(environment);

		if (o is IScriptedInstance) {
			var base:Dynamic = Type.getClass(o);
			return (base is ScriptedClass) ? (cast base : ScriptedClass).extensions(environment) : null;
		}

		#if (hxscript_cppia || hxscript_hl)
		if (HaxeReflect.isEnumValue(o))
			return environment.enumOf(o)?.extensions(environment);
		return environment.sourceOf(o)?.extensions(environment);
		#else
		return null;
		#end
	}

	/**
	 * Calls a method brought in with `using`.
	 *
	 * What a host's static takes is not known here, so of several with the name each is tried until one takes the
	 * receiver. What the last one throws is the call's own error.
	 *
	 * @param holders The types that have it.
	 * @param o The receiver.
	 * @param f The method's name.
	 * @param args The call's arguments.
	 * @param isCalled Whether a script calls it.
	 * @return The call's result.
	 */
	function callExtension(holders:Array<Dynamic>, o:Dynamic, f:String, args:Array<Dynamic>, isCalled:Bool = true):Dynamic {
		var given:Array<Dynamic> = [holders[0] is ScriptedClass ? firstGiven(o, cast holders[0], f) : o].concat(args);
		writeBehind(args.length);
		if (!(holders[0] is ScriptedClass))
			given = given.map(AbstractTools.underlying);

		for (i in 0...holders.length - 1) {
			var t:Dynamic = holders[i];
			if (t is ScriptedClass)
				return handOn(t, get(t, f), given, isCalled);

			try {
				return callStatic(t, f, given, isCalled);
			} catch (e:Dynamic) {}
		}

		return callStatic(holders[holders.length - 1], f, given, isCalled);
	}

	/**
	 * @param t A type.
	 * @param f One of its static functions.
	 * @param args What to call it with.
	 * @param isCalled Whether a script calls it.
	 * @return What it answered.
	 */
	function callStatic(t:Dynamic, f:String, args:Array<Dynamic>, isCalled:Bool):Dynamic {
		var fun:Dynamic = get(t, f);
		var given:Array<Dynamic> = ArgumentTools.isLoose(fun, f, args) ? ArgumentTools.forMethod(t, f, args, this) : args;
		return t == Lambda && KEEPING.contains(f) ? askAll(t, fun, given) : handOn(t, fun, given, isCalled);
	}

	/**
	 * Calls the base's version of a method, on the instance.
	 *
	 * A method of the compiled base is reached through the instance, whose bridge hands the call to
	 * the script's override unless the method is noted here. The bridge takes the note away, so that
	 * the base's version calls the override again where it calls itself.
	 *
	 * The instance is also the receiver, since on JavaScript and neko a method read off it is unbound,
	 * and calling it on the `super` mirror ran the base's code against the mirror.
	 *
	 * @param instance The instance.
	 * @param f The method's name.
	 * @param fun The base's version of it.
	 * @param args The call arguments.
	 * @param isHosts Whether that version is the host's, not one of a script's class.
	 * @return The call result.
	 */
	function superCall(instance:IScriptedInstance, f:String, fun:Dynamic, args:Array<Dynamic>, isHosts:Bool):Dynamic {
		var noted:String = @:privateAccess instance.__func;
		@:privateAccess instance.__func = isHosts ? f : '';

		if (isHosts && ArgumentTools.isLoose(fun, f, args))
			args = ArgumentTools.forMethod(instance, f, args, this);

		var result:Dynamic = null;
		var failure:Null<haxe.Exception> = null;
		try {
			result = call(instance, fun, args);
		} catch (e:haxe.Exception) {
			failure = e;
		}

		@:privateAccess instance.__func = noted;
		if (failure != null)
			rethrow(failure);

		return result;
	}

	/**
	 * Invokes a function value with a receiver, resolving a `super` mirror to the base constructor
	 * (only inside a constructor).
	 *
	 * @param o The receiver (`this`).
	 * @param f The function value or `super` mirror.
	 * @param args The call arguments (boxed abstracts are unwrapped first).
	 * @param isCalled Whether a script calls it.
	 * @return The call result.
	 * @throws InterpException If a `super` call is made where none is valid.
	 */
	function call(o:Dynamic, f:Dynamic, args:Array<Dynamic>, isCalled:Bool = true):Dynamic {
		if (hxscript.debug.Metrics.on)
			hxscript.debug.Metrics.calls++;

		if (f is ScriptedAbstractValue) {
			var method:Null<String> = (cast f : ScriptedAbstractValue).owner.ops.get('()');
			if (method != null)
				return fcall(f, method, args);
			f = AbstractTools.underlying(f);
		}

		if (f is Reference) {
			switch (cast(f, Reference)) {
				case RSuper(locals, constructor, rebuilt):
					if (constructor == null) {
						error(EHasNoSuper);
					} else if (!superConstructorAllowed) {
						error(ECustom('Cannot call super constructor outside class constructor'));
					} else {
						f = constructor;

						/**
						 * A rebuilt base's constructor takes the host class's parameters, so the same
						 * placing a `new` of that class gets applies here: `super(label, held)` against
						 * `(label, ?tint, ?held)` means the first and the last.
						 */
						if (rebuilt != null)
							args = ArgumentTools.forConstructor(rebuilt, args, this);
					}
				default:
			}
		}

		if (f != null && !Reflect.isFunction(f))
			error(ECustom(hxscript.error.Hint.typeName(f) + ' is not a function'));

		if (f != Std.string)
			unboxed(args);

		return handOn(o, f, args, isCalled);
	}

	/** The functions of the standard library that keep what the function given to them answers. */
	static var KEEPING(default, never):Array<String> = ['map', 'mapi', 'flatMap', 'fold', 'foldi'];

	/** The function a script calls, until it starts. It answers a value of an abstract in its box, and what is underneath to everybody else. */
	static var asked:Dynamic = null;

	/** How many calls deep a function runs that keeps for the script what the functions it calls answer, or -1. */
	static var askedAt:Int = -1;

	/**
	 * Calls a function for a script.
	 *
	 * @param o The receiver.
	 * @param f The function.
	 * @param args Its arguments.
	 * @return What it answered, a value of an abstract in its box.
	 */
	public static inline function ask(o:Dynamic, f:Dynamic, args:Array<Dynamic>):Dynamic {
		asked = f;
		askedAt = -1;
		var answer:Dynamic = Reflect.callMethod(o, f, args);
		written = null;
		return Lending.back(answer);
	}

	/**
	 * Calls the function inside one that wraps it.
	 *
	 * @param o The receiver.
	 * @param f The function.
	 * @param args Its arguments.
	 * @param isCalled Whether a script calls the one around it. If not, this one is called as that was.
	 * @return What it answered.
	 */
	public static inline function handOn(o:Dynamic, f:Dynamic, args:Array<Dynamic>, isCalled:Bool):Dynamic {
		return isCalled ? ask(o, f, args) : Reflect.callMethod(o, f, args);
	}

	/** Like `ask`, for a function that keeps for the script what the functions given to it answer. */
	static function askAll(o:Dynamic, f:Dynamic, args:Array<Dynamic>):Dynamic {
		asked = f;
		askedAt = Blame.depth;
		return Reflect.callMethod(o, f, args);
	}

	/** Like `ask`, for a function that takes what a type parameter stands for, which is none of what it can be converted from. */
	static function askAsIs(f:Dynamic, args:Array<Dynamic>):Dynamic {
		asked = null;
		askedAt = Blame.depth;
		return Reflect.callMethod(null, f, args);
	}

	/**
	 * @param work Calls a function of a script with its arguments, the values of abstracts among them in their boxes, and
	 *             is told whether they come from a script.
	 * @return It as a function, which gives a value of an abstract in its box to a script alone.
	 */
	public static function closure(work:(args:Array<Dynamic>, isCalled:Bool)->Dynamic):Dynamic {
		var f:Dynamic = null;
		f = Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic {
			var level:Int = askedAt;
			var isCalled:Bool = asked == f;
			var isAsked:Bool = isCalled || level == Blame.depth;
			asked = null;
			var boxes:Null<Array<Dynamic>> = takePassing();
			var answer:Dynamic = work(boxes == null ? args : rewrapped(args, boxes), isCalled);
			askedAt = level;
			return isAsked ? answer : giving(f, answer);
		});
		return f;
	}

	/**
	 * The class that owns a scripted class's statics.
	 *
	 * @param o The value a field is being read from, written to, or called on.
	 * @return The compiled class standing in for it, or `o` unchanged.
	 */
	function staticHost(o:Dynamic):Dynamic {
		if (o is ScriptedTypedef)
			return staticHost((cast o : ScriptedTypedef).alias);

		#if (hxscript_cppia || hxscript_hl)
		if (environment != null && environment.substituting && o is ScriptedClass) {
			var native:Class<Dynamic> = environment.compiled.get((cast o : ScriptedClass).path);
			if (native != null)
				return native;
		}
		#end
		return o;
	}

	/** @return A map with nothing in it for the keys a type names, or one that takes the kind of its first key. */
	function empty(t:Null<CType>):Dynamic {
		var made:Dynamic = t == null ? null : emptyMap(t);
		return made == null ? new AnyMap() : made;
	}

	/**
	 * Builds an instance of a type named by path.
	 *
	 * @param cl The type's path as written.
	 * @param args Constructor arguments.
	 * @param t The type that is written for it or expected of it, which tells what is given for type parameters, if one is.
	 * @return The new instance.
	 */
	function cnew(cl:String, args:Array<Dynamic>, ?t:CType):Dynamic {
		var c:Dynamic = null;

		/** `Map` is Haxe's unless the module imported a class of that name, or its package has one. */
		if (cl == 'Map' || cl == 'haxe.ds.Map') {
			c = ownMap(cl);
			if (c == null)
				return empty(t);
		} else {
			var isOwn:Bool = t.match(CTPath(['Dynamic'], [CTNamed(_ == cl => true, _)]));
			c = cl == 'Dynamic' || isOwn ? null : typeNamed(cl);
			if (TypeParams.any && (c is ScriptedTypedef || c is ScriptedClass && (cast c : ScriptedClass).isGeneric)) {
				var named:Null<ScriptedTypedef> = typedefNamed(cl);
				if (named != null && named.alias is ScriptedClass) {
					c = named.alias;
					if (classGiven(t, c) == null)
						t = CTPath(cl.split('.'), null);
				}
			}
			if (c == null && t != null && TypeParams.isName(t))
				switch (given(t)) {
					case CTPath(path, params) if (path[0] != 'Dynamic'): return cnew(path.join('.'), args, CTPath(path, params));
					case _:
				}
			if (c == null) {
				if (cl == 'Dynamic' || Config.globalVariables.exists(cl))
					error(ECustom('$cl has no constructor'));
				c = TypeTools.resolve(cl, environment) ?? resolve(cl);
			}
		}

		return construct(c, args, t);
	}

	/**
	 * Builds an instance of a class with type parameters, which is told what is given for them.
	 *
	 * @param c The class.
	 * @param args Constructor arguments.
	 * @param t See `cnew`.
	 * @param native What it was compiled to, or null.
	 * @param isCalled See `construct`.
	 * @return The new instance.
	 */
	function constructGeneric(c:ScriptedClass, args:Array<Dynamic>, t:Null<CType>, ?native:Class<Dynamic>, isCalled:Bool = true):Dynamic {
		var before = TypeParams.made;
		var given:Null<Array<CType>> = classGiven(t, c) ?? TypeParams.told(c, args);
		if (given != null && (ownArgs != null || typeArgs != null) && TypeParams.mentionsAny(given))
			given = given.map(one -> stood(one) ?? one);
		if (offered != null && offered.of == c)
			given = given == null ? offered.given : [for (i => one in given) TypeParams.isName(one) ? offered.given[i] ?? one : one];
		offered = null;
		TypeParams.made = {of: c.path, given: given};

		var made:Dynamic = null;
		var failure:Null<haxe.Exception> = null;
		try {
			if (native != null)
				made = Type.createInstance(native, c.border.member('new')?.into(args, isCalled) ?? unboxed(args));
			else {
				args = c.border.member('new')?.boxed(args) ?? args;
				made = Type.createInstance(c, ArgumentTools.forConstructor(c, args, this));
			}
		} catch (e:haxe.Exception) {
			failure = e;
		}

		TypeParams.made = before;
		if (failure != null)
			rethrow(failure);
		return made;
	}

	/**
	 * Builds an instance of a type.
	 *
	 * @param c The type.
	 * @param args Constructor arguments.
	 * @param t See `cnew`.
	 * @param isCalled Whether they come from a script, whose values are converted to what the constructor takes.
	 * @return The new instance.
	 */
	function construct(c:Dynamic, args:Array<Dynamic>, ?t:CType, isCalled:Bool = true):Dynamic {
		if (c is ScriptedTypedef)
			c = (cast c : ScriptedTypedef).alias ?? c;

		if (canDefer && c is IScriptedType && !c.initialized)
			ready(c);

		#if (hxscript_cppia || hxscript_hl)
		if (c is ScriptedClass && environment != null && environment.substituting) {
			var native:Class<Dynamic> = environment.compiled.get((cast c : ScriptedClass).path);
			if (native != null) {
				if (TypeParams.asks && (cast c : ScriptedClass).isGeneric)
					return constructGeneric(cast c, args, t, native, isCalled);
				return Type.createInstance(native, (cast c : ScriptedClass).border.member('new')?.into(args, isCalled) ?? unboxed(args));
			}
		}
		#end

		if (c is ScriptedAbstract)
			return (cast c : ScriptedAbstract).create(args, t == null ? null : givenIn(t, cast c));

		if (c == haxe.ds.EnumValueMap)
			return new ScriptedEnumMap();

		if (TypeParams.any && c is ScriptedClass && (cast c : ScriptedClass).isGeneric)
			return constructGeneric(cast c, args, t);

		if (c is ScriptedClass)
			args = (cast c : ScriptedClass).border.member('new')?.boxed(args, isCalled) ?? args;

		return Type.createInstance(c, ArgumentTools.forConstructor(c, args, this));
	}
}

/**
 * An iterator over a scripted object's own `hasNext` and `next`.
 *
 * The two closures are taken once, from the instance's slots, and each already knows its receiver.
 * That is what makes this work where handing the object itself to a `for` does not: the loop calls
 * an ordinary function value rather than dispatching a method name against a native object that
 * never declared one.
 */
private class SlotIterator {
	/** The object's own `hasNext`, bound to it. */
	var more:Dynamic;

	/** The object's own `next`, bound to it. */
	var take:Dynamic;

	/**
	 * @param more The bound `hasNext`.
	 * @param take The bound `next`.
	 */
	public function new(more:Dynamic, take:Dynamic) {
		this.more = more;
		this.take = take;
	}

	/** @return Whether anything is left. */
	public function hasNext():Bool {
		return @:privateAccess Interp.ask(null, more, []) == true;
	}

	/** @return The next value. */
	public function next():Dynamic {
		return @:privateAccess Interp.ask(null, take, []);
	}
}

/** What null becomes in the parameters of a function and in its answer, where that is 0 or false, and what numbers become in them. */
private typedef Blanks = {
	/** That of each parameter, null for those that keep it. */
	var takes:Array<Dynamic>;

	/** The type of each that takes a number or a truth value, null for the others. */
	var kinds:Array<Null<CType>>;

	/** That of the answer, or null. */
	var gives:Dynamic;
}
