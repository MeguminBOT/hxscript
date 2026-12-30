package hxscript.types;

import hxscript.runtime.Interp;
import hxscript.runtime.Reference;
import hxscript.runtime.ScriptStack.StackItem;
import hxscript.runtime.HostMethod;
import hxscript.runtime.Variable;
import hxscript.syntax.Expr;

/**
 * Turns the object a bridge allocated into an instance of a script's class.
 *
 * The bridge generated for a host class only knows that class. What the script's classes add to it is the same work
 * for every bridge, so it is done here: every class from the topmost down binds its members on the instance, and each
 * one's methods see the names of the module that declares it.
 */
@:access(hxscript.runtime.Interp)
@:access(hxscript.types.ScriptedClass)
class Construction {
	/** The members of each host class a script extended, by the name of its bridge. */
	static var hostMembers:Map<String, Map<String, Bool>> = new Map();

	/** The instance about to be made with its host class, until its bridge has bound it. */
	static var opening:Null<Opening> = null;

	/**
	 * Constructs an instance whose host class can only be constructed as the instance is made.
	 *
	 * @param base Its class.
	 * @param bridge The bridge of its host class.
	 * @param arguments What it is constructed with.
	 * @return The instance.
	 */
	@:access(hxscript.types.IScriptedInstance)
	public static function constructed(base:ScriptedClass, bridge:Dynamic, arguments:Array<Dynamic>):Dynamic {
		var own:Opening = open(base, arguments);
		opening = own;
		var instance:IScriptedInstance = Type.createInstance(bridge, ArgumentTools.forConstructor(bridge, own.passed, Interp.running));
		opening = null;

		try {
			for (rest in own.closing)
				Reflect.callMethod(null, rest, []);
		} catch (e:haxe.Exception) {
			if (!instance.__safe)
				Interp.rethrow(e);

			base.threw(e, 'new');
			base.onInstanceError(@:privateAccess e.unwrap(), 'new', instance);
		}

		return instance;
	}

	/**
	 * Runs every script constructor of a class up to its `super(...)`, the last class's first.
	 *
	 * A class declaring none passes on what it was given. One that never calls `super` constructs its base with nothing,
	 * and a base whose constructor needs arguments says so itself.
	 */
	static function open(base:ScriptedClass, arguments:Array<Dynamic>):Opening {
		var own:Opening = new Opening(base, arguments);
		var above:Dynamic = base;

		while (above is ScriptedClass) {
			var t:ScriptedClass = cast above;
			var declared:Null<FunctionDecl> = t.constructorDeclared();
			above = t.extending;
			if (declared == null)
				continue;

			var parts = ScriptedTools.opensWithSuper(declared.expr) ?? {before: [], args: [], after: [declared.expr]};
			var ran = t.interp.openConstructor(declared.args, parts.before, parts.args, own.passed, t.__vars);
			own.passed = ran.passed;
			own.names.set(t.path, ran.names);
			own.rest.set(t.path, {e: EBlock(parts.after), pos: declared.expr.pos});
		}

		return own;
	}

	/**
	 * Binds an instance being made with its host class, from the bridge's constructor and before the host's runs, so that
	 * a method the host's constructor calls is the script's.
	 *
	 * @param instance The instance.
	 */
	@:access(hxscript.types.IScriptedInstance)
	public static function begin(instance:IScriptedInstance):Void {
		if (opening != null)
			instance.__scriptConstruct(opening.base, null);
	}

	#if hl
	/**
	 * Runs the constructor Haxe compiled for a bridge on an instance that exists already.
	 *
	 * @param instance The instance.
	 * @param args What to construct it with.
	 */
	public static function construct(instance:Dynamic, args:Array<Dynamic>):Void {
		var own:hl.BaseType.Class = cast Type.getClass(instance);
		Reflect.callMethod(null, hl.Api.noClosure(own.__constructor__), [instance].concat(args));
	}
	#end

