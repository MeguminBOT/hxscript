package hxscript.macro;

#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Type;
import haxe.macro.TypeTools;
import haxe.macro.ExprTools;
import haxe.macro.TypedExprTools;
#end
import hxscript.types.TypeCollection;

/**
 * Compile-time builder of the global `TypeCollection`. After typing, it records a `TypeInfo` for
 * every type in the build (serialized into this class's metadata), then emits runtime code that
 * deserializes it into an indexed `TypeMap`. This is what lets scripts name any compiled type
 * without extra reflection cost.
 */
class Index {
	/** This macro class's own fully-qualified name (used to stash the serialized type table). */
	static var _name:String = 'hxscript.macro.Index';

	/**
	 * Records a class's constructor shape: how many arguments a call has to be padded to, and, for a
	 * constructor a call can be short in the middle of, what each parameter takes.
	 *
	 * @param info The entry being filled.
	 * @param d The class being described.
	 */
	#if macro
	static function recordConstructor(info:TypeInfo, d:Dynamic):Void {
		var ctor:Dynamic = d.constructor;
		if (ctor == null)
			return;

		switch (ctor.get().type) {
			case TFun(args, _):
				info.ctorArgs = args.length;

				var required:Int = 0;
				for (arg in args) {
					if (!arg.opt)
						required++;
				}

				info.ctorRequired = required;
				if (ctor.get().meta.has(':compilerGenerated'))
					info.isCtorAdded = true;
				info.ctorSkip = skipShape(args);
			case _:
		}
	}

	/**
	 * Records the parameters of the methods and static functions of a class whose call Haxe completes on its own.
	 *
	 * This library's classes and the bridges it makes are left out: a bridge's methods are those of the class it stands
	 * for, which is asked after it.
	 *
	 * @param info The entry being filled.
	 * @param d The class being described.
	 */
	static function recordMethods(info:TypeInfo, d:Dynamic):Void {
		var cls:haxe.macro.Type.ClassType = d;
		if (cls.pack[0] == 'hxscript')
			return;

		for (field in cls.fields.get().concat(cls.statics.get())) {
			if (!field.kind.match(FMethod(MethNormal | MethInline | MethDynamic)))
				continue;

			switch (Context.follow(field.type)) {
				case TFun(args, _):
					var shape:Null<String> = skipShape(args);
					if (shape != null) {
						info.methodSkip ??= new Map();
						info.methodSkip.set(field.name, shape);
					}
				case _:
			}
		}
	}

	/**
	 * Records the `dynamic` functions of a class's objects.
	 *
	 * @param info The entry being filled.
	 * @param d The class being described.
	 */
	static function recordReplaceable(info:TypeInfo, d:Dynamic):Void {
		var cls:haxe.macro.Type.ClassType = d;
		var names:Array<String> = [for (field in cls.fields.get()) if (field.kind.match(FMethod(MethDynamic))) field.name];
		if (names.length > 0)
			info.replaceable = names;
	}

	/**
	 * Records what static functions take first that more than one class has under the same name.
	 *
	 * @param types Every type of the build.
	 * @param find Gives the entry of a type by its module and name.
	 */
	static function recordTaken(types:Array<haxe.macro.Type.ModuleType>, find:(module:String, name:String) -> TypeInfo):Void {
		var first:Map<String, {info:TypeInfo, key:String}> = [];
		for (type in types)
			switch (type) {
				case TClassDecl(_.get() => cls) if (cls.pack[0] != 'hxscript' && !cls.kind.match(KAbstractImpl(_))):
					for (field in cls.statics.get()) {
						if (!field.isPublic || !field.kind.match(FMethod(MethNormal | MethInline | MethDynamic)))
							continue;

						switch (Context.follow(field.type)) {
							case TFun(args, _) if (args.length > 0):
								var own:{info:TypeInfo, key:String} = {info: find(cls.module, cls.name), key: testable(args[0].t)};
								var other:Null<{info:TypeInfo, key:String}> = first.get(field.name);
								if (other == null) {
									first.set(field.name, own);
									continue;
								}

								for (one in [other, own])
									(one.info.taken ??= new Map()).set(field.name, one.key);
							case _:
						}
					}
				case _:
			}
	}

