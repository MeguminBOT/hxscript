package hxscript.types;

import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Border;
import hxscript.runtime.Interp;
import hxscript.runtime.Origin;
import hxscript.runtime.Reference;
import hxscript.runtime.Vacant;
import hxscript.runtime.Variable;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Outline;
import hxscript.syntax.Spot;
import hxscript.Environment;
import hxscript.Module;
#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Step;
#end

using StringTools;
using hxscript.types.TypeCollection;

/**
 * The runtime representation of a script-declared `class`. It holds the class's own interpreter
 * (for statics and shared state), resolves its base and interfaces, and implements the reflection
 * and type interfaces so `TypeProxy`/`ReflectProxy` treat it like a native class. Instances
 * are backed by a generated bridge that forwards native calls into this scripted definition.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.IScriptedInstance)
class ScriptedClass implements IScriptedType implements ICustomReflection implements ICustomClassType {
	/** The class's fully-qualified path. */
	public var path:String;

	/** The class's short name. */
	public var name:String;

	/** The module that declares this class. */
	public var module:Module;

	/** The class's package segments. */
	public var pack:Array<String>;

	/** When true, instance-method errors are caught and reported instead of thrown (see `onInstanceError`). */
	public var safe:Bool = false;

	/** When true, all statics are snapshotted on reload (as if every one were `@:snapshot`). */
	public var snapshotAll:Bool = false;

	/** The class's own interpreter, hosting its statics and initializer. */
	public var interp:Interp;

	/** Instance methods a backend compiled, as binders taking an instance. Null until one fills it. */
	public var compiledMembers:Null<Map<String, Dynamic>> = null;

	/**
	 * Which position each of an instance's slots holds, shared by every instance of this class.
	 *
	 * Null until a backend that wants indexed storage asks for it. The order is whatever the first
	 * instance bound, which is the order the bridge binds fields in and is therefore the same for
	 * every instance of the class.
	 */
	public var slotIndex:Null<Map<String, Int>> = null;

	/** The names, in slot order. */
	public var slotNames:Null<Array<String>> = null;

	/**
	 * Binds one of this class's compiled instance methods to an instance.
	 *
	 * @param name The method.
	 * @param instance What to bind it to.
	 * @return The bound closure, or null when nothing compiled that method.
	 */
	public function boundMember(name:String, instance:Dynamic):Null<Dynamic> {
		if (compiledMembers == null)
			return null;

		var make:Null<Dynamic> = compiledMembers.get(name);
		return make == null ? null : make(instance);
	}

	/** The resolved base (a scripted class or a native class), resolved lazily and cached. */
	public var extending(get, never):Dynamic;

	/** The concrete class used to allocate instances (the base's instance class or the generated bridge). */
	public var instanceClass(get, never):Dynamic;

	/** Resolved `implements` entries: scripted interfaces and native interface classes. */
	public var interfaces(default, null):Array<Dynamic> = [];

	/** Members declared `private`, or null when the class declares none. */
	public var privateFields(default, null):Array<String> = null;

	/** The instance methods the class declares, its constructor left out. */
	public var methods(default, null):Array<String> = [];

	/**
	 * The statics that are methods of an abstract's value, which they take as an argument named `this`. Null for a class.
	 */
	public var receivers(default, null):Null<Map<String, Bool>> = null;

	/** @return Whether a function or a property of an abstract is asked of one of its values. */
	public function isReceiver(name:String):Bool {
		return receivers != null && (receivers.exists(name) || receivers.exists('get_$name') || receivers.exists('set_$name'));
	}

	/**
	 * What `@:allow` names, by the member it sits on, `''` for one on the class itself. Null when the
	 * class has none.
	 */
	var allowances:Map<String, Array<String>> = null;

	/** What `@:access` names on the class, under an empty name, and on each of its members. */
	var reached:Null<Map<String, Array<String>>> = null;

	/** Its path as `@:allow` and `@:access` name it, where Haxe leaves out what keeps the private classes of two modules apart. */
	var plain:String;

	/** The paths of all it extends and implements, as `@:allow` and `@:access` name them, once that was asked for. */
	var above:Null<Array<String>> = null;

	/** The parsed class declaration. */
	var decl:ClassDecl;

	/** Static variable slots, keyed by name. */
	var __vars:Map<String, Variable> = [];

	/** What `@:using` on the declaration names, once asked for. */
	var bound:Null<Array<Dynamic>> = null;

	/** Whether `bound` has been filled in. */
	var boundResolved:Bool = false;

	/** The bridge of the host class it extends in the end, or null. */
	var hostBase(get, never):Dynamic;

	/** Whether it or a class above it has a method of `ScriptedIterable`. */
	var walkable:Bool = false;

	/** Cached resolved base type. */
	var _extending:Dynamic = null;

	/** Whether `_extending` has been resolved yet. */
	var _extendingResolved:Bool = false;

	/** The class of the host it extends without a bridge, which only compiled code can, or null. */
	var unbridged:Null<Class<Dynamic>> = null;

	/** Whether the host class at the top has no constructor, so that no constructor calls `super`. */
	var isOverBare:Bool = false;

	/** Whether it is started for a compiler alone, which needs no bridge. */
	var isForCompiler:Bool = false;

	/** The first values of its variables, looked for when the first instance is made. */
	public var firstValues(get, null):Null<FirstValues> = null;

	/** The host class whose constructor an instance is made with, when no script class of its lineage declares one. */
	var hostConstructed:Dynamic = null;

	/** Whether `hostConstructed` has been looked for yet. */
	var hostConstructedKnown:Bool = false;

	/** True if initialization failed. */
	public var failed:Bool = false;

	/** What initialization failed with, or null. */
	public var failure:Null<String> = null;

	/** True once the class has finished initializing. */
	public var initialized:Bool = false;

	/** True while the class is initializing (guards re-entrancy). */
	public var initializing:Bool = false;

	/** Whether the class is set up. It can be used then, although its statics may still wait for their first values. */
	public var usable(default, null):Bool = false;

	/** The statics that still have to be given their first value, each with whether it does not wait for another one. */
	var unfilled:Null<Map<String, Bool>> = null;

	/** What gives its statics their first values. */
	var starter:Starter;

	/** Whether its `static function __init__` has had its turn. */
	var isOpened:Bool = false;

	/** Whether its turn for the first values of its statics has come. */
	public var hasBegun(default, null):Bool = false;

	/** The abstract it holds the functions of, or null. */
	var holding:Null<ScriptedAbstract> = null;

	/** The statics that were given their values before anything ran, as Haxe has constants. */
	var fixed:Map<String, Bool> = new Map();

	/** Whether only the order of its first values was found out, for bytecode that gives them itself. */
	var isRecorded:Bool = false;

	/** Whether the interpreter has made an object of it. */
	public var hasObjects:Bool = false;

	#if (hxscript_cppia || hxscript_hl)
	/** What gives its statics their first values in compiled form, by the names of `compile.Step`. Null while it is interpreted. */
	var steps:Null<Map<String, Void->Void>> = null;

	/** The static functions that are `dynamic` as they are declared, whatever was put in their place since. */
	var dynamics:Map<String, Dynamic> = new Map();
	#end

	/** The first static initialiser that threw when the class was started, as `field: message`, or null. */
	public var staticFailure(default, null):Null<String> = null;

	/**
	 * Creates the runtime class from its declaration and gives it a deferring interpreter.
	 *
	 * @param decl The parsed class declaration.
	 * @param module The declaring module, if any.
	 */
	public function new(decl:ClassDecl, ?module:Module) {
		this.name = decl.name;
		this.pack = TypeTools.packOf(module, decl.isPrivate);
		this.module = module;
		this.decl = decl;

		path = TypeTools.pathToString(name, pack);
		plain = TypeTools.pathToString(name, module?.pack);
		StructInit.note(decl);
		TypeParams.note(decl.params);
		TypeParams.ask(decl.asks);
		for (field in decl.fields)
			switch (field.kind) {
				case KFunction(fun): TypeParams.ask(fun.asks);
				case KVar(_):
			}

		interp = Type.createInstance(Config.interpClass, []);
		interp.canDefer = true;
		Lending.start();
	}

	/**
	 * Initializes the class: sets it up, and has its statics given their first values as soon as every type is that is
	 * being set up together with it.
	 *
	 * @param env The world the class initializes against, if any.
	 * @param baseInterp An interpreter whose imports/usings/variables are inherited, if any.
	 * @param restore Whether to restore `@:snapshot` statics from a previous run.
	 */
	public function init(?env:Environment, ?baseInterp:Interp, restore:Bool = true):Void {
		setUp(env, baseInterp, restore);
		starter.launch(this);
	}

	/**
	 * Sets the class up: reads its metadata, sets up the class it extends, and verifies that every `override` matches an
	 * inherited member (and that no non-overriding field shadows one).
	 *
	 * @param env The world the class initializes against, if any.
	 * @param baseInterp An interpreter whose imports/usings/variables are inherited, if any.
	 * @param restore Whether to restore `@:snapshot` statics from a previous run.
	 */
	function setUp(?env:Environment, ?baseInterp:Interp, restore:Bool = true):Void {
		starter = module == null ? new Starter(env) : env != null ? env.starter : module.starter;
		isOpened = false;
		hasBegun = false;
		isRecorded = false;
		fixed = new Map();
		#if (hxscript_cppia || hxscript_hl)
		dynamics = new Map();
		#end
		_extending = null;
		_extendingResolved = false;
		hostConstructed = null;
		hostConstructedKnown = false;
		firstValues = null;
		boundResolved = false;
		staticFailure = null;
		untouched = null;
		usable = false;
		unfilled = null;

		privateFields = null;
		methods = [];
		receivers = null;
		for (field in decl.fields) {
			switch (field.kind) {
				case KFunction(fun) if (fun.args.length > 0 && fun.args[0].name == 'this'):
					receivers ??= new Map();
					receivers.set(field.name, true);
				case _:
			}

			if (field.name != 'new' && field.kind.match(KFunction(_)) && !field.access.contains(AStatic))
				methods.push(field.name);

			if (!field.access.contains(APrivate))
				continue;

			if (privateFields == null)
				privateFields = [];
			privateFields.push(field.name);
		}

		allowances = null;
		reached = null;
		above = null;
		for (meta in decl.meta)
			allow('', meta);
		for (field in decl.fields)
			if (field.meta != null)
				for (meta in field.meta)
					allow(field.name, meta);

		interp.environment = env;
		interp.ownerClass = this;
		interp.setDefaults(true, baseInterp == null);

		if (baseInterp != null) {
			for (u in baseInterp.usings)
				interp.usings.push(u);
			for (k => i in baseInterp.imports)
				interp.imports.set(k, i);
			interp.typedefs = baseInterp.typedefs?.copy();
			for (k => v in baseInterp.variables)
				if (!interp.variables.exists(k))
					interp.variables.set(k, v);
		}

		/**
		 * The package the declaring module is in, so a class reaches its own siblings by bare name
		 * the way Haxe does. A class runs on an interpreter of its own rather than the module's, and
		 * only the module's had been told which package it was.
		 */
		interp.packagePath = (module == null || module.pack == null) ? (baseInterp == null ? '' : baseInterp.packagePath) : module.pack.join('.');

		__vars = new Map();
		known = null;
		interp.members = __vars;
		interp.stack.stack.resize(0);
		interp.pushStack(hxscript.runtime.ScriptStack.StackItem.SModule(module?.path ?? name), null, __vars);

		safe = false;
		snapshotAll = false;
		for (meta in decl.meta) {
			safe = (safe || meta.name == ':safe');
			snapshotAll = (snapshotAll || meta.name == ':snapshot');
		}

		StructInit.complete(this);

		var overridingFields:Array<String> = [];
		var knownFields:Array<String> = [];
		var members:Map<String, FieldDecl> = [];

		for (field in decl.fields) {
			var f:String = field.name;

			if (f == 'new')
				continue;

			if (hxscript.macro.Scripted.ignoreFields.contains(f)) {
				throw 'Field $f reserved for internal use!!! - hxScript';
			} else if (knownFields.contains(f)) {
				throw 'Duplicate class field declaration: $name.$f';
			} else {
				knownFields.push(f);
				if (field.access.contains(AOverride))
					overridingFields.push(f);
			}

			if (!field.access.contains(AStatic)) {
				members.set(f, field);
				continue;
			}

			var l:Variable = {ref: null};

			switch (field.kind) {
				case KFunction(_):
					l.access = field.access;
				case KVar(v):
					if (isStored(field, v))
						l.ref = interp.unsetHere(v.type);
					if (v.get != null) {
						l.get = v.get;
						Interp.noteAccessor(v.get);
					}
					if (v.set != null) {
						l.set = v.set;
						Interp.noteAccessor(v.set);
					}
					if (v.isFinal != null)
						l.isFinal = v.isFinal;
			}

			__vars.set(f, l);
		}

		/**
		 * Every static function before any static's initialiser, as Haxe has them: an initialiser may
		 * call a function declared below it, and built in declaration order that function was still
		 * null when the initialiser ran.
		 */
		for (field in decl.fields) {
			if (field.name == 'new' || !field.access.contains(AStatic))
				continue;

			switch (field.kind) {
				case KFunction(fun):
					var body:Expr = fun.expr ?? Construction.unimplemented(this, field.name, interp);
					__vars.set(field.name, {ref: interp.buildFunction(field.name, fun.args, body, fun.ret, __vars, fun.asks == null ? null : fun.params)});
					#if (hxscript_cppia || hxscript_hl)
					if (field.access.contains(ADynamic))
						dynamics.set(field.name, __vars.get(field.name).ref);
					#end
				case KVar(_):
			}
		}

		var foundOverridingFields:Array<String> = [];
		var inheritedFields:Array<String> = [];
		/**
		 * Holds this class's members against those of a class of the host there is no bridge for.
		 *
		 * @param host The class.
		 */
		function unbridgedCheck(host:Class<Dynamic>):Void {
			for (field in Type.getInstanceFields(host)) {
				if (!inheritedFields.contains(field))
					inheritedFields.push(field);
				if (overridingFields.contains(field) && !foundOverridingFields.contains(field))
					foundOverridingFields.push(field);
			}
		}

		/**
		 * Holds this class's members against those of an ancestor and of every one above it.
		 *
		 * @param extending The class being extended.
		 */
		function overrideFieldCheck(extending:Dynamic) {
			if (extending is ScriptedClass) {
				var extend:ScriptedClass = cast extending;

				for (field in extend.decl.fields) {
					var f:String = field.name;

					if (f == 'new' || field.access.contains(AStatic))
						continue;

					if (!inheritedFields.contains(f))
						inheritedFields.push(f);

					if (overridingFields.contains(f)) {
						if (!foundOverridingFields.contains(f))
							foundOverridingFields.push(f);
					} else if (members.exists(f)) {
						switch (field.kind) {
							case KFunction(fun):
								redeclared(members.get(f), extend.path, fun.expr == null);
							case KVar(_):
								checkVariable(members.get(f), extend.path);
								throw 'Field $f should be declared with \'override\' since it is inherited from superclass ${extend.path}';
						}
					}
				}

				if (extend.extending != null)
					overrideFieldCheck(extend.extending);
				else if (extend.unbridged != null)
					unbridgedCheck(extend.unbridged);
			} else if (unbridged != null) {
				unbridgedCheck(unbridged);
			} else {
				var cls = instanceClass;
				if (cls == null)
					return;

				var instanceFields:Array<String> = (cls.instanceFields ?? Type.getInstanceFields(cast cls));
				var inlinedFields:Array<String> = cls.inlinedFields;
				var unexposedFields:Array<String> = cls.unexposedFields;

				for (field in instanceFields) {
					if (hxscript.macro.Scripted.ignoreFields.contains(field))
						continue;

					if (!inheritedFields.contains(field))
						inheritedFields.push(field);

					if (overridingFields.contains(field)) {
						if (inlinedFields?.contains(field)) {
							throw 'Field $field is inlined and cannot be overridden';
						} else if (unexposedFields?.contains(field)) {
							throw 'Field $field is unexposed and cannot be overridden';
						}

						if (!foundOverridingFields.contains(field))
							foundOverridingFields.push(field);
					} else if (members.exists(field)) {
						checkVariable(members.get(field), cls.getBaseClass());
						if (inlinedFields?.contains(field) || unexposedFields?.contains(field))
							throw 'Field $field of ${cls.getBaseClass()} cannot be overridden';
						redeclared(members.get(field), cls.getBaseClass(), false);
					}
				}
			}
		}
		startBases(env);

		walkable = (extending is ScriptedClass && (cast extending : ScriptedClass).walkable)
			|| Lambda.exists(methods, name -> ScriptedIterable.METHODS.contains(name));

		isOverBare = hostBase != null && TypeCollection.isBare(hostClass());
		if (decl.extend != null && hostBase != null && !isOverBare) {
			for (field in decl.fields) {
				if (field.name != 'new')
					continue;

				switch (field.kind) {
					case KFunction(fun):
						if (!callsSuper(fun.expr))
							throw 'Missing super constructor call in $name.new';
					default:
				}
			}
		}

		Inlined.note(this);
		alone = null;
		vacant = null;

		overrideFieldCheck(extending);
		if (foundOverridingFields.length < overridingFields.length) {
			for (f in overridingFields) {
				if (!foundOverridingFields.contains(f))
					throw 'Field $f is declared \'override\' but doesn\'t override any field';
			}
		}

		interfaces = [];
		if (decl.implement != null) {
			for (t in decl.implement) {
				var i:Dynamic = ScriptedTools.resolveInterface(t, module, interp);
				if (i == null)
					continue;

				if (i is ScriptedInterface) {
					var scripted:ScriptedInterface = cast i;

					if (scripted.module != null && !scripted.initializing && !scripted.initialized && !scripted.failed)
						scripted.module.startType(env, scripted);

					for (f in scripted.requiredFields()) {
						if (decl.isAbstract != true && !knownFields.contains(f) && !inheritedFields.contains(f))
							throw 'Field $f needed by ${scripted.name} is missing';
					}
				}

				interfaces.push(i);
			}
		}

		isRestoring = restore;
		restored = new Map();
		unfilled = new Map();
		usable = true;

		for (field in decl.fields)
			switch (field.kind) {
				case KVar(v) if (field.access.contains(AStatic)):
					unfilled.set(field.name, true);
					if (v.expr == null && !goesOn(field, v))
						give(field.name, true);
				case _:
			}
	}

	/** @return Whether a static takes over what it held in the world before. */
	function goesOn(field:FieldDecl, v:VarDecl):Bool {
		return isRestoring && isStored(field, v) && isSnapshot(field) && Snapshot.has(path, field.name);
	}

	#if (hxscript_cppia || hxscript_hl)
	/** @return Whether a static goes on with what it held before when the class is compiled now. */
	public function takesOver(field:FieldDecl, v:VarDecl):Bool {
		if (lacks(field.name))
			return goesOn(field, v);
		return hasBegun && !isRecorded && isStored(field, v) && !fixed.exists(field.name);
	}

	/** @return Whether another function was put in the place of a static one that is `dynamic`. */
	public function isRebound(name:String):Bool {
		return !isRecorded && dynamics.exists(name) && __vars.get(name).r != dynamics.get(name);
	}

	/** @return The statics that go on with what they hold by now when the class is compiled. */
	function carried():Array<String> {
		return [
			for (field in decl.fields)
				if (field.access.contains(AStatic))
					switch (field.kind) {
						case KVar(v) if (hasBegun && takesOver(field, v)): field.name;
						case KFunction(_) if (isRebound(field.name)): field.name;
						case _: continue;
					}
		];
	}

	/** Takes what gives the statics their first values in compiled form. */
	function take(steps:Map<String, Void->Void>):Void {
		this.steps = steps;
		var names:Array<String> = carried();
		var home:Class<Dynamic> = standIn();
		for (name in dynamics.keys())
			dynamics.set(name, Reflect.field(home, name));

		for (name in names) {
			var step:Null<Void->Void> = steps.get(name + Step.KEPT);
			if (step != null)
				attempt(name, firstOf(name), step, true);
		}
		if (hasBegun || names.length > 0)
			handOver();
	}

	/** @return What a variable is declared with, or null. */
	function firstOf(name:String):Null<Expr> {
		for (field in decl.fields)
			switch (field.kind) {
				case KVar(v) if (field.name == name): return v.expr;
				case _:
			}
		return null;
	}

	/**
	 * Has the functions the interpreter made of this class before, which something may still hold, use the statics of the
	 * compiled one. They find them as they would those of another class that are imported.
	 */
	function handOver():Void {
		if (interp.members != __vars)
			return;

		alone = null;
		vacant = null;

		var seen:Map<String, Variable> = __vars;
		__vars = seen.copy();
		for (field in decl.fields)
			switch (field.kind) {
				case KVar(v) if (field.access.contains(AStatic) && isStored(field, v) && !fixed.exists(field.name)):
					reachOver(seen, field.name);
				case KFunction(_) if (dynamics.exists(field.name)):
					reachOver(seen, field.name);
				case _:
			}
	}

	/** Has a static found in the compiled class rather than among some names. */
	inline function reachOver(seen:Map<String, Variable>, name:String):Void {
		seen.remove(name);
		interp.imports.set(name, RProperty(this, name));
	}

	/** Goes back to what a class holds that was compiled from this one before, so that another one can go on with it. */
	function recall():Void {
		var home:Null<Class<Dynamic>> = hasBegun ? standIn() : null;
		if (home == null)
			return;

		for (field in decl.fields)
			switch (field.kind) {
				case KVar(v) if (field.access.contains(AStatic) && isStored(field, v)):
					__vars.get(field.name).r = Reflect.field(home, field.name);
				case KFunction(_) if (dynamics.exists(field.name)):
					__vars.get(field.name).r = Reflect.field(home, field.name);
				case _:
			}
	}

	/** Gives the statics that are declared without a first value what those of a new class have, when another world has used the compiled one. */
	function clear():Void {
		var home:Null<Class<Dynamic>> = standIn();
		if (home == null || hasBegun)
			return;

		for (field in decl.fields)
			switch (field.kind) {
				case KVar(v) if (field.access.contains(AStatic) && v.expr == null && isStored(field, v)):
					Reflect.setField(home, field.name, border.given(field.name, __vars.get(field.name).r));
				case _:
			}
	}

	/** @return Whether a static is one that is declared and gets its first value when its turn comes. */
	function awaits(name:String):Bool {
		if (name == Step.START || name.endsWith(Step.KEPT))
			return true;
		for (field in decl.fields)
			if (field.name == name)
				return field.kind.match(KVar({expr: _ != null => true})) && !fixed.exists(name);
		return false;
	}
	#end

	/** @return Whether it has a `static function __init__`. */
	function starts():Bool {
		return Lambda.exists(decl.fields, field -> field.name == '__init__' && field.access.contains(AStatic) && field.kind.match(KFunction(_)));
	}

	/** Runs `static function __init__`. */
	function start():Void {
		if (starter.isRecording) {
			note('__init__');
			return;
		}

		for (field in decl.fields)
			switch (field.kind) {
				case KFunction(fun) if (field.name == '__init__' && field.access.contains(AStatic)):
					var run:Void->Void = () -> Reflect.callMethod(null, __vars.get('__init__').r, []);
					#if (hxscript_cppia || hxscript_hl)
					if (steps != null)
						run = steps.get(Step.START) ?? run;
					#end
					attempt(field.name, fun.expr, run, true);
				case _:
			}
	}

	/** Notes the place of a static among all of them. */
	function note(name:String):Void {
		unfilled.remove(name);
		ranks.set(name, ranked++);
	}

	/** @return The statics without a first value, in the order they are declared. */
	function lacking():Array<String> {
		return unfilled == null || !unfilled.keys().hasNext() ? [] : [for (field in decl.fields) if (unfilled.exists(field.name)) field.name];
	}

	/** Notes that a static waits for another one before it can get its first value. */
	function hold(name:String):Void {
		unfilled.set(name, false);
	}

	/**
	 * @param name The name of a static, or null.
	 * @return Whether it waits for another one before it can get its first value.
	 */
	public function waits(name:Null<String>):Bool {
		return name != null && unfilled != null && unfilled.get(name) == false;
	}

	/** Notes that its statics have had their turn. */
	function finish():Void {
		isRecorded = starter.isRecording;
		initializing = false;
		initialized = true;
		if (holding != null) {
			holding.initializing = false;
			holding.initialized = true;
		}
	}

	/**
	 * Gives a static its first value, or what it held in the world before when it goes on with that.
	 *
	 * @param name The static.
	 * @param isLast Whether it takes everything as it is, rather than having to wait for a type that needs it itself.
	 * @return Whether it has it now.
	 */
	function give(name:String, isLast:Bool):Bool {
		if (starter.isRecording && !fixed.exists(name)) {
			note(name);
			return true;
		}

		for (field in decl.fields)
			switch (field.kind) {
				case KVar(v) if (field.name == name):
					#if (hxscript_cppia || hxscript_hl)
					if (steps != null)
						return attempt(name, v.expr, steps.get(goesOn(field, v) ? name + Step.KEPT : name) ?? () -> {}, true);
					#end
					var stored:Bool = isStored(field, v);
					return attempt(name, v.expr, function():Void {
						var slot:Variable = __vars.get(name);
						var before:Null<Snapshot> = goesOn(field, v) ? new Snapshot(interp.environment) : null;
						var held:Dynamic = before?.of(path, name);
						if (before != null && interp.goOn(slot, v, held, before.isForeign))
							restored.set(name, true);
						else
							interp.fill(slot, v, __vars, stored, name);
					}, isLast);
				case _:
			}
		return true;
	}

	/** Whether statics marked `@:snapshot` go on with what they held in the world before. */
	var isRestoring:Bool = false;

	/** The statics that went on with what they held in the world before. */
	public var restored(default, null):Map<String, Bool> = new Map();

	/** @return Whether a static survives a reload. */
	function isSnapshot(field:FieldDecl):Bool {
		return snapshotAll || Lambda.exists(field.meta ?? [], entry -> entry.name == ':snapshot');
	}

	/** How many statics of all classes have got their first value. */
	static var ranked:Int = 0;

	/** The place of each static among all of them, in the order they got their first values. */
	public var ranks(default, null):Map<String, Int> = new Map();

	/**
	 * Runs a part of what gives the class its first values.
	 *
	 * @param name The static it is for.
	 * @param written What the script says there.
	 * @param run The part.
	 * @param isLast Whether it takes everything as it is, rather than having to wait for a type that needs it itself.
	 * @return Whether it ran to its end. When it did not, it has to run again later.
	 */
	function attempt(name:String, written:Null<Expr>, run:Void->Void, isLast:Bool):Bool {
		var failure:Null<haxe.Exception> = null;
		var around:Int = Interp.deferring;
		var outer:Null<ScriptedClass> = Interp.filling;
		var isPutOff:Bool = false;
		Interp.deferring = isLast ? 0 : 1;
		Interp.filling = this;
		try {
			run();
		} catch (d:Defer) {
			isPutOff = true;
		} catch (e:haxe.Exception) {
			failure = e;
		}
		Interp.deferring = around;
		Interp.filling = outer;
		if (isPutOff)
			return false;

		note(name);
		if (failure == null)
			return true;

		staticFailure ??= '$name: ${failure.message}';
		threw(failure, name);
		onExpressionError(failure, name, written);
		return true;
	}

	/**
	 * @param field The name of a static, or null.
	 * @return Whether it still has to be given its first value.
	 */
	public function lacks(field:Null<String>):Bool {
		return field != null && unfilled != null && unfilled.exists(field);
	}

	/**
	 * Makes it ready for code that is about to use it.
	 *
	 * @param field The name of what is used, or null.
	 * @return Whether that can be used. It can not while it is a static that waits for its first value.
	 */
	public function isReady(field:Null<String>):Bool {
		return (hasBegun && !lacks(field)) || starter.supply(this, field);
	}

	/**
	 * Starts the script classes above this one, the nearest first, so that each knows its own base and its members can be
	 * read.
	 *
	 * @param env The world they start in, if any.
	 */
	function startBases(?env:Environment):Void {
		var above:Dynamic = extending;

		while (above is ScriptedClass) {
			var base:ScriptedClass = cast above;

			if (base.module != null && !base.initializing && !base.initialized && !base.failed) {
				if (!base.module.starting && !base.module.started)
					base.module.start(env);

				base.module.startType(env, base);
			}

			if (base.failed)
				throw base.failure;

			above = base.extending;
		}
	}

	/**
	 * @param method The name of a method, a static one included.
	 * @return The type it is declared to return here or in a class above, or null when nothing says.
	 */
	public function returnType(method:String):Null<CType> {
		for (field in decl.fields)
			if (field.name == method)
				return switch (field.kind) {
					case KFunction(f): f.ret ?? Border.answerOf(this, method);
					case KVar(_): null;
				}

		return (extending is ScriptedClass) ? (cast extending : ScriptedClass).returnType(method) : null;
	}

	/**
	 * @param name A name.
	 * @return Whether this class declares a member called that itself, a static one included.
	 */
	public function declares(name:String):Bool {
		for (field in decl.fields)
			if (field.name == name)
				return true;

		return false;
	}

	/**
	 * @param name A name.
	 * @return Whether an instance has a member called that, one of the host class's included.
	 */
	public function hasMember(name:String):Bool {
		for (field in decl.fields)
			if (field.name == name)
				return name != 'new' && !field.access.contains(AStatic);

		var above:Dynamic = extending;
		return above is ScriptedClass ? (cast above : ScriptedClass).hasMember(name) : @:privateAccess Construction.membersOf(above)?.exists(name) == true;
	}

	/**
	 * @param name The name of a variable.
	 * @return The type this class itself declares it with, or null.
	 */
	public function variableType(name:String):Null<CType> {
		for (field in decl.fields)
			if (field.name == name)
				switch (field.kind) {
					case KVar(v): return v.type;
					case KFunction(_): return null;
				}

		return null;
	}

	/**
	 * Judges a member that is declared again without `override`.
	 *
	 * Haxe asks for the word on a method. Without it the method is still the one that runs, so this is reported and
	 * nothing more. One that implements an abstract method needs none.
	 *
	 * @param field The member.
	 * @param above The class that declared it first.
	 * @param bodiless Whether it was declared there without a body.
	 */
	function redeclared(field:FieldDecl, above:String, bodiless:Bool):Void {
		checkVariable(field, above);
		if (bodiless)
			return;

		var at:Null<Position> = switch (field.kind) {
			case KFunction(fun): fun.expr == null ? null : fun.expr.pos;
			case _: null;
		}

		hxscript.error.Sink.report({
			phase: PType,
			message: 'Field ${field.name} should be declared with \'override\' since it is inherited from superclass $above',
			origin: at == null ? module?.origin : at.origin,
			line: at == null ? 0 : at.line,
			fatal: false
		});
	}

	/**
	 * Refuses a variable whose name a class above already uses.
	 *
	 * @param field The member.
	 * @param above The class that declared it first.
	 */
	function checkVariable(field:FieldDecl, above:String):Void {
		if (field.kind.match(KVar(_)))
			throw 'Redefinition of variable ${field.name} in subclass is not allowed. Previously declared at $above';
	}

	/**
	 * Whether a name is one of this class's methods rather than one of its variables.
	 *
	 * An instance keeps both in the same slots, so nothing about a slot says which it is. Reflection
	 * has to know: `Reflect.fields` answers with what an instance stores, and a method is not that.
	 *
	 * @param field The name.
	 * @return Whether this class or one it extends declares it as a function.
	 */
	public function declaresMethod(field:String):Bool {
		for (f in decl.fields) {
			if (f.name != field || f.access.contains(AStatic))
				continue;

			return f.kind.match(KFunction(_));
		}

		var ext:Dynamic = extending;
		return (ext is ScriptedClass) ? cast(ext, ScriptedClass).declaresMethod(field) : false;
	}

	/** @return Whether this class or a script's class above it declares a member of a name for its objects. */
	public function isDeclared(field:String):Bool {
		for (f in decl.fields)
			if (f.name == field && !f.access.contains(AStatic))
				return true;

		return extending is ScriptedClass && (cast extending : ScriptedClass).isDeclared(field);
	}

	/**
	 * @param field A name.
	 * @return Whether an object of this class stores something under it: a variable, or a property that has storage. A
	 *         `dynamic` function is among them where Haxe counts it among the fields of an object, which is on HashLink.
	 */
	public function stores(field:String):Bool {
		for (f in decl.fields)
			if (f.name == field && !f.access.contains(AStatic))
				return switch (f.kind) {
					case KVar(v): isStored(f, v);
					case KFunction(_): #if hl f.access.contains(ADynamic) || (hostClass() != null && TypeCollection.isReplaceable(hostClass(), field)) #else false #end;
				}

		var ext:Dynamic = extending;
		return ext is ScriptedClass && cast(ext, ScriptedClass).stores(field);
	}

	/**
	 * The class that declares `field` as private, or null if no class in the chain does.
	 *
	 * @param field The field name.
	 * @return The declaring class, or null.
	 */
	public function privateOwnerOf(field:String):ScriptedClass {
		if (privateFields != null && privateFields.indexOf(field) >= 0)
			return this;

		var ext:Dynamic = extending;
		var above:Null<ScriptedClass> = (ext is ScriptedClass) ? cast(ext, ScriptedClass).privateOwnerOf(field) : null;
		return above == null || declares(field) ? null : above;
	}

	/** @return The class that declares a variable only it may write, or that nobody may write once it is set, or null. */
	public function keeperOf(field:String):Null<ScriptedClass> {
		for (f in decl.fields)
			if (f.name == field)
				return switch (f.kind) {
					case KVar(v) if (v.isFinal == true || v.set == 'null' || v.set == 'never'): this;
					case _: null;
				}

		var ext:Dynamic = extending;
		return ext is ScriptedClass ? (cast ext : ScriptedClass).keeperOf(field) : null;
	}

	/**
	 * Whether Haxe lets a class use a member that this one keeps to itself: when it has the member as well, or an `@:allow`
	 * or `@:access` says so.
	 *
	 * @param caller The class the access is written in, if any.
	 * @param field The member.
	 * @param member The member of the caller the access is written in, if any.
	 * @return Whether it does.
	 */
	public function lets(caller:Null<ScriptedClass>, field:String, member:Null<String>):Bool {
		if (caller == null)
			return false;

		var at:Null<ScriptedClass> = this;
		while (at != null) {
			if ((at == this || at.declares(field)) && (caller.isOrExtends(at) || at.allows(caller, field)))
				return true;
			at = at.extending is ScriptedClass ? cast at.extending : null;
		}
		return caller.reached != null && (caller.reaches(this, field, '') || member != null && caller.reaches(this, field, member));
	}

	/**
	 * @param target A class with a private member.
	 * @param field The member.
	 * @param key Where an `@:access` of this class stands: the name of one of its members, or nothing for the class.
	 * @return Whether it names the other class, its module, a package it is in, the member, or something it extends.
	 */
	function reaches(target:ScriptedClass, field:String, key:String):Bool {
		var named:Null<Array<String>> = reached.get(key);
		if (named == null)
			return false;

		for (path in named)
			if (path == target.name || path == target.path || path == target.path + '.' + field || path == target.module?.path
				|| leads(path, target.plain, field) || Lambda.exists(target.lineage(), one -> leads(path, one, field)) || interp.typeNamed(path) == target)
				return true;
		return false;
	}

	/** @return Whether a path is that of a type, of a member of it, or of a package it is in. */
	static function leads(path:String, type:String, field:String):Bool {
		return path == type || path == type + '.' + field || StringTools.startsWith(type, path + '.');
	}

	/** @return The paths of all it extends and implements, as `@:allow` and `@:access` name them. */
	function lineage():Array<String> {
		if (above != null)
			return above;

		var found:Array<String> = [];
		for (type in interfaces)
			ScriptedInterface.enlist(type, found);

		var base:Dynamic = extending;
		if (base is ScriptedClass) {
			var type:ScriptedClass = cast base;
			found.push(type.plain);
			found = found.concat(type.lineage());
		} else
			while (base != null) {
				found.push(Type.getClassName(base));
				base = Type.getSuperClass(base);
			}
		return above = found;
	}

	/** Which of its values are of an abstract, worked out when it is asked for. */
	public var border(get, null):Null<Border> = null;

	function get_border():Border {
		return border ??= new Border(this);
	}

	/** Whether it has type parameters, or extends a class of a script that has, once that was asked for. */
	public var isGeneric(get, never):Bool;

	/** What `isGeneric` answered, or null as long as it was not asked. */
	var generic:Null<Bool> = null;

	function get_isGeneric():Bool {
		if (generic == null)
			generic = TypeParams.isIn(this);
		return generic;
	}

	/**
	 * @param method The name of a function, `new` for the constructor.
	 * @param at Which of its arguments.
	 * @return The type that is declared with, with the full path of every type in it, or null.
	 */
	public function argumentType(method:String, at:Int):Null<CType> {
		for (field in decl.fields)
			if (field.name == method)
				switch (field.kind) {
					case KFunction(fun):
						if (receivers != null && receivers.exists(method))
							at++;
						var t:Null<CType> = Interp.parameterAt(fun.args, at);
						return t == null ? null : interp.absolute(t);
					case KVar(v):
						var t:Null<CType> = Interp.takenAt(v.type, at);
						return t == null ? null : interp.absolute(t);
				}

		return (extending is ScriptedClass) ? (cast extending : ScriptedClass).argumentType(method, at) : null;
	}

	/** @return The type of a function of this class or of one it extends, with the full path of every type in it, or null. */
	public function methodType(name:String):Null<CType> {
		for (field in decl.fields)
			if (field.name == name)
				return switch (field.kind) {
					case KFunction(fn): interp.absolute(Externs.ofFunction(fn.args, fn.ret ?? Border.answerOf(this, name)));
					case KVar(_): null;
				}

		return extending is ScriptedClass ? (cast extending : ScriptedClass).methodType(name) : null;
	}

	/** Whether each function it declares has type parameters of its own, by name, once that was asked for. */
	var openFunctions:Null<Map<String, Bool>> = null;

	/** @return Whether a function of this class, or of one it extends, has type parameters of its own. */
	public function isOpenFunction(name:String):Bool {
		if (openFunctions == null) {
			openFunctions = [];
			for (field in decl.fields)
				switch (field.kind) {
					case KFunction(fun): openFunctions.set(field.name, fun.params != null && fun.params.length > 0);
					case KVar(_):
				}
		}
		return openFunctions.get(name) ?? (extending is ScriptedClass && (cast extending : ScriptedClass).isOpenFunction(name));
	}

	/** @return A function of this class, or of one it extends, that asks what its type parameters stand for while it runs, or null. */
	public function askingFunction(name:String):Null<FunctionDecl> {
		var fun:Null<FunctionDecl> = functionDeclared(name);
		return fun == null || fun.asks == null ? null : fun;
	}

	/** What is written for its members, once that was asked for. */
	var written:Null<Outline> = null;

	/** @return What is written for the members it declares, the functions and the first values of variables, and where everything stands in that. */
	public function outline():Outline {
		return written ??= new Outline(Spot.piecesOf(decl.fields));
	}

	/** @return What finds out the types in it. */
	public function telling():Origin {
		return interp.environment == null ? new Origin(interp, this) : interp.environment.origins().of(this);
	}

	/** Its inline methods as functions that take the object as their first argument, once one was asked for. */
	var alone:Null<Map<String, Dynamic>> = null;

	/** What names stand for in those where there is no object. */
	var vacant:Null<Map<String, Variable>> = null;

	/** @return Whether a method of this class, or of one it extends, is an inline one that runs without an object too, see `Inlined`. */
	public function runsAlone(name:String):Bool {
		var found:Null<{by:ScriptedClass, field:FieldDecl}> = Inlined.find(this, name);
		return found != null && Inlined.runsAlone(found.by, found.field);
	}

	/**
	 * @param name A method.
	 * @return It as a function that takes the object as its first argument, for where that is null. Null when it does not run without one.
	 */
	public function aloneOf(name:String):Dynamic {
		var found:Null<{by:ScriptedClass, field:FieldDecl}> = Inlined.find(this, name);
		if (found == null || found.by != this)
			return found?.by.aloneOf(name);

		#if (hxscript_cppia || hxscript_hl)
		if (standIn() != null)
			handOver();
		#end
		alone ??= [];
		if (!alone.exists(name))
			alone.set(name, switch (found.field.kind) {
				case KFunction(fun) if (Inlined.runsAlone(this, found.field)):
					interp.buildFunction(name, [({name: 'this', t: CTPath(path.split('.'), null)} : Argument)].concat(fun.args), fun.expr, fun.ret,
						vacancies(), fun.asks == null ? null : fun.params);
				case _: null;
			});
		return alone.get(name);
	}

	/** Calls a method where there is no object. */
	function callAlone(name:String, args:Array<Dynamic>):Dynamic {
		var fun:Dynamic = aloneOf(name);
		if (fun == null)
			interp.error(ENullAccess(name));
		return interp.call(null, fun, [(null : Dynamic)].concat(args));
	}

	/** @return What names stand for in a method that runs where there is no object: the statics as ever, and members that have nothing behind them. */
	function vacancies():Map<String, Variable> {
		if (vacant != null)
			return vacant;

		vacant = interp.members.copy();
		var by:Dynamic = this;
		while (by is ScriptedClass) {
			for (field in (cast by : ScriptedClass).decl.fields)
				if (field.name != 'new' && !field.access.contains(AStatic) && !vacant.exists(field.name))
					vacant.set(field.name, new Vacant(this, field));
			by = (cast by : ScriptedClass).extending;
		}
		return vacant;
	}

	/** @return How a function of this class, or of one it extends, is declared, or null when it has none of that name. */
	public function functionDeclared(name:String):Null<FunctionDecl> {
		for (field in decl.fields)
			if (field.name == name)
				return switch (field.kind) {
					case KFunction(fun): fun;
					case KVar(_): null;
				}

		return extending is ScriptedClass ? (cast extending : ScriptedClass).functionDeclared(name) : null;
	}

	/** @return Whether it has type parameters itself. */
	public inline function hasParams():Bool {
		return decl.params != null && decl.params.length > 0;
	}

	/** @return The type parameters that a function of this class, or of one it extends, has of its own. */
	public function ownParams(name:String):Array<String> {
		for (field in decl.fields)
			if (field.name == name)
				return switch (field.kind) {
					case KFunction(fun): fun.params ?? [];
					case KVar(_): [];
				}

		return extending is ScriptedClass ? (cast extending : ScriptedClass).ownParams(name) : [];
	}

	/** @return How many arguments a method, or a function that a variable is declared to hold, is written with. */
	public function takes(method:String):Int {
		for (field in decl.fields)
			if (field.name == method)
				return switch (field.kind) {
					case KFunction(fun): fun.args.length - (receivers != null && receivers.exists(method) ? 1 : 0);
					case KVar({type: CTFun(args, _)}): args.length;
					case KVar(_): 0;
				}

		return (extending is ScriptedClass) ? (cast extending : ScriptedClass).takes(method) : 0;
	}

	/**
	 * @param method The name of a method.
	 * @param at Which of its arguments.
	 * @return Whether the version of it an object of this class runs lets that argument be left out.
	 */
	public function isOptional(method:String, at:Int):Bool {
		for (field in decl.fields)
			if (field.name == method)
				return switch (field.kind) {
					case KFunction(fun): at < fun.args.length && (fun.args[at].opt == true || fun.args[at].value != null);
					case KVar(_): false;
				}

		return (extending is ScriptedClass) && (cast extending : ScriptedClass).isOptional(method, at);
	}

	/**
	 * Whether an `@:allow` of this class lets `caller` reach `field` as if it were declared there.
	 *
	 * A target matches the caller's own path, that of its module, of a package holding it, or of something it extends or
	 * implements, or one of its members, which lets the whole class through rather than that member alone. A target written
	 * without a package matches by name, the way the declaring module would have imported it.
	 *
	 * @param caller The class the access is written in.
	 * @param field The member being reached.
	 * @return True if a class-wide or member `@:allow` names the caller.
	 */
	function allows(caller:ScriptedClass, field:String):Bool {
		return allowances != null && (admits(allowances.get(''), caller) || admits(allowances.get(field), caller));
	}

	/** @return Whether one of the targets of an `@:allow` lets a class through. */
	static function admits(targets:Null<Array<String>>, caller:ScriptedClass):Bool {
		if (targets == null)
			return false;

		for (target in targets)
			if (target == caller.path || target == caller.plain || target == caller.module?.path || StringTools.startsWith(caller.path, target + '.')
				|| StringTools.startsWith(target, caller.path + '.') || StringTools.startsWith(target, caller.plain + '.')
				|| target.indexOf('.') < 0 && target == caller.name
				|| Lambda.exists(caller.lineage(), one -> target == one || StringTools.startsWith(target, one + '.')))
				return true;
		return false;
	}

	/**
	 * Records the targets of one `@:allow` or `@:access` meta.
	 *
	 * @param member The member it sits on, `''` for the class.
	 * @param meta Any meta; only these two are kept.
	 */
	function allow(member:String, meta:MetadataEntry):Void {
		var isAllowed:Bool = meta.name == ':allow';
		if ((!isAllowed && meta.name != ':access') || meta.params == null)
			return;

		var into:Map<String, Array<String>> = (isAllowed ? allowances : reached) ?? new Map();
		for (param in meta.params) {
			var target:Null<String> = dotted(param);
			if (target == null)
				continue;

			if (!into.exists(member))
				into.set(member, []);
			into.get(member).push(target);
		}

		if (isAllowed)
			allowances = into;
		else
			reached = into;
	}

	/** @return A dotted path written as an expression, `a.b.C`, or null for anything else. */
	public static function dotted(e:Expr):Null<String> {
		return switch (ExprTools.expr(e)) {
			case EIdent(name):
				name;
			case EField(owner, name, _):
				var head:Null<String> = dotted(owner);
				head == null ? null : head + '.' + name;
			default:
				null;
		}
	}

	/**
	 * Whether this class is `other`, or extends it.
	 *
	 * @param other The class to test against.
	 * @return True if this class is or descends from `other`.
	 */
	public function isOrExtends(other:ScriptedClass):Bool {
		var c:ScriptedClass = this;

		while (c != null) {
			if (c == other)
				return true;

			var ext:Dynamic = c.extending;
			c = (ext is ScriptedClass) ? cast ext : null;
		}

		return false;
	}

	/**
	 * Whether this class, or anything it extends, implements `i` (directly or through a parent interface).
	 *
	 * @param i The scripted interface to test for.
	 * @return True if this class satisfies `i`.
	 */
	public function implementsInterface(i:ScriptedInterface):Bool {
		for (own in interfaces) {
			if (own == i)
				return true;
			if (own is ScriptedInterface && cast(own, ScriptedInterface).extendsInterface(i))
				return true;
		}

		var ext:Dynamic = extending;
		if (ext is ScriptedClass)
			return cast(ext, ScriptedClass).implementsInterface(i);

		return false;
	}

	/**
	 * Whether this class, or anything it extends, names an interface of the host, directly or through one that extends it.
	 *
	 * @param path The path of a class or an interface of the host.
	 * @return True if it does.
	 */
	public function implementsHost(path:String):Bool {
		var at:ScriptedClass = this;
		while (at != null) {
			for (one in at.interfaces)
				if (ScriptedInterface.leadsToHost(one, path))
					return true;
			at = at.extending is ScriptedClass ? cast at.extending : null;
		}
		return false;
	}

	/**
	 * Whether an expression tree contains a `super(...)` call.
	 *
	 * @param e The expression to scan.
	 * @return True if a super-constructor call is present.
	 */
	static function callsSuper(e:Expr):Bool {
		if (e == null)
			return false;

		var found:Bool = false;
		/**
		 * Searches a constructor body for a `super(...)` call.
		 *
		 * @param e The expression to search.
		 */
		function walk(e:Expr):Void {
			if (found || e == null)
				return;

			switch (e.e) {
				case ECall({e: EIdent('super')}, _):
					found = true;
				default:
					ExprTools.iter(e, walk);
			}
		}
		walk(e);

		return found;
	}

	/**
	 * @param env The world the class belongs to.
	 * @return The types `@:using` names on this class or one it extends, or null for none.
	 */
	public function extensions(?env:Environment):Null<Array<Dynamic>> {
		if (!boundResolved) {
			boundResolved = true;
			bound = ScriptedTools.boundTypes(decl.meta, module, env);

			var ext:Dynamic = extending;
			var inherited:Null<Array<Dynamic>> = (ext is ScriptedClass) ? cast(ext, ScriptedClass).extensions(env) : null;
			if (inherited != null)
				bound = bound == null ? inherited : bound.concat(inherited);

			if (decl.implement != null)
				for (t in decl.implement) {
					var kept:Dynamic = ScriptedTools.resolveInterface(t, module, interp);
					var brought:Null<Array<Dynamic>> = (kept is ScriptedInterface) ? cast(kept, ScriptedInterface).extensions(env) : null;
					if (brought != null)
						bound = bound == null ? brought : bound.concat(brought);
				}
		}

		return bound;
	}

	/** Saves this class's `@:snapshot` (or all, if `@:snapshot` on the class) statics into `Module.snapshots`. */
	public function snapshot():Void {
		for (field in decl.fields)
			switch (field.kind) {
				case KVar(v) if (field.access.contains(AStatic) && isSnapshot(field) && isStored(field, v) && __vars.exists(field.name) && !lacks(field.name)):
					AbstractTools.keepsBox = true;
					Snapshot.keep(path, field.name, reflectGetField(field.name));
				case _:
			}
	}

	#if (hxscript_cppia || hxscript_hl)
	/** @return The class compiled from this one, which has its statics and makes its objects then, or null while it is interpreted. */
	function standIn():Null<Class<Dynamic>> {
		var world:Null<Environment> = interp.environment;
		return world == null || !world.substituting ? null : world.compiled.get(path);
	}
	#end

	/** @return The resolved base (scripted class or native class), resolving and caching it on first access. */
	function get_extending():Dynamic {
		if (_extendingResolved)
			return _extending;

		var type:Dynamic = ScriptedTools.resolveType(decl.extend, module, interp);
		if (type == haxe.ds.EnumValueMap)
			type = hxscript.runtime.ScriptedEnumMap;
		unbridged = type == null || type is ScriptedClass || ScriptedTools.isBridged(type) ? null : type;
		_extending = type == null || (unbridged != null && isForCompiler) ? null : ScriptedTools.resolve(type);
		_extendingResolved = true;
		return _extending;
	}

	/** @return Whether this class or one above it extends a class of the host there is no bridge for. */
	function isUnbridged():Bool {
		return unbridged != null || (_extending is ScriptedClass && (cast _extending : ScriptedClass).isUnbridged());
	}

	/** @return The class of the host at the top of this one's ancestors, or null when there is none. */
	public function hostClass():Null<Class<Dynamic>> {
		var at:ScriptedClass = this;
		while (at.extending is ScriptedClass)
			at = cast at.extending;
		return at.extending == null ? at.unbridged : Type.getSuperClass(at.extending);
	}

	/** @return The bridge of the host class at the top of this one's ancestors, or null when there is none. */
	function get_hostBase():Dynamic {
		var above:Dynamic = extending;
		while (above is ScriptedClass)
			above = (cast above : ScriptedClass).extending;
		return above;
	}

	/** @return The concrete class used to allocate instances: the base's instance class, or the dummy host when there is no base. */
	function get_instanceClass():Dynamic {
		return hostBase ?? (walkable ? ScriptedIterable : ScriptedObject);
	}

	/** @return The text of the class, as the platform writes that of its own. */
	@:keep public function toString():String {
		return TypeTools.textOf(path);
	}

	/**
	 * Allocates an instance and runs its scripted constructor.
	 *
	 * @param arguments Constructor arguments.
	 * @return The new instance.
	 * @throws String If the class is not initialized.
	 */
	public function typeCreateInstance(arguments:Array<Dynamic>):Dynamic {
		if (!initialized && !usable)
			throw failure ?? 'Type $path is not initialized';

		if (hxscript.debug.Metrics.on)
			hxscript.debug.Metrics.instances++;

		arguments ??= [];

		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = standIn();
		if (home != null) {
			TypeProxy.environment = interp.environment;
			return TypeProxy.createInstance(home, border.member('new')?.handed(arguments) ?? arguments.map(AbstractTools.underlying));
		}
		#end

		/**
		 * A base Haxe has to construct is constructed in two phases.
		 *
		 * Most bases are rebuilt: the bridge carries a copy of the base's constructor as an ordinary
		 * method, so an empty instance can be allocated and that method run on it whenever the script
		 * says `super(...)`. Some constructors cannot be rebuilt, and those bases get a real Haxe
		 * constructor instead, which can only run as the instance is made.
		 *
		 * So the arguments have to be known first. The script's constructors run up to their `super(...)` with no
		 * instance in scope, which is legal because Haxe forbids reaching `this` before `super` anyway; the instance
		 * is made with what they pass, and binds its script members before the host's constructor runs; and what is
		 * left of the constructors runs afterwards.
		 */
		if (Reflect.field(instanceClass, '__nativeSuper') == true)
			return Construction.constructed(this, instanceClass, arguments);

		var host:Dynamic = hostConstructor();
		if (host != null)
			arguments = ArgumentTools.forConstructor(host, arguments, Interp.running);

		var inst:IScriptedInstance = blank();
		inst.__scriptConstruct(this, arguments);
		return inst;
	}

	#if cpp
	/** Makes an object of the bridge that shows the host its members, see `Shown`. */
	var maker:Null<Void->Dynamic> = null;
	#end

	#if (cpp || hl)
	/** What the host has for this class while it is interpreted, see `Lending`. */
	var lent:Null<Class<Dynamic>> = null;
	#end

	/** @return An object of the bridge nothing has run for yet. */
	inline function blank():IScriptedInstance {
		#if cpp
		maker ??= Reflect.field(instanceClass, 'blank') ?? () -> Type.createEmptyInstance(instanceClass);
		return maker();
		#else
		return Type.createEmptyInstance(instanceClass);
		#end
	}

	/**
	 * @return The host class whose constructor stands in for the one no script class of the lineage declares, or null. What
	 *         a `new` gives is put in its places for that one before anything runs.
	 */
	public function hostConstructor():Dynamic {
		if (hostConstructedKnown)
			return hostConstructed;
		hostConstructedKnown = true;

		var above:Dynamic = this;
		while (above is ScriptedClass) {
			if ((cast above : ScriptedClass).constructorDeclared() != null)
				return null;
			above = (cast above : ScriptedClass).extending;
		}

		if (above != null)
			hostConstructed = Type.getSuperClass(above);
		return hostConstructed;
	}

	function get_firstValues():FirstValues {
		return firstValues ??= new FirstValues(this);
	}

	/** @return The constructor this class declares, or null when it declares none. */
	public function constructorDeclared():Null<FunctionDecl> {
		for (field in decl.fields)
			if (field.name == 'new')
				switch (field.kind) {
					case KFunction(fun):
						return fun;
					case KVar(_):
				}

		return null;
	}

	/**
	 * Allocates an instance without running any constructor or giving its variables their first values.
	 *
	 * @return The uninitialized instance.
	 * @throws String If the class is not initialized.
	 */
	public function typeCreateEmptyInstance():Dynamic {
		if (!initialized && !usable)
			throw failure ?? 'Type $path is not initialized';

		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = standIn();
		if (home != null)
			return Type.createEmptyInstance(home);
		#end

		var inst:IScriptedInstance = blank();
		inst.__scriptConstruct(this, null);
		return inst;
	}

	/** @return Null; a scripted class has no separate native class object. */
	public function typeGetClass():Dynamic {
		return null;
	}

	/** @return The static field names (this class's own statics). */
	public function typeGetClassFields():Array<String> {
		return [for (field in decl.fields) if (field.name != 'new' && field.access.contains(AStatic) && isPhysical(field)) field.name];
	}

	/** @return Whether anything of a field is there at runtime, which a property that only calls its accessors is not. */
	static function isPhysical(field:FieldDecl):Bool {
		return switch (field.kind) {
			case KVar(v): isStored(field, v);
			case _: true;
		}
	}

	/** @return The instance field names, gathered up the whole class/base chain. */
	public function typeGetInstanceFields():Array<String> {
		var fields:Array<String> = [];

		/**
		 * Collects a class's instance field names, walking up through its ancestors.
		 *
		 * @param c The class or instance to collect from.
		 */
		function getFields(c:Dynamic) {
			if (c is ScriptedClass) {
				var scripted:ScriptedClass = cast c;
				for (field in scripted.decl.fields) {
					var f:String = field.name;
					if (f == 'new' || field.access.contains(AStatic))
						continue;
					if (!fields.contains(f) && isPhysical(field))
						fields.push(f);
				}

				if (scripted.extending != null)
					getFields(scripted.extending);
			} else {
				/** The bridge, whose own members are the library's: the class it stands in for has the host's. */
				var host:Class<Dynamic> = Type.getSuperClass(c);
				if (host == null)
					return;

				for (f in Type.getInstanceFields(host))
					if (!fields.contains(f))
						fields.push(f);
			}
		}

		getFields(this);

		return fields;
	}

	/**
	 * The names an instance answers, by which its interpreter knows a member from an unknown name. One table serves
	 * every instance.
	 *
	 * @return The names of the members, and of the properties their accessors stand for.
	 */
	public function memberNames():Map<String, Bool> {
		if (known == null) {
			known = new Map();
			for (field in typeGetInstanceFields()) {
				known.set(field, true);
				if (StringTools.startsWith(field, 'get_') || StringTools.startsWith(field, 'set_'))
					known.set(field.substr(4), true);
			}
		}

		return known;
	}

	/** What `memberNames` answers, once asked. */
	var known:Null<Map<String, Bool>> = null;

	/**
	 * Whether a static this class declares is one a pattern compares, see `isConstantField`.
	 *
	 * @param name The static's name.
	 * @return False for anything else, inherited statics included.
	 */
	public function isConstantStatic(name:String):Bool {
		for (f in decl.fields)
			if (f.name == name && f.access.indexOf(AStatic) >= 0)
				return isConstantField(f);
		return false;
	}

	/** What `beforeSet` answered. */
	var untouched:Null<Array<Dynamic>> = null;

	/** @return What each field of an object reads before anything was written to it, in the order they are declared. */
	public function beforeSet():Array<Dynamic> {
		return untouched ??= [
			for (field in decl.fields)
				switch (field.kind) {
					case KVar(v) if (!field.access.contains(AStatic) && isStored(field, v)): interp.unsetHere(v.type);
					case _: null;
				}
		];
	}

	/**
	 * Whether a variable keeps a value of its own, as Haxe decides: a property all of whose accessors are functions does
	 * not, unless it says `@:isVar`.
	 *
	 * @param f The field's declaration.
	 * @param v The variable's.
	 * @return Whether it does.
	 */
	public static function isStored(f:FieldDecl, v:VarDecl):Bool {
		inline function kept(accessor:Null<String>):Bool
			return accessor == null || accessor == 'default' || accessor == 'null';

		if (kept(v.get) || kept(v.set))
			return true;

		if (f.meta != null)
			for (entry in f.meta)
				if (entry.name == ':isVar')
					return true;

		return false;
	}

	/**
	 * Whether a pattern compares a field rather than binding a new name over it, as Haxe decides: an
	 * `inline` or `final` variable, or one whose setter is `never`. A plain `static var` is a capture
	 * there, lower-case at least.
	 *
	 * @param f The field's declaration.
	 * @return Whether it is a constant to compare.
	 */
	public static function isConstantField(f:FieldDecl):Bool {
		return switch (f.kind) {
			case KVar(v): v.isFinal == true || v.set == 'never' || f.access.indexOf(AInline) >= 0;
			case _: false;
		}
	}

	/**
	 * Reflection over statics: whether a static field exists.
	 *
	 * @param field The field name.
	 * @return True if present.
	 */
	public function reflectHasField(field:String):Bool {
		return (__vars.exists(field));
	}

	/**
	 * Reflection over statics: read a static field.
	 *
	 * @param field The field name.
	 * @return Its value, or null.
	 */
	public function reflectGetField(field:String):Dynamic {
		var isKept:Bool = AbstractTools.takesBox();
		var slot:Null<Variable> = __vars.get(field);
		if (slot == null)
			return null;

		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = standIn();
		if (home != null)
			return border.read(home, field, Reflect.field(home, field), isKept);
		#end
		return isKept ? slot.whole() : AbstractTools.opened(slot.r);
	}

	/**
	 * Reflection over statics: write a static field.
	 *
	 * @param field The field name.
	 * @param value The value to store.
	 * @return The stored value, or null if the field doesn't exist.
	 */
	public function reflectSetField(field:String, value:Dynamic):Dynamic {
		var slot:Null<Variable> = __vars.get(field);
		if (slot == null)
			return null;

		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = standIn();
		if (home != null) {
			Reflect.setField(home, field, border.given(field, value));
			return value;
		}
		#end
		return interp.keepIn(slot, value);
	}

	/**
	 * Reflection over statics: read a static property via its getter.
	 *
	 * @param property The property name.
	 * @return Its value, or null.
	 */
	public function reflectGetProperty(property:String):Dynamic {
		var isKept:Bool = AbstractTools.takesBox();
		if (!__vars.exists(property))
			return null;

		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = standIn();
		if (home != null)
			return border.read(home, property, Reflect.getProperty(home, property), isKept);
		#end
		var value:Dynamic = interp.getLocal(property, __vars);
		return isKept ? value : AbstractTools.opened(value);
	}

	/**
	 * Reflection over statics: write a static property via its setter.
	 *
	 * @param property The property name.
	 * @param value The value to store.
	 * @return The stored value, or null if the property doesn't exist.
	 */
	public function reflectSetProperty(property:String, value:Dynamic):Dynamic {
		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = __vars.exists(property) ? standIn() : null;
		if (home != null) {
			Reflect.setProperty(home, property, border.given(property, value));
			return value;
		}
		#end
		return (__vars.exists(property) ? interp.setLocal(property, value, __vars) : null);
	}

	/**
	 * @param name A static function.
	 * @param by The class it is to be called in as a method, if any.
	 * @param member The member of that class the call is written in, if any.
	 * @return Whether Haxe has a `using` bring it along there, which it has not for one that is marked `@:noUsing` or that is
	 *         kept from that class.
	 */
	public function offers(name:String, by:Null<ScriptedClass>, member:Null<String>):Bool {
		for (field in decl.fields) {
			if (field.name != name || !field.access.contains(AStatic))
				continue;
			if (field.meta != null && Lambda.exists(field.meta, entry -> entry.name == ':noUsing'))
				return false;

			var isShown:Bool = !field.access.contains(APrivate) && (module?.moduleFields == this || Lambda.exists(decl.meta, entry -> entry.name == ':publicFields'));
			return isShown || field.access.contains(APublic) || lets(by, name, member);
		}
		return false;
	}

	/**
	 * The declared type of a static method's first parameter, for static-extension resolution.
	 *
	 * @param name The static method's name.
	 * @return The first parameter's declared type, or null when it is absent, unannotated, or not a
	 *         static function at all.
	 */
	public function staticArgType(name:String):Null<CType> {
		for (field in decl.fields) {
			if (field.name != name || !field.access.contains(AStatic))
				continue;
			switch (field.kind) {
				case KFunction(fun):
					return (fun.args.length > 0) ? fun.args[0].t : null;
				case KVar(_):
					return null;
			}
		}
		return null;
	}

	/** @return Every field name reflection can see on this instance. */
	public function reflectListFields():Array<String> {
		return [for (field in __vars.keys()) field];
	}

	/**
	 * Reports what this class's own code threw through `Sink`, as a module's errors are, before its
	 * hook is called. A script may throw any value, so a value that is not an exception is wrapped.
	 *
	 * @param error The thrown value.
	 * @param member The static field or method it came out of.
	 */
	public function threw(error:Dynamic, member:String):Void {
		var exception:haxe.Exception = Std.isOfType(error, haxe.Exception) ? cast error : new haxe.ValueException(error);
		hxscript.error.Sink.caught(exception, hxscript.error.Phase.PRun, '$name.$member');
	}

	/**
	 * Overridable hook: a static field's initializer threw. Empty, because the error has already gone
	 * to `Sink`.
	 *
	 * @param error The thrown value.
	 * @param field The field being initialized.
	 * @param expr The initializer expression, if available.
	 */
	public dynamic function onExpressionError(error:Dynamic, field:String, ?expr:Expr):Void {}

	/**
	 * Overridable hook: an instance method threw while the class is in `safe` mode. Empty, because the
	 * error has already gone to `Sink`.
	 *
	 * @param error The thrown value.
	 * @param fun The method that threw.
	 * @param instance The instance it ran on, if available.
	 */
	public dynamic function onInstanceError(error:Dynamic, fun:String, ?instance:IScriptedInstance):Void {}

	/**
	 * Renders a thrown value with its call stack when it has one.
	 *
	 * `Script` and `Module` report program failures with `haxe.Exception.details()`, which includes
	 * the frames; these two hooks interpolated the value instead, so an error inside a field
	 * initializer or a method arrived with no stack at all, the least debuggable place to lose it.
	 *
	 * @param error The thrown value.
	 * @return The rendered error, with frames when available.
	 */
	public static function describeError(error:Dynamic):String {
		var ex:haxe.Exception = (error is haxe.Exception) ? cast error : null;
		return (ex != null) ? ex.details() : Std.string(error);
	}
}