	/**
	 * Binds every member of an instance.
	 *
	 * @param instance The instance.
	 * @param base Its class.
	 * @param interp The interpreter its methods run on.
	 * @param members Its members by name, filled here.
	 * @param fields The names it declares, filled here.
	 * @param hostConstructor The host class's constructor, bound to the instance.
	 * @param filled Whether its variables get their first values.
	 * @return The constructor to run: the script's, or the host's when no script class declares one.
	 */
	public static function bind(instance:Dynamic, base:ScriptedClass, interp:Interp, members:Map<String, Variable>,
			fields:Array<String>, hostConstructor:Dynamic, filled:Bool):Dynamic {
		var own:Null<Opening> = opening;
		opening = null;
		base.hasObjects = true;

		var lineage:Array<ScriptedClass> = [];
		var above:Dynamic = base;
		while (above is ScriptedClass) {
			lineage.unshift(cast above);
			above = (cast above : ScriptedClass).extending;
		}

		/** The members bound so far, which the next class down adds to. */
		var names:Map<String, Variable> = new Map();

		interp.ownerClass = base;
		interp.typeArgs = TypeParams.taken(base);
		interp.members = members;
		interp.hosted = membersOf(above);
		interp.pushStack(SModule(base.module?.path ?? base.name), null, names);
		interp.setDefaults(true, false);
		interp.variables.set('this', instance);
		interp.variables.set('interp', interp);

		/**
		 * Stood on rather than copied. Copying the class's table into every instance made a host's
		 * script API cost something per object spawned: 5.7us to construct at eight bound values
		 * and 12.9us at fifty-eight, growing with the API forever. A read falls through and a write
		 * does not, so an instance assigning to one of these still gets its own entry from that
		 * moment, which is what the copy gave it.
		 */
		interp.see(base);

		if (base.name != null && !interp.variables.exists(base.name))
			interp.variables.set(base.name, base);

		var hostClass:Dynamic = Type.getSuperClass(Type.getClass(instance));
		var hostMethods:Null<Map<String, Variable>> = methodsOf(instance, interp.hosted);
		if (hostMethods != null)
			bindSuper(names, members, {ref: RSuper(hostMethods, hostConstructor, hostClass)});

		var tables:Array<Map<String, Variable>> = [];
		var constructor:Dynamic = null;
		var valued:Bool = filled || own != null;
		var isLoose:Bool = false;
		if (valued)
			for (t in lineage)
				isLoose = isLoose || t.firstValues.names != null;

		for (level => t in lineage) {
			/** Its members are evaluated and built seeing the names of the module that declares them. */
			interp.see(t);

			/**
			 * What `super` means inside this class's own bodies, taken before the scope holds
			 * this class's methods. A compiled body has no closure carrying a lexical `super` and
			 * has to ask the instance, and asking without saying which class is asking finds the
			 * nearest answer and calls itself forever.
			 */
			if (names.exists('super'))
				members.set('super@' + t.path, names.get('super'));

			var table:Map<String, Variable> = t.__vars.copy();
			if (level == 0 && hostMethods != null)
				for (name => slot in hostMethods)
					table.set(name, slot);
			declare(t, names);
			for (name => slot in names)
				table.set(name, slot);
			tables.push(table);

			var inherited:Dynamic = constructor;
			var declared:Dynamic = bindMethods(instance, t, interp, table, names, members, fields, own);
			constructor = declared ?? constructor;
			if (valued) {
				bindValues(t, interp, table, isLoose);
				if (!isLoose && own == null)
					constructor = opened(interp, lineage, tables, level, declared, inherited, hostConstructor, hostClass) ?? constructor;
			}

			if (t != base)
				bindSuper(names, members,
					{ref: RSuper(table, constructor ?? hostConstructor, constructor != null ? null : hostClass)});
		}

		pointAtOverrides(lineage, tables, members);

		if (valued && !isLoose && own != null) {
			var level:Int = lineage.length;
			while (level-- > 0)
				interp.fillAll(lineage[level], tables[level]);
		}

		return constructor ?? hostConstructor;
	}

	/**
	 * Makes the constructor of one class of an instance give the variables of that class their first values before it does
	 * anything else. One that never runs the constructor above it gives those of the classes above theirs too, and those
	 * of a host class without a constructor.
	 *
	 * @param interp The interpreter the values are evaluated on.
	 * @param lineage The script's classes from the topmost down.
	 * @param tables The names each of them sees.
	 * @param level Which of them it is.
	 * @param declared The constructor the class declares, or null.
	 * @param above The constructor of the nearest class above that has one, or null.
	 * @param host The host class's constructor, or null.
	 * @param hostClass The host class, or null.
	 * @return The constructor, or null when nothing has a first value.
	 */
	static function opened(interp:Interp, lineage:Array<ScriptedClass>, tables:Array<Map<String, Variable>>, level:Int, declared:Dynamic,
			above:Dynamic, host:Dynamic, hostClass:Dynamic):Dynamic {
		var last:Int = declared == null || lineage[level].firstValues.asksAbove ? level : 0;
		var levels:Array<Int> = [];
		var at:Int = level + 1;
		while (at-- > last)
			if (lineage[at].firstValues.fields.length > 0)
				levels.push(at);
		var isLast:Bool = lineage[level].isOverBare && last == 0 && (declared ?? above) != null && !lineage[level].firstValues.asksAbove;
		if (levels.length == 0 && !isLast)
			return null;
		var isPlaced:Bool = hostClass == null || lineage[lineage.length - 1].hostConstructor() != null;

		return Interp.closure(function(args:Array<Dynamic>, isCalled:Bool):Dynamic {
			interp.keepCall(function():Void {
				for (at in levels)
					interp.fillAll(lineage[at], tables[at]);
			});
			if (isLast)
				Reflect.callMethod(null, host, []);

			if (declared != null || above != null)
				return Interp.handOn(null, declared ?? above, args, isCalled);
			Interp.unboxed(args);
			return host == null ? null : Reflect.callMethod(null, host, isPlaced ? args : ArgumentTools.forConstructor(hostClass, args, interp));
		});
	}