	/**
	 * Records the `static inline` constants of a class, for hxcpp, where a read of one by name is null.
	 *
	 * The class behind an abstract is left out: a script reaches its constants through the wrapper.
	 *
	 * @param info The entry being filled.
	 * @param d The class being described.
	 */
	static function recordConstants(info:TypeInfo, d:Dynamic):Void {
		var cls:haxe.macro.Type.ClassType = d;
		if (cls.kind.match(KAbstractImpl(_)))
			return;

		for (field in cls.statics.get()) {
			if (!field.kind.match(FVar(AccInline, _)))
				continue;

			var value:Dynamic = constantOf(field.expr());
			if (value == null)
				continue;

			info.constants ??= new Map();
			info.constants.set(field.name, value);
		}
	}

	/**
	 * Records the static variables and properties of a class that hold a function or may hold one.
	 *
	 * @param info The entry being filled.
	 * @param d The class being described.
	 */
	static function recordCallables(info:TypeInfo, d:Dynamic):Void {
		var cls:haxe.macro.Type.ClassType = d;
		if (cls.isExtern || cls.pack[0] == 'hxscript')
			return;

		for (field in cls.statics.get())
			if ((field.kind.match(FVar(_, _)) && !field.kind.match(FVar(AccInline, _)) || field.kind.match(FMethod(MethDynamic)) && Context.defined('hl'))
				&& isCallable(field.type)) {
				info.callables ??= [];
				info.callables.push(field.name);
			}
	}

	/** @return Whether something of a type may be called. */
	static function isCallable(t:haxe.macro.Type):Bool {
		return switch (Context.follow(t)) {
			case TFun(_, _) | TDynamic(_): true;
			case TAbstract(_.get() => {name: 'Null', pack: []}, [inner]): isCallable(inner);
			case _: false;
		}
	}

	/**
	 * Records the fields of a class holding an array of functions, or one that is handed an optional number, and the
	 * arguments that take one, for HashLink.
	 *
	 * @param info The entry being filled.
	 * @param d The class being described.
	 */
	static function recordFunctionLists(info:TypeInfo, d:Dynamic):Void {
		var cls:haxe.macro.Type.ClassType = d;

		for (field in cls.fields.get().concat(cls.statics.get())) {
			if (field.kind.match(FVar(_, _)))
				noteFunctionList(info, field.name, field.type);
			else
				noteFunctionArguments(info, field.name, field.type);
		}

		if (cls.constructor != null)
			noteFunctionArguments(info, 'new', cls.constructor.get().type);
	}

	/** Records the arguments of a function that take one of those. */
	static function noteFunctionArguments(info:TypeInfo, name:String, type:haxe.macro.Type):Void {
		switch (Context.follow(type)) {
			case TFun(args, _):
				for (i => arg in args)
					noteFunctionList(info, '$name($i', arg.t);
			case _:
		}
	}

	/** Records the signature of the functions in an array, when a type is one of those, or that a function is handed references. */
	static function noteFunctionList(info:TypeInfo, name:String, type:haxe.macro.Type):Void {
		var signature:Null<String> = Closures.isReferring(type) ? Closures.REFERRING : Closures.listed(type);
		if (signature != null)
			(info.functionLists ??= new Map()).set(name, signature);
	}

	/** The packages of this library whose static functions compiled scripts call. */
	static var CALLED:Array<String> = ['hxscript.runtime', 'hxscript.proxy', 'hxscript.cppia', 'hxscript.hl'];

	/**
	 * Records what the functions take and give that compiled scripts call or override: those of this library and, for hxcpp,
	 * the methods of every class, each where it is declared first, and those of interfaces. HashLink knows of its classes.
	 *
	 * @param types Every type of the build.
	 * @param find Gives the entry of a type by its module and name.
	 */
	static function recordSignatures(types:Array<haxe.macro.Type.ModuleType>, find:(module:String, name:String) -> TypeInfo):Void {
		var isAll:Bool = Context.defined('hxscript_cppia');
		for (type in types)
			switch (type) {
				case TClassDecl(_.get() => cls):
					if (CALLED.contains(cls.pack.join('.')))
						noteSignatures(find(cls.module, cls.name), cls.statics.get(), []);
					else if (!isAll)
						continue;
					else if (cls.isInterface)
						recordInterface(find(cls.module, cls.name), cls);
					else if (!cls.isExtern && !cls.kind.match(KAbstractImpl(_)))
						noteSignatures(find(cls.module, cls.name), cls.fields.get(), [for (field in cls.overrides) field.get().name]);
				case _:
			}
	}

	/** Records the methods of an interface and of those it extends that take anything but objects. */
	static function recordInterface(info:TypeInfo, cls:ClassType):Void {
		noteSignatures(info, [
			for (field in cls.fields.get())
				switch (Context.follow(field.type)) {
					case TFun(args, _) if (Lambda.exists(args, arg -> letterOf(arg.t, arg.opt) != 'o')): field;
					case _: continue;
				}
		], []);
		for (parent in cls.interfaces)
			recordInterface(info, parent.t.get());
	}

	/** Records how hxcpp calls functions, except those whose names are given. */
	static function noteSignatures(info:TypeInfo, fields:Array<ClassField>, except:Array<String>):Void {
		if (info == null)
			return;
		for (field in fields)
			if (field.kind.match(FMethod(MethNormal | MethInline)) && !except.contains(field.name))
				switch (Context.follow(field.type)) {
					case TFun(args, ret):
						info.signatures ??= new Map();
						info.signatures.set(field.name, letterOf(ret, false) + [for (arg in args) arg.opt ? letterOf(arg.t, true).toUpperCase() : letterOf(arg.t, false)].join(''));
					case _:
				}
	}

	/**
	 * @return The letter hxcpp's calls between scripts and the host have for a type. HashLink has two more, `l` for a list of
	 * anything, which is what the lists of scripts are, and `a` for every other list.
	 */
	static function letterOf(t:haxe.macro.Type, isOptional:Bool):String {
		return switch (t) {
			case TLazy(f):
				letterOf(f(), isOptional);
			case TMono(r):
				r.get() == null ? 'o' : letterOf(r.get(), isOptional);
			case TType(_, _):
				letterOf(TypeTools.follow(t, true), isOptional);
			case TInst(_.get() => {name: 'String', pack: []}, _):
				's';
			case TInst(_.get() => {name: 'Array', pack: []}, [of]) if (Context.defined('hl')):
				Context.follow(of).match(TDynamic(_)) ? 'l' : 'a';
			case TAbstract(_.get() => type, params):
				switch (type.pack.concat([type.name]).join('.')) {
					case 'Void': 'v';
					case 'Null': letterOf(params[0], true);
					case 'Int' | 'Float' | 'Bool': isOptional ? 'o' : type.name.charAt(0).toLowerCase();
					case 'cpp.Float64': isOptional ? 'o' : 'f';
					case 'Single': 'o';
					case _ if (type.pack[0] == 'cpp' || type.meta.has(':coreType')): 'o';
					case _: letterOf(TypeTools.applyTypeParameters(type.type, type.params, params), isOptional);
				}
			case _:
				'o';
		}
	}

	/** @return The value of an expression that is one constant, or null for anything else. */
	static function constantOf(e:Null<haxe.macro.Type.TypedExpr>):Dynamic {
		if (e == null)
			return null;

		return switch (e.expr) {
			case TConst(TInt(i)): i;
			case TConst(TFloat(f)): Std.parseFloat(f);
			case TConst(TString(s)): s;
			case TConst(TBool(b)): b;
			case TParenthesis(inner) | TMeta(_, inner) | TCast(inner, null): constantOf(inner);
			case _: null;
		}
	}

	/**
	 * The constructor's parameters, written down only when a call can be short in the middle.
	 *
	 * Haxe fits a short call to a longer signature by dropping an optional parameter whose type the
	 * argument does not have: `new Mesh(prim, parent)` against `(primitive, ?material, ?parent)` is
	 * three parameters, not two, and the compiler decides which one is missing by asking what each
	 * argument is. Nothing at runtime carries that question's inputs, so it is recorded here.
	 *
	 * A constructor whose optionals are all at the end is left out. Leaving the last one off is a
	 * shorter argument list and every target already pads that, so recording those would be paying
	 * for every class in the build to describe what nothing needs to ask.
	 *
	 * @param args The constructor's parameters.
	 * @return The shape, or null when no call of it can be short in the middle or is told where it is.
	 */
	static function skipShape(args:Array<{name:String, opt:Bool, t:haxe.macro.Type}>):Null<String> {
		var skippable:Bool = false;

		for (i in 0...args.length)
			if (args[i].opt && (i < args.length - 1 || testable(args[i].t) == '@') || i == args.length - 1 && gathers(args[i].t) != null)
				skippable = true;

		if (!skippable)
			return null;

		var out:Array<String> = [];
		for (arg in args) {
			var gathered:Null<haxe.macro.Type> = gathers(arg.t);
			out.push(gathered == null ? (arg.opt ? '?' : '') + testable(arg.t) : '...' + testable(gathered));
		}

		return out.join('|');
	}