	/**
	 * Makes the slots of a class's variables, without a value yet.
	 *
	 * @param t The class.
	 * @param names The members bound by the classes above it, to which its own are added.
	 */
	static function declare(t:ScriptedClass, names:Map<String, Variable>):Void {
		var before:Array<Dynamic> = t.beforeSet();
		for (i => field in t.decl.fields) {
			if (field.name == 'new' || field.access.contains(AStatic))
				continue;

			switch (field.kind) {
				case KFunction(_):

				case KVar(v):
					/**
					 * A `null` accessor is checked against the interpreter making the access, which is only
					 * tracked once one is noted.
					 */
					Interp.noteAccessor(v.get);
					Interp.noteAccessor(v.set);
					names.set(field.name, {ref: before[i], get: v.get, set: v.set});
			}
		}
	}

	/**
	 * Builds a class's methods, all of them before any of its variables has a value, since a first value may call one
	 * declared below it.
	 *
	 * @param instance The instance.
	 * @param t The class.
	 * @param interp The interpreter the methods run on.
	 * @param table The names its bodies see.
	 * @param names The names of the whole instance so far.
	 * @param members The instance's members.
	 * @param fields The names the instance declares.
	 * @param own What its constructors did already, for one made with its host class.
	 * @return The class's constructor, or null when it has none.
	 */
	static function bindMethods(instance:Dynamic, t:ScriptedClass, interp:Interp, table:Map<String, Variable>,
			names:Map<String, Variable>, members:Map<String, Variable>, fields:Array<String>, own:Null<Opening>):Dynamic {
		var constructor:Dynamic = null;

		for (field in t.decl.fields) {
			var f:String = field.name;
			if (field.access.contains(AStatic))
				continue;

			if (f != 'new')
				fields.push(f);

			switch (field.kind) {
				case KFunction(fun):
					if (f == 'new') {
						var rest:Null<Expr> = own?.rest.get(t.path);
						if (rest == null)
							constructor = interp.buildFunction(f, fun.args, fun.expr ?? unimplemented(t, f, interp), fun.ret, table, true);
						else
							own.closing.push(interp.buildFunction(f, [], rest, null, table, false, own.names.get(t.path)));
						continue;
					}

					/** A backend that compiled this method hands back a closure bound to this instance. */
					var made:Dynamic = t.boundMember(f, instance) ?? interp.buildFunction(f, fun.args, fun.expr ?? unimplemented(t, f, interp),
						fun.ret, table, fun.asks == null ? null : fun.params);
					if (interp.hosted != null && interp.hosted.get(f) == false) {
						interp.set(instance, f, made);
						continue;
					}

					var slot:Variable = {ref: made};
					names.set(f, slot);
					table.set(f, slot);
					members.set(f, slot);

				case KVar(_):
					members.set(f, table.get(f));
			}
		}

		return constructor;
	}

	/**
	 * @param t The class.
	 * @param name One of its functions, declared without a body: in an `extern` class, or for a class below to give it one.
	 * @param interp The class's interpreter.
	 * @return A body that says so.
	 */
	public static function unimplemented(t:ScriptedClass, name:String, interp:Interp):Expr {
		var kind:String = t.decl.isExtern ? 'Extern function' : 'Abstract method';
		var text:Expr = {e: EConst(CString('$kind ${t.path}.$name is not implemented')), pos: interp.position};
		return {e: EThrow(text), pos: interp.position};
	}

	/**
	 * Notes the types of a class's variables.
	 *
	 * @param t The class.
	 * @param interp The interpreter their values are evaluated on.
	 * @param table The names they see.
	 * @param isFilled Whether they get their first values at once.
	 */
	static function bindValues(t:ScriptedClass, interp:Interp, table:Map<String, Variable>, isFilled:Bool):Void {
		for (field in t.decl.fields) {
			if (field.access.contains(AStatic))
				continue;

			switch (field.kind) {
				case KVar(v):
					interp.fill(table.get(field.name), v, table, ScriptedClass.isStored(field, v), field.name, !isFilled);
				case KFunction(_):
			}
		}
	}