	/**
	 * @param t What the last parameter of a function takes.
	 * @return What each value of a rest argument is, or null when it is none, or the target hands such values on one by one.
	 */
	static function gathers(t:haxe.macro.Type):Null<haxe.macro.Type> {
		if (!GATHERING.contains(Context.definedValue('target.name')))
			return null;

		return switch (Context.follow(t)) {
			case TAbstract(_.get() => {name: 'Rest', pack: ['haxe']}, [of]): of;
			case _: null;
		}
	}

	/** The targets where a function with a rest argument takes a list there. */
	static final GATHERING:Array<String> = ['cpp', 'hl', 'eval', 'neko'];

	/**
	 * What a value can be tested against to decide whether it is one of these.
	 *
	 * A wrong answer here moves an argument into a parameter the caller did not mean, so anything the
	 * runtime cannot decide plainly is left blank and the argument stays where the call put it. That
	 * covers `Dynamic` and type parameters that can be anything.
	 *
	 * @param t The parameter's declared type.
	 * @param within The abstracts this is asked for, so that one that names itself ends.
	 * @return What `TypeInfo.ctorSkip` tells of, or the empty string for a parameter that takes whatever
	 *         it is given.
	 */
	static function testable(t:haxe.macro.Type, ?within:Array<String>):String {
		return switch (t) {
			case TLazy(f):
				testable(f(), within);
			case TType(_.get() => {name: 'PosInfos', pack: ['haxe']}, _):
				'@';
			case TType(_, _):
				testable(TypeTools.follow(t, true), within);
			case TMono(r):
				r.get() == null ? '' : testable(r.get(), within);
			case TFun(_, _):
				'()';
			case TAnonymous(_.get() => shape):
				'{' + [for (field in shape.fields) (field.meta.has(':optional') ? '?' : '') + field.name].join(',') + '}';
			case TInst(_.get() => {kind: KTypeParameter(constraints)}, _):
				Lambda.find([for (constraint in constraints) testable(constraint, within)], key -> key != '') ?? '';
			case TInst(r, _):
				pathOf(r.get());
			case TEnum(r, _):
				pathOf(r.get());
			case TAbstract(r, params):
				var a:haxe.macro.Type.AbstractType = r.get();
				switch (pathOf(a)) {
					case 'Null': params.length == 1 ? testable(params[0], within) : '';
					case 'Int' | 'Float' | 'Single' | 'Bool' | 'Class' | 'Enum' | 'EnumValue': a.name;
					case 'haxe.ds.Map': 'Map';
					case 'haxe.Function': '()';
					case _ if (a.pack[0] == 'cpp' || a.pack[0] == 'hl' || a.meta.has(':coreType')): '';
					case path: within != null && within.contains(path) ? '' : intoAbstract(a, params, (within ?? []).concat([path]));
				}
			case _:
				'';
		}
	}

	/** @return What can be given for a value of an abstract: what lies underneath, and whatever becomes one there. */
	static function intoAbstract(a:haxe.macro.Type.AbstractType, params:Array<haxe.macro.Type>, within:Array<String>):String {
		var isOnlyGiven:Bool = a.type.match(TDynamic(_)) && a.from.length > 0 && !a.meta.has(':enum')
			&& !(a.impl != null && Lambda.exists(a.impl.get().statics.get(), field -> field.name == '_new'));
		var keys:Array<String> = isOnlyGiven ? [] : [testable(TypeTools.applyTypeParameters(a.type, a.params, params), within)];
		for (way in a.from) {
			var key:String = testable(TypeTools.applyTypeParameters(way.t, a.params, params), within);
			if (!keys.contains(key))
				keys.push(key);
		}
		return keys.contains('') ? '' : keys.join('/');
	}

	static function pathOf(type:haxe.macro.Type.BaseType):String {
		return type.pack.concat([type.name]).join('.');
	}
	#end

	/**
	 * Records every build type's info at compile time and emits code to rebuild the indexed map at runtime.
	 *
	 * @return An expression evaluating to the populated `TypeMap`.
	 */
	public static macro function build() {
		Context.onAfterTyping(function(types) {
			var self = TypeTools.getClass(Context.getType(_name));
			if (self.meta.has('typed'))
				return;

			var _c:Map<String, Dynamic> = [];
			var map:Array<Dynamic> = [];

			/**
			 * Looks up an already-recorded type by module and name.
			 *
			 * @param m The module path.
			 * @param s The type name.
			 * @return The recorded info, or null.
			 */
			function findTypeInfo(m:String, s:String) {
				return _c['$m.$s'];
			}
			/**
			 * Records one module type in the table scripts resolve names against.
			 *
			 * @param type The type to record.
			 * @return Its entry.
			 */
			function getTypeInfo(type:haxe.macro.ModuleType) {
				/**
				 * Builds or updates a single type entry.
				 *
				 * @param k The kind (`class`, `enum`, `typedef`, `abstract`).
				 * @param d The type being described.
				 * @return The entry.
				 */
				function makeTypeInfo(k:String, d:Dynamic) {
					var info:TypeInfo = (findTypeInfo(d.module, d.name) ?? {
						kind: k,
						module: d.module,
						name: d.name,
						pack: d.pack
					});
					if (k == 'typedef') {
						switch (d.type) {
							case TAnonymous(_) | TFun(_, _) | TDynamic(_): info.structural = true;
							default:
						}
						info.typedefType = switch (d.type) {
							case TInst(r, _): makeTypeInfo('class', r.get());
							case TType(r, _): makeTypeInfo('typedef', r.get());
							case TEnum(r, _): makeTypeInfo('enum', r.get());
							case TAbstract(r, _): makeTypeInfo('abstract', r.get());
							default: null;
						}
					}
					if (d.isInterface) {
						info.isInterface = true;
					}
					if (k == 'class') {
						recordConstructor(info, d);
						recordMethods(info, d);
						recordReplaceable(info, d);
						if (Context.defined('cpp'))
							recordConstants(info, d);
						if (Context.defined('hl'))
							recordFunctionLists(info, d);
						if (Context.defined('hxscript_cppia') || Context.defined('hxscript_hl'))
							recordCallables(info, d);
					}
					_c['${d.module}.${d.name}'] = info;
					return info;
				}

				return switch (type) {
					case TClassDecl(r): return makeTypeInfo('class', r.get());
					case TEnumDecl(r): return makeTypeInfo('enum', r.get());
					case TTypeDecl(r): return makeTypeInfo('typedef', r.get());
					case TAbstract(r): return makeTypeInfo('abstract', r.get());
				};
			}

			for (type in types)
				map.push(getTypeInfo(type));
			recordTaken(types, findTypeInfo);
			if (Context.defined('hxscript_cppia') || Context.defined('hxscript_hl'))
				recordSignatures(types, findTypeInfo);

			self.meta.add('typed', [macro $v{haxe.Serializer.run(map)}], self.pos);
			self.meta.add('members', [macro $v{Members.write(types)}], self.pos);
		});

		return macro {
			var meta:Array<TypeInfo> = cast haxe.Unserializer.run(haxe.rtti.Meta.getType($p{_name.split('.')})
				.typed[0]);
			var map:TypeMap = {
				byPackage: [],
				byModule: [],
				byPath: [],
				byCompilePath: [],
				all: []
			};

			for (info in meta) {
				var tp:Array<String> = info.pack.copy();
				tp.push(info.name);
				var packPath:String = info.pack.join('.');

				map.all.push(info);

				map.byCompilePath[tp.join('.')] = [info];
				map.byPath[info.module + (info.module.length == 0 ? '' : '.') + info.name] = [info];

				map.byModule[info.module] ??= new Array<TypeInfo>();
				map.byPackage[packPath] ??= new Array<TypeInfo>();

				map.byModule[info.module].push(info);
				map.byPackage[packPath].push(info);
			}

			cast map;
		}
	}
}