	/**
	 * Points an ancestor's methods at the overrides of its subclasses.
	 *
	 * In Haxe, a method calling `init()` calls `this.init()`, the most derived override. A
	 * class's methods run on the table of names it was bound with, taken before its subclasses
	 * bound theirs, so a bare call from an ancestor's method reached the ancestor's own: a base
	 * whose hook does nothing and whose subclass fills it in never ran the subclass's.
	 *
	 * A static of the ancestor is left alone, since a subclass may have a method of the same name. The `super` a
	 * subclass has keeps reaching the ancestor's method, so it is handed a copy of the table first.
	 *
	 * @param lineage The script's classes from the topmost down.
	 * @param tables The table of each.
	 * @param members The instance's members, which hold the last override of each method.
	 */
	static function pointAtOverrides(lineage:Array<ScriptedClass>, tables:Array<Map<String, Variable>>,
			members:Map<String, Variable>):Void {
		for (level in 0...lineage.length - 1) {
			var table:Map<String, Variable> = tables[level];
			var copied:Bool = false;

			for (below in level + 1...lineage.length) {
				for (f in lineage[below].methods) {
					var slot:Null<Variable> = table.get(f);
					var latest:Null<Variable> = members.get(f);
					if (slot == null || latest == null || latest == slot || lineage[level].__vars.get(f) == slot)
						continue;

					if (!copied) {
						var parent:Null<Variable> = members.get('super@' + lineage[level + 1].path);
						if (parent != null)
							switch ((parent.ref : Reference)) {
								case RSuper(_, constructor, rebuilt):
									parent.ref = RSuper(table.copy(), constructor, rebuilt);
								case _:
							}
						copied = true;
					}

					table.set(f, latest);
				}
			}
		}
	}

	/**
	 * Notes what `super` is for the next class down, among the names and the instance's members both, since a compiled
	 * body asks from outside any frame of the interpreter's.
	 */
	static function bindSuper(names:Map<String, Variable>, members:Map<String, Variable>, parent:Variable):Void {
		names.set('super', parent);
		members.set('super', parent);
	}

	/**
	 * @param bridge The bridge of the host class the topmost script class extends, or null when it extends none.
	 * @return The names of the host class's members, or null. A `dynamic` function is noted with false.
	 */
	static function membersOf(bridge:Dynamic):Null<Map<String, Bool>> {
		var listed:Null<Array<String>> = (bridge == null) ? null : bridge.instanceFields;
		if (listed == null)
			return null;

		var name:String = Type.getClassName(bridge);
		var known:Null<Map<String, Bool>> = hostMembers.get(name);

		if (known == null) {
			known = new Map();
			var host:Class<Dynamic> = Type.getSuperClass(bridge);
			for (field in listed)
				if (!hxscript.macro.Scripted.ignoreFields.contains(field))
					known.set(field, !TypeCollection.isReplaceable(host, field));
			hostMembers.set(name, known);
		}

		return known;
	}

	/**
	 * @param instance The instance.
	 * @param hosted The names of the host class's members.
	 * @return The host class's methods as the instance has them, or null without a host class.
	 */
	static function methodsOf(instance:Dynamic, hosted:Null<Map<String, Bool>>):Null<Map<String, Variable>> {
		if (hosted == null)
			return null;

		var methods:Map<String, Variable> = new Map();
		for (name => isFixed in hosted) {
			if (!isFixed)
				continue;
			var method:Dynamic = Reflect.field(instance, name);
			if (Reflect.isFunction(method))
				methods.set(name, new HostMethod(method, instance));
		}

		return methods;
	}

	/**
	 * Runs the script's override of a host method the host has called.
	 *
	 * @param instance The instance.
	 * @param receiver What the override is called on.
	 * @param name The method.
	 * @param args The arguments, with the host's own default values for those it left out.
	 * @param out Which of them those are, one bit for each.
	 * @return What it answered, or null when it failed in an instance whose errors are reported instead.
	 */
	@:access(hxscript.types.IScriptedInstance)
	public static function callOverride(instance:IScriptedInstance, receiver:Dynamic, name:String, args:Array<Dynamic>, out:Int = 0):Dynamic {
		if (out != 0)
			for (i in 0...args.length)
				if (out & (1 << i) != 0 && instance.__base.isOptional(name, i))
					args[i] = null;

		var answer:Dynamic = null;
		var failure:Null<haxe.Exception> = null;

		try {
			answer = Reflect.callMethod(receiver, instance.__interp.getLocal(name, instance.__vars), args);
		} catch (e:haxe.Exception) {
			failure = e;
		}

		if (failure == null)
			return answer;

		if (!instance.__safe)
			Interp.rethrow(failure);

		instance.__base.threw(failure, name);
		instance.__base.onInstanceError(@:privateAccess failure.unwrap(), name, instance);
		return null;
	}
}
