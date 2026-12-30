package hxscript.macro;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Type;

using Lambda;
using StringTools;
using haxe.macro.TypeTools;
using haxe.macro.ExprTools;
using haxe.macro.ComplexTypeTools;

/** What the bridge's version of a method does about an argument of the host's that has a default value. */
private typedef Omission = {
	/** What the bridge calls it. */
	name:String,

	/** The default value the bridge declares, or null where it only declares it optional. */
	standIn:Null<Expr>,

	/** The type it declares, or null to leave it to the method that is overridden. */
	type:Null<ComplexType>,

	/** Whether the host left it out, or null where that cannot be told. */
	test:Null<Expr>,

	/** The argument, or the default value of the host. */
	value:Expr
}
#end

/**
 * The heart of the scripting bridge. Applied (via `@:autoBuild` on `IScriptedInstance`) to a generated bridge
 * class, it makes a native base class scriptable: it overrides each inherited, non-inline, non-final method
 * to route through the instance's interpreter when the script defines an override, records which fields are
 * inlined/unexposed, reconstructs the native constructor as `__constructSuper`, and implements the reflection
 * hooks. It also keeps a registry of every native class that has a bridge, exposed by `listScriptedClasses`.
 */
class Scripted {
	/** Field names reserved by the bridge machinery; a script may not declare them. */
	public static var ignoreFields:Array<String> = [
		'reflectHasField',
		'reflectGetField',
		'reflectSetField',
		'reflectListFields',
		'reflectGetProperty',
		'reflectSetProperty',
		'typeCreateInstance',
		'typeGetClass',
		'typeGetClassFields',
		'typeCreateEmptyInstance',
		'typeGetInstanceFields',
		'__scriptConstruct',
		'__constructSuper',
		'__interp',
		'__base',
		'__safe',
		'__func',
		'__fields',
		'__vars',
		'__slots',
		'instanceFields',
		'inlinedFields',
		'unexposedFields',
		'new',
		'super'
	];

	/** This macro class's own fully-qualified name (used to stash the scripted-class registry). */
	static var _name:String = 'hxscript.macro.Scripted';

	/**
	 * Generates the scripting bridge for the class being built: overrides inherited methods to defer
	 * to the interpreter, reconstructs the native constructor, records inlined/unexposed fields, and
	 * adds the reflection hooks.
	 *
	 * @return The generated fields to add to the bridge class.
	 */
	public static macro function build():Array<Field> {
		var pos = Context.currentPos();
		var cls = Context.getLocalClass().get();
		var fields:Array<Field> = Context.getBuildFields();

		/**
		 * The placeholder is the one hand-written implementor, so this info lands on a real file.
		 * A positioned info is what the Haxe IntelliJ plugin reports as an error.
		 */
		var traceBuild = Context.defined('hxscript_verbose') && cls.module != 'hxscript.types.ScriptedObject';
		if (traceBuild)
			Context.info('Preparing ${cls.name}', pos);

		cls.meta.add(':keep', [], pos);
		cls.meta.add(':access', [macro hxscript.Module], pos);
		cls.meta.add(':access', [macro hxscript.runtime.Interp], pos);
		cls.meta.add(':access', [macro hxscript.types.ScriptedClass], pos);

		/** The methods the bridge itself declares, which are not the instance's. */
		var bridgeOnly:Array<String> = [
			for (field in fields)
				if (field.name != 'new' && field.kind.match(FFun(_)) && !field.access.contains(AStatic)) field.name
		];

		var knownFields:Array<String> = [];
		var inlinedFields:Array<String> = [];
		var omittedFields:Array<String> = [];

		/** The `dynamic` functions, which are values an object holds: one of a script takes their place in it. */
		var dynamicFields:Array<String> = [];

		/** @return Whether a variable of a class's objects has a value to begin with. */
		function beginsWithValues(type:ClassType):Bool {
			return type.fields.get().exists(field -> field.kind.match(FVar(_, _)) && field.expr() != null);
		}

		/**
		 * A type's readable path, without repeating the module when the type is its main one.
		 *
		 * @param module The module path.
		 * @param name The type's own name.
		 * @return `pack.Module` or `pack.Module.Name`.
		 */
		function typePath(module:String, name:String):String {
			return (module == name || module.endsWith('.$name')) ? module : '$module.$name';
		}

		/**
		 * Whether `t` is the standard `String`, rather than an abstract whose default prints as one.
		 *
		 * An abstract default and an enum-abstract constant are string constants in the typed tree.
		 * Annotating them `:String` makes the bridge override a different signature from its base.
		 */
		function isStdString(t:Type):Bool {
			if (t == null)
				return false;

			return switch (t) {
				case TLazy(f):
					isStdString(f());
				case TType(_, _):
					isStdString(t.follow());
				case TAbstract(a, params) if (a.get().name == 'Null' && params.length == 1):
					isStdString(params[0]);
				case TInst(c, _):
					var cls:ClassType = c.get();
					cls.name == 'String' && cls.pack.length == 0;
				case TAbstract(a, _):
					var ab:AbstractType = a.get();
					ab.name == 'String' && ab.pack.length == 0;
				default:
					false;
			}
		}

		/**
		 * @param field A method of the host.
		 * @return The default value of each of its parameters, or null for one without. Same rule as for a rebuilt
		 *         constructor: only a real `String` keeps its type.
		 */
		function defaultsOf(field:ClassField):Array<Null<Expr>> {
			return switch (field.expr()?.expr) {
				case TFunction(fun): [
						for (arg in fun.args)
							switch (arg.value?.expr) {
								case null: null;
								case TConst(TString(s)) if (isStdString(arg.v.t)): macro $v{s};
								case _:
									var value:Expr = Context.getTypedExpr(arg.value);
									macro cast $value;
							}
					];
				case _: [];
			}
		}

		/** @return Whether an expression is a text written down. */
		function isText(e:Expr):Bool {
			return e.expr.match(EConst(CString(_)));
		}

		/**
		 * @param owner A class.
		 * @param name A method it has.
		 * @return The type of each parameter where the topmost class declares the method, or null where none does.
		 */
		function takenAtTop(owner:ClassType, name:String):Null<Array<Type>> {
			var above:Null<Array<Type>> = owner.superClass == null ? null : takenAtTop(owner.superClass.t.get(), name);
			if (above != null)
				return above;

			return switch (owner.fields.get().find(function(f:ClassField):Bool return f.name == name)?.type.follow()) {
				case TFun(taken, _): [for (one in taken) one.t];
				case _: null;
			}
		}

		/** @return Whether a type is written as `Null` of something. */
		function isNull(t:Type):Bool {
			return switch (t) {
				case TLazy(f): isNull(f());
				case TType(_, _): isNull(t.follow(true));
				case TAbstract(_.get() => {pack: [], name: 'Null'}, _): true;
				case _: false;
			}
		}

		/** @return A type without the `Null` it is written in. */
		function unnulled(t:Type):Type {
			return switch (t) {
				case TLazy(f): unnulled(f());
				case TType(_, _) if (isNull(t)): unnulled(t.follow(true));
				case TAbstract(_.get() => {pack: [], name: 'Null'}, [inner]): unnulled(inner);
				case _: t;
			}
		}

		/** @return The basic type a static platform holds a value of a type as, an empty text for an object, or null for others. */
		function heldAs(t:Type):Null<String> {
			return switch (t) {
				case TLazy(f):
					heldAs(f());
				case TType(_, _):
					heldAs(t.follow(true));
				case TAbstract(_.get() => a, params) if (!isNull(t)):
					a.meta.has(':coreType') ? (a.pack.length == 0 ? a.name : null) : heldAs(a.type.applyTypeParameters(a.params, params));
				case _:
					'';
			}
		}

		/**
		 * How the bridge's version of a method learns that the host left an argument out which has a default value there: the
		 * script's version may have another one.
		 *
		 * hxcpp has the argument as it was given beside the one with the default value filled in. Haxe gives an override
		 * the types of the topmost version, and one the bridge has with another type `_tmp_` in front of its name. HashLink
		 * has the filled in one alone, so there a number no host gives stands in for the default value, and what is left
		 * out of a `Bool` cannot be told.
		 *
		 * @param arg The parameter.
		 * @param at Its place.
		 * @param value Its default value.
		 * @param top Its type in the topmost version of the method.
		 */
		function omission(arg:{t:Type, opt:Bool, name:String}, at:Int, value:Expr, top:Type):Omission {
			var isAny:Bool = arg.t.follow().match(TDynamic(_));
			var type:Null<ComplexType> = isAny ? macro :Dynamic : isText(value) ? macro :String : null;
			var name:String = arg.name;

			if (value.expr.match(ECast({expr: EConst(CIdent('null'))}, null)))
				return {name: name, standIn: value, type: null, test: null, value: macro $i{name}};

			if (isAny && !Context.defined('cpp') && heldAs(top) == '' || ['js', 'neko', 'eval', 'python', 'lua', 'php'].exists(target -> Context.defined(target)))
				return {name: name, standIn: null, type: isNull(arg.t) ? null : macro :Dynamic, test: macro $i{name} == null, value: macro($i{name} == null ? $value : $i{name})};

			if (Context.defined('cpp') && !Context.defined('cppia')) {
				name = 'givenAt$at';
				var given:String = top.follow().toString() == arg.t.follow().toString() ? '__o_$name' : '__o__tmp_$name';
				var test:Null<String> = switch (heldAs(top)) {
					case 'Int' | 'Float' | 'Bool' | 'Single': '$given.isNull';
					case '': '::hx::IsNull($given)';
					case _: null;
				}
				return {name: name, standIn: value, type: type, test: test == null ? null : macro (untyped __cpp__($v{test}) : Bool), value: macro $i{name}};
			}

			var held:Null<String> = switch (TypeTools.followWithAbstracts(isAny ? top : arg.t)) {
				case TAbstract(_.get() => {pack: [], name: name}, _): name;
				case TInst(_.get() => {pack: [], name: 'String'}, _): 'String';
				case _: null;
			}
			var plain:ComplexType = TPath({pack: [], name: held ?? 'Dynamic'});
			var standIn:Null<Expr> = !Context.defined('hl') ? null : switch (held) {
				case 'Int': macro -1391756043;
				case 'Float': macro -1.3917560430123457e-297;
				case 'String': macro '\x01left out\x01';
				case _: null;
			}
			if (standIn == null)
				return {name: name, standIn: value, type: type, test: null, value: macro $i{name}};

			var test:Expr = macro (cast $i{name} : $plain) == $standIn;
			return {name: name, standIn: isText(value) ? standIn : macro cast $standIn, type: type, test: test, value: macro($test ? $value : $i{name})};
		}

		/**
		 * Converts a typed `Type` to the `ComplexType` the bridge declares.
		 *
		 * `Type.toComplexType()` renders a sub-module type as `pack.SubType`, dropping the module that
		 * actually holds it (`pack.Module.SubType`), which then fails to resolve. Paths are rebuilt
		 * from the module so `sub` is filled in, recursing through type parameters.
		 *
		 * @param t The type to convert.
		 * @return The equivalent complex type.
		 */
		function toCT(t:Type):ComplexType {
			/**
			 * Builds a path from a type's MODULE rather than its package, so a sub-module type keeps its
			 * qualifier and does not collapse onto a same-named type at the package root.
			 *
			 * @param pack The type's package.
			 * @param module Its module path.
			 * @param name Its own name.
			 * @param params Its type parameters.
			 * @return The qualified path.
			 */
			function fromModule(pack:Array<String>, module:String, name:String, params:Array<Type>):ComplexType {
				var parts:Array<String> = module.split('.');
				var moduleName:String = parts.pop();

				return TPath({
					pack: parts,
					name: moduleName,
					sub: (moduleName == name ? null : name),
					params: [for (p in params) TPType(toCT(p))]
				});
			}

			return switch (t) {
				case TInst(r, params):
					var c = r.get();
					switch (c.kind) {
						case KTypeParameter(_): t.toComplexType();
						default: fromModule(c.pack, c.module, c.name, params);
					}
				case TEnum(r, params):
					var c = r.get();
					fromModule(c.pack, c.module, c.name, params);
				case TAbstract(r, params):
					var c = r.get();
					fromModule(c.pack, c.module, c.name, params);
				case TType(r, params):
					/**
					 * An `import pack.Foo as Foo` is a private typedef stored on the importing
					 * module. Naming it `Importer.Foo` does not resolve. The underlying type does.
					 */
					var c = r.get();
					if (c.isPrivate)
						toCT(t.follow());
					else
						fromModule(c.pack, c.module, c.name, params);
				case TFun(fargs, fret):
					TFunction([for (a in fargs) a.opt ? TOptional(toCT(a.t)) : toCT(a.t)], toCT(fret));
				default:
					/**
					 * Untyped parameters (`onUpdate(_):Void`) have no `ComplexType`.
					 * `toComplexType()` returns null and `mapGeneric` then throws.
					 */
					var ct:Null<ComplexType> = t.toComplexType();
					ct != null ? ct : macro :Dynamic;
			}
		}

		/**
		 * Whether a type, and everything it is parameterised by, can be named from generated code.
		 *
		 * A `private` type (`openfl.events.EventDispatcher`'s internal `Listener`) cannot be referenced
		 * by path, so a method mentioning one cannot be overridden and falls through to super.
		 *
		 * @param t The type to test, or null.
		 * @return Whether it is nameable.
		 */
		function typeAccessible(t:Type):Bool {
			if (t == null)
				return true;

			return switch (t) {
				case TInst(r, params): !r.get().isPrivate && !params.exists(function(p) return !typeAccessible(p));
				case TEnum(r, params): !r.get().isPrivate && !params.exists(function(p) return !typeAccessible(p));
				case TAbstract(r, params): !r.get().isPrivate && !params.exists(function(p) return !typeAccessible(p));
				case TType(r, params): !r.get().isPrivate && !params.exists(function(p) return !typeAccessible(p));
				case TFun(fargs, fret): typeAccessible(fret) && !fargs.exists(function(a) return !typeAccessible(a.t));
				case TLazy(f): typeAccessible(f());
				default: true;
			}
		}

		/** @return Whether an argument takes all that is left. It is handed on with `...`. */
		function isRest(t:Type):Bool {
			return switch (t) {
				case TAbstract(r, _):
					var a = r.get();
					a.module == 'haxe.Rest' && a.name == 'Rest';
				case TLazy(f):
					isRest(f());
				default:
					false;
			}
		}

		var constructorExpr:Expr = null;
		var hasConstructor:Bool = false;

		/** The host's constructor as a value. */
		var constructing:Expr = macro __constructSuper;

		/** Set when the base must be constructed by Haxe rather than rebuilt, and with what arguments. */
		var nativeSuper:Bool = false;
		var nativeSuperArgs:Array<{name:String, opt:Bool, t:Type}> = null;
		var hasToString:Bool = false;

		/**
		 * Emits the bridge fields for one class in the chain, binding its type parameters to the
		 * concrete types the subclass supplied.
		 *
		 * @param type The class being bridged.
		 * @param types The concrete type arguments, if any.
		 */
		function setFields(type:ClassType, ?types:Array<Type>) {
			var typeFields:Array<ClassField> = type.fields.get();

			var generics:Map<String, ComplexType> = [];
			if (types != null) {
				for (i => t in types) {
					var classParam = type.params[i];
					switch (t.follow()) {
						default:
						case TInst(t, p):
							switch (t.get().kind) {
								default:
								case KTypeParameter(bounds):
									var name:String = t.get().name;
									generics.set(classParam.name, cls.params.exists(one -> one.name == name) ? TPath({pack: [], name: name})
										: bounds.length == 0 ? macro :Dynamic : toCT(bounds[0].follow()));
									continue;
							}
					}
					generics.set(classParam.name, toCT(t.follow()));
				}
			}

			if (!hasConstructor && (type.constructor != null || type.superClass != null || beginsWithValues(type))) {
				/**
				 * The dotted path a static must be reached through, module-qualified so sub-module and
				 * abstract-impl types keep the right name (`flixel.math.FlxRect`, not `FlxRect_Impl_`).
				 *
				 * @param c The declaring class.
				 * @param fieldName The static's name.
				 * @return The path segments to emit.
				 */
				function staticOwnerPath(c:ClassType, fieldName:String):Array<String> {
					var parts:Array<String> = c.module.split('.');
					var moduleName:String = parts.pop();
					var n:String = c.name;
					if (n.endsWith('_Impl_'))
						n = moduleName;

					var path:Array<String> = parts.concat([moduleName]);
					if (moduleName != n)
						path.push(n);
					path.push(fieldName);
					return path;
				}

				/**
				 * Puts the concrete type in place of a base's parameter, which a rebuilt body still names.
				 *
				 * `new FlxTypedGroup<T>(size)` in a constructor being re-emitted keeps its `T`, and the
				 * bridge is not generic, so the name means nothing there.
				 *
				 * @param t A type the rebuilt body mentions.
				 * @return It, with any parameter of the base replaced by what was bound for it.
				 */
				function boundFor(name:String):Null<ComplexType> {
					if (generics.exists(name))
						return generics.get(name);

					var short:String = name.substr(name.lastIndexOf('.') + 1);
					if (generics.exists(short))
						return generics.get(short);

					/** A parameter is keyed by whatever declared it, so `T` and `Owner.T` are one name. */
					for (key => bound in generics)
						if (key.substr(key.lastIndexOf('.') + 1) == short)
							return bound;

					return null;
				}

				function bindType(t:ComplexType):ComplexType {
					return switch (t) {
						case TPath(p):
							var bound:Null<ComplexType> = (p.pack.length == 0 && p.sub == null && p.params.length == 0) ? boundFor(p.name) : null;

							if (bound != null) bound; else TPath({
								pack: p.pack,
								name: p.name,
								sub: p.sub,
								params: [
									for (q in p.params)
										switch (q) {
											case TPType(inner):
												TPType(bindType(inner));
											default:
												q;
										}
								]
							});

						case TOptional(inner): TOptional(bindType(inner));
						case TNamed(n, inner): TNamed(n, bindType(inner));
						case TFunction(from, to): TFunction([for (a in from) bindType(a)], bindType(to));
						case TParent(inner): TParent(bindType(inner));
						default: t;
					}
				}

				/**
				 * @param params A type path's parameters.
				 * @return Them, with the base's bound.
				 */
				function bindParams(params:Array<TypeParam>):Array<TypeParam> {
					return [
						for (q in params)
							switch (q) {
								case TPType(inner):
									TPType(bindType(inner));
								default:
									q;
							}
					];
				}

				/** @return What a class is made with that only `{...}` makes (`@:structInit`, no constructor written), or null for any other. */
				function partsOf(c:ClassType):Null<Array<{name:String, opt:Bool, t:Type}>> {
					var made:Null<ClassField> = c.constructor?.get();
					if (made == null || !c.meta.has(':structInit') || !made.meta.has(':compilerGenerated'))
						return null;

					return switch (made.type.follow()) {
						case TFun(args, _): args;
						case _: null;
					}
				}

				/**
				 * @param t A class that only `{...}` makes.
				 * @param parts What it is made with.
				 * @param params The values of that, null where one was left out.
				 * @return The structure, since Haxe lets nothing call such a constructor.
				 */
				function structured(t:TypePath, parts:Array<{name:String, opt:Bool, t:Type}>, params:Array<Expr>):Expr {
					var fields:Array<ObjectField> = [
						for (i => part in parts)
							if (i < params.length && !(part.opt && params[i].expr.match(EConst(CIdent('null')))))
								{field: part.name, expr: params[i]}
					];
					return {pos: pos, expr: ECheckType({pos: pos, expr: EObjectDecl(fields)}, TPath(t))};
				}

				/**
				 * Re-emits a typed expression as untyped syntax, requalifying every type it names so the
				 * result compiles in the generated bridge rather than in its original module.
				 *
				 * @param e The typed expression.
				 * @return The re-emittable expression.
				 */
				function mapTyped(e:TypedExpr):Expr {
					return switch (e.expr) {
						case TNew(_.get() => c, tp, params) if (partsOf(c) != null):
							switch (toCT(e.t)) {
								case TPath(path): structured(path, partsOf(c), [for (param in params) mapTyped(param)]);
								case _: Context.getTypedExpr(e);
							}

						case TNew(c, tp, params):
							var c = c.get();

							var parts:Array<String> = c.module.split('.');
							var moduleName:String = parts.pop();
							var n:String = c.name;
							if (n.endsWith('_Impl_'))
								n = n.substr(0, n.length - '_Impl_'.length);

							{
								pos: pos,
								expr: ENew({
									pack: parts,
									name: moduleName,
									sub: (moduleName == n ? null : n),
									params: [for (p in tp) TPType(bindType(toCT(p)))]
								}, [
									for (param in params) {
										switch (param.t) {
											case TAbstract(a, p):
												if (a.get().name != 'Null') {
													mapTyped(param);
												} else {
													continue;
												}
											default:
												mapTyped(param);
										}
									}
								])
							};
						case TCall({expr: TField(_, FStatic(c, cf))}, params):
							{
								pos: pos,
								expr: ECall(macro $p{staticOwnerPath(c.get(), cf.get().name)},
									[for (p in params) mapTyped(p)])
							};
						default:
							Context.getTypedExpr(e);
					}
				}

				/**
				 * Repairs the things `Context.getTypedExpr` cannot round-trip.
				 *
				 * @param typed The expression as the typer left it.
				 * @param e The same expression re-emitted as syntax.
				 * @return The syntax, repaired.
				 */
				function requalify(typed:TypedExpr, e:Expr):Expr {
					var qualified:Map<String, TypePath> = [];
					var abstractOf:Map<String, Array<String>> = [];

					/** What an object is made with, keyed by where a structure makes it. */
					var structures:Map<String, Array<{name:String, opt:Bool, t:Type}>> = [];

					/**
					 * The path to write for a bare name in a switch's reprinted source, keyed by where
					 * the name is written.
					 *
					 * `getTypedExpr` prints a switch from its source (`@:ast`), where a name resolves in
					 * the module that declared it: an own static, an import, a field of `this`, a local.
					 * The typed switch inside the same meta has already resolved each one, so only a
					 * name that it resolved to a static or a type is rewritten, and to that owner.
					 */
					var sourceNames:Map<String, Array<String>> = [];

					function posKey(p:Position):String {
						var info = Context.getPosInfos(p);
						return info.file + ':' + info.min + ':' + info.max;
					}

					/**
					 * Reads one `@:ast` switch against the typed switch inside it.
					 *
					 * By position first, which is exact for code written in the constructor. Inlined
					 * code has its typed positions moved to the call site while its source keeps its
					 * own, so there a name is matched within this one switch, and only when it has a
					 * single meaning there.
					 *
					 * @param src The source the switch is reprinted from.
					 * @param inner The typed switch.
					 */
					function readSource(src:Expr, inner:TypedExpr):Void {
						var byPos:Map<String, String> = [];
						var byName:Map<String, Array<String>> = [];

						function note(p:Position, name:String, meaning:String):Void {
							byPos.set(posKey(p) + '|' + name, meaning);

							var seen:Null<Array<String>> = byName.get(name);
							if (seen == null)
								byName.set(name, [meaning]);
							else if (seen.indexOf(meaning) < 0)
								seen.push(meaning);
						}

						function typedWalk(t:TypedExpr):Void {
							switch (t.expr) {
								case TField({expr: TTypeExpr(TClassDecl(c))}, FStatic(_, cf)) if (!c.get().name.endsWith('_Impl_')):
									note(t.pos, cf.get().name, 'S:' + staticOwnerPath(c.get(), cf.get().name).join('.'));
								case TTypeExpr(TClassDecl(c)) if (!c.get().name.endsWith('_Impl_')):
									var cls:ClassType = c.get();
									note(t.pos, cls.name, 'T:' + typePath(cls.module, cls.name));
								case TTypeExpr(TEnumDecl(en)):
									var enm:EnumType = en.get();
									note(t.pos, enm.name, 'T:' + typePath(enm.module, enm.name));
								case TField({expr: TConst(TThis)}, FInstance(_, _, cf) | FClosure(_, cf)):
									note(t.pos, cf.get().name, 'M');
								case TLocal(v):
									note(t.pos, v.name, 'L');
								default:
							}

							haxe.macro.TypedExprTools.iter(t, typedWalk);
						}

						typedWalk(inner);

						function sourceWalk(x:Expr):Void {
							switch (x.expr) {
								case EConst(CIdent(name)):
									var meaning:Null<String> = byPos.get(posKey(x.pos) + '|' + name);

									if (meaning == null) {
										var seen:Null<Array<String>> = byName.get(name);
										if (seen != null && seen.length == 1)
											meaning = seen[0];
									}

									if (meaning != null && (meaning.startsWith('S:') || meaning.startsWith('T:')))
										sourceNames.set(posKey(x.pos), meaning.substr(2).split('.'));

								/**
								 * A pattern is left as written. A bare name there is an enum constructor the
								 * subject's type resolves, or a capture that binds a new local. The
								 * expression of an extractor (`case (_ == Node.KIND => true)`) is not a
								 * pattern, and names types like any other.
								 */
								case ESwitch(subject, cases, edef):
									function patternWalk(pattern:Expr):Void {
										switch (pattern.expr) {
											case EBinop(OpArrow, extractor, sub):
												sourceWalk(extractor);
												patternWalk(sub);
											case EParenthesis(sub):
												patternWalk(sub);
											case ECall(_, subs) | EArrayDecl(subs):
												for (sub in subs)
													patternWalk(sub);
											case EBinop(OpOr, a, b):
												patternWalk(a);
												patternWalk(b);
											default:
										}
									}

									sourceWalk(subject);
									for (c in cases) {
										for (value in c.values)
											patternWalk(value);
										if (c.guard != null)
											sourceWalk(c.guard);
										if (c.expr != null)
											sourceWalk(c.expr);
									}
									if (edef != null && edef.expr != null)
										sourceWalk(edef);
									return;

								default:
							}

							x.iter(sourceWalk);
						}

						sourceWalk(src);
					}

					function pathOfType(t:Type):Null<TypePath> {
						if (t == null)
							return null;

						return switch (t) {
							case TLazy(f):
								pathOfType(f());
							case TType(_, _):
								pathOfType(t.follow());
							case TInst(c, _):
								var cls:ClassType = c.get();
								switch (cls.kind) {
									case KTypeParameter(_):
										return null;
									default:
								}
								var parts:Array<String> = cls.module.split('.');
								var moduleName:String = parts.pop();
								{pack: parts, name: moduleName, sub: (moduleName == cls.name ? null : cls.name)};
							case TAbstract(a, _):
								var ab:AbstractType = a.get();
								var parts:Array<String> = ab.module.split('.');
								var moduleName:String = parts.pop();
								{pack: parts, name: moduleName, sub: (moduleName == ab.name ? null : ab.name)};
							case TEnum(e, _):
								var en:EnumType = e.get();
								var parts:Array<String> = en.module.split('.');
								var moduleName:String = parts.pop();
								{pack: parts, name: moduleName, sub: (moduleName == en.name ? null : en.name)};
							default:
								null;
						}
					}

					/** Private typedefs by the name `getTypedExpr` prints, with the type each stands for. */
					var privateAliases:Map<String, TypePath> = [];

					/** The same for those that stand for a structure or a function, which has no path. */
					var privateShapes:Map<String, ComplexType> = [];

					/** Where a name is written that only `untyped` code may use, such as `setInterval`, `__cpp__` or a field no type has. */
					var untypedNames:Map<String, Bool> = [];

					/**
					 * Records a private typedef under the name `getTypedExpr` prints for it.
					 *
					 * A private typedef is in scope where the constructor was written and nowhere in the
					 * bridge. The name has to find the type the typedef stands for.
					 */
					function rememberType(t:Type):Void {
						if (t == null)
							return;

						switch (t) {
							case TLazy(f):
								rememberType(f());
							case TType(r, params):
								var def:BaseType = r.get();
								if (def.isPrivate) {
									var path:Null<TypePath> = pathOfType(t.follow());
									if (path != null && !privateAliases.exists(def.name))
										privateAliases.set(def.name, path);
									else if (path == null && params.length == 0 && !privateShapes.exists(def.name))
										privateShapes.set(def.name, t.follow().toComplexType() ?? macro :Dynamic);
								}
								for (p in params)
									rememberType(p);
							case TInst(_, params) | TAbstract(_, params) | TEnum(_, params):
								for (p in params)
									rememberType(p);
							case TFun(args, ret):
								for (a in args)
									rememberType(a.t);
								rememberType(ret);
							default:
						}
					}

					/**
					 * Rewrites an unqualified type `getTypedExpr` printed with the path `rememberType` stored.
					 */
					function qualifyType(t:ComplexType):ComplexType {
						return switch (t) {
							/**
							 * A type parameter is replaced later by `bindType`. Qualifying it first
							 * turns `T` into a member of the module that declared it, which does not
							 * define that member.
							 */
							case TPath(p) if (p.pack.length == 0 && p.sub == null && p.params.length == 0 && boundFor(p.name) != null):
								t;
							case TPath(p) if (p.pack.length == 0 && p.sub == null && privateShapes.exists(p.name)):
								privateShapes.get(p.name);
							case TPath(p) if (p.pack.length == 0 && p.sub == null && privateAliases.exists(p.name)):
								var q:TypePath = privateAliases.get(p.name);
								TPath({
									pack: q.pack,
									name: q.name,
									sub: q.sub,
									params: [
										for (param in p.params)
											switch (param) {
												case TPType(inner): TPType(qualifyType(inner));
												default: param;
											}
									]
								});
							case TPath(p):
								TPath({
									pack: p.pack,
									name: p.name,
									sub: p.sub,
									params: [
										for (param in p.params)
											switch (param) {
												case TPType(inner): TPType(qualifyType(inner));
												default: param;
											}
									]
								});
							case TOptional(inner): TOptional(qualifyType(inner));
							case TParent(inner): TParent(qualifyType(inner));
							case TNamed(n, inner): TNamed(n, qualifyType(inner));
							case TFunction(args, ret): TFunction([for (a in args) qualifyType(a)], qualifyType(ret));
							default: t;
						}
					}

					function collect(t:TypedExpr):Void {
						if (t == null)
							return;

						rememberType(t.t);

						switch (t.expr) {
							case TMeta({name: ':ast', params: params}, inner) if (params != null && params.length > 0):
								readSource(params[0], inner);

							case TNew(c, _, _):
								var cls:ClassType = c.get();
								if (partsOf(cls) != null)
									structures.set(posKey(t.pos), partsOf(cls));
								switch (cls.kind) {
									case KTypeParameter(_):
									default:
										var parts:Array<String> = cls.module.split('.');
										var moduleName:String = parts.pop();
										var name:String = cls.name.endsWith('_Impl_') ? cls.name.substr(0, cls.name.length - 6) : cls.name;

										if (!qualified.exists(cls.name))
											qualified.set(cls.name,
												{pack: parts, name: moduleName, sub: (moduleName == name ? null : name)});
								}

							case TVar(v, _):
								rememberType(v.t);

							case TIdent(name):
								untypedNames.set(posKey(t.pos) + '|' + name, true);

							case TField(owner, FDynamic(name)) if (!owner.t.follow().match(TDynamic(_) | TMono(_))):
								untypedNames.set(posKey(t.pos) + '|' + name, true);

							case TField(_, FStatic(c, _)) | TTypeExpr(TClassDecl(c)):
								var cls:ClassType = c.get();

								if (cls.name.endsWith('_Impl_') && !abstractOf.exists(cls.name)) {
									switch (cls.kind) {
										case KAbstractImpl(a):
											var ab:AbstractType = a.get();
											var parts:Array<String> = ab.module.split('.');

											if (parts[parts.length - 1] != ab.name)
												parts.push(ab.name);

											abstractOf.set(cls.name, parts);
										default:
									}
								}

							default:
						}

						haxe.macro.TypedExprTools.iter(t, collect);
					}

					collect(typed);

					function implName(x:Expr):Null<String> {
						return switch (x.expr) {
							case EField(_, name, _) if (name.endsWith('_Impl_')): name;
							case EConst(CIdent(name)) if (name.endsWith('_Impl_')): name;
							default: null;
						}
					}

					/**
					 * Whether `getTypedExpr` named a type with a path that is the printed type, as it does
					 * for the statics of a class used as a value (`var t:Class<pack.Node> = pack.Node`,
					 * from `Node.count++`). Nothing declares that path, and `Class<pack.Node>` has none of
					 * the statics, so the declaration or check goes and the statics type is inferred again.
					 */
					function isPrintedStatics(t:ComplexType):Bool {
						return switch (t) {
							case TPath(p): p.pack.length == 0 && p.name.indexOf('<') > 0;
							default: false;
						}
					}

					function fix(x:Expr):Expr {
						return switch (x.expr) {
							case ENew(t, params):
								var q:TypePath = (t.pack.length == 0 && t.sub == null && qualified.exists(t.name)) ? qualified.get(t.name) : t;
								var path:TypePath = {
									pack: q.pack,
									name: q.name,
									sub: q.sub,
									params: bindParams([
										for (param in t.params)
											switch (param) {
												case TPType(inner): TPType(qualifyType(inner));
												default: param;
											}
									])
								};
								var parts:Null<Array<{name:String, opt:Bool, t:Type}>> = structures.get(posKey(x.pos));
								var made:Array<Expr> = [for (p in params) fix(p)];
								parts == null ? {pos: x.pos, expr: ENew(path, made)} : structured(path, parts, made);

							/** A class used as a value is not checked against its statics (see isPrintedStatics). */
							case ECheckType(inner, t) if (isPrintedStatics(t)):
								fix(inner);

							case ECast(inner, t) if (t != null && isPrintedStatics(t)):
								fix(inner);

							case ECheckType(inner, t):
								{pos: x.pos, expr: ECheckType(fix(inner), bindType(qualifyType(t)))};

							case ECast(inner, t) if (t != null):
								{pos: x.pos, expr: ECast(fix(inner), bindType(qualifyType(t)))};

							case EField(owner, member, kind)
								if (implName(owner) != null && abstractOf.exists(implName(owner))):
								{pos: x.pos, expr: EField(macro $p{abstractOf.get(implName(owner))}, member, kind)};

							/**
							 * Puts back the `untyped` that typing took off a target's own magic.
							 *
							 * HashLink's `Std.int` is `untyped $int(x)`, and once inlined into a rebuilt
							 * constructor `$int` is a name no source outside `untyped` may write.
							 */
							case ECall({expr: EConst(CIdent(name)), pos: at}, params)
								if (name.startsWith('$') || untypedNames.exists(posKey(at) + '|' + name)):
								{
									pos: x.pos,
									expr: EUntyped({
										pos: x.pos,
										expr: ECall({pos: x.pos, expr: EConst(CIdent(name))},
											[for (p in params) fix(p)])
									})
								};

							case EConst(CIdent(_)) if (sourceNames.exists(posKey(x.pos))):
								{pos: x.pos, expr: (macro $p{sourceNames.get(posKey(x.pos))}).expr};

							case EConst(CIdent(name)) if (untypedNames.exists(posKey(x.pos) + '|' + name)):
								{pos: x.pos, expr: EUntyped({pos: x.pos, expr: EConst(CIdent(name))})};

							case EField(owner, member, kind) if (untypedNames.exists(posKey(x.pos) + '|' + member)):
								{pos: x.pos, expr: EUntyped({pos: x.pos, expr: EField(fix(owner), member, kind)})};

							case EConst(CIdent(name)) if (name.indexOf('`') >= 0):
								{pos: x.pos, expr: EConst(CIdent(name.replace('`', '_')))};

							case EVars(vars):
								{
									pos: x.pos,
									expr: EVars([
										for (v in vars)
											{
												name: v.name.replace('`', '_'),
												type: v.type == null || isPrintedStatics(v.type) ? null : bindType(qualifyType(v.type)),
												expr: v.expr == null ? null : fix(v.expr),
												isFinal: v.isFinal,
												isStatic: v.isStatic,
												meta: v.meta
											}
									])
								};

							default:
								x.map(fix);
						}
					}

					return fix(e);
				}

				/**
				 * @param type A class being bridged.
				 * @return The arguments of the nearest constructor at or above it, which is what a `super`
				 *         call written in its own bridge has to pass.
				 */
				function superArgumentsOf(type:ClassType):Array<{name:String, opt:Bool, t:Type}> {
					var at:Null<ClassType> = type;

					while (at != null) {
						if (at.constructor != null) {
							var found:Null<Array<{name:String, opt:Bool, t:Type}>> = switch (at.constructor.get()
								.type) {
								case TFun(fargs, _): fargs;
								case TLazy(lazy):
									switch (lazy()) {
										case TFun(fargs, _): fargs;
										default: null;
									}
								default: null;
							}

							if (found != null)
								return found;
						}

						at = at.superClass == null ? null : at.superClass.t.get();
					}

					return [];
				}

				/**
				 * @param taken What the constructor of a base takes.
				 * @return A function that runs the bridge's own constructor, which calls the base's, on the instance it
				 *         is called on.
				 */
				function constructorInPlace(taken:Array<{name:String, opt:Bool, t:Type}>):Expr {
					var passed:Array<Expr> = [for (arg in taken) macro $i{arg.name}];
					var run:Expr;

					if (Context.defined('hl')) {
						run = macro hxscript.types.Construction.construct(this, [$a{passed.map(p -> macro (cast $p : Dynamic))}]);
					} else {
						var places:String = [for (i in 0...taken.length) '{$i}'].join(', ');
						run = macro untyped __cpp__($a{[macro $v{'__construct($places)'}].concat(passed)});
					}

					return {
						pos: pos,
						expr: EFunction(FAnonymous, {
							args: [for (arg in taken) {name: arg.name, opt: arg.opt, type: toCT(arg.t)}],
							expr: run,
							ret: macro :Void
						})
					};
				}

				/**
				 * @param path A dotted type path.
				 * @return It with every segment capitalised and the dots dropped, as `Bridges` names them.
				 */
				function flatten(path:String):String {
					var out:String = '';

					for (part in path.split('.'))
						out += part.length == 0 ? '' : part.charAt(0).toUpperCase() + part.substr(1);

					return out;
				}

				/**
				 * @param type A base whose constructor cannot be rebuilt.
				 * @return The path of a hand-written initializer for it, or null when there is none.
				 */
				function shimFor(type:ClassType):Null<Array<String>> {
					var path:String = 'hxscript.shim.' + flatten(typePath(type.module, type.name));

					/**
					 * Asked inside a `try`, because a type that is not there is an error rather than a
					 * null, and having no shim is the ordinary case for every base that never needed one.
					 */
					try {
						switch (Context.getType(path)) {
							case TInst(c, _):
								for (field in c.get().statics.get())
									if (field.name == 'init')
										return path.split('.').concat(['init']);
							default:
						}
					} catch (e:Dynamic) {}

					return null;
				}

				/**
				 * Why a native constructor cannot be rebuilt in the bridge, or null when it can.
				 *
				 * @param e The typed constructor body.
				 * @return The reason, or null if the body is re-emittable.
				 */
				function reemittableConstructor(e:TypedExpr):Null<String> {
					if (e == null)
						return 'it has no body on this platform';

					var reason:Null<String> = null;

					function why(cls:ClassType, verb:String):Null<String> {
						if (cls.name.endsWith('_Impl_'))
							return null;
						if (cls.isPrivate)
							return 'it $verb ${typePath(cls.module, cls.name)}, which is private';
						return null;
					}

					/**
					 * Whether an `_Impl_` static is an instance member in disguise.
					 *
					 * Its first parameter is the receiver, named `this`. A plain static such as
					 * `Meters.parse` has no such parameter and is rebuilt by `requalify`.
					 */
					function takesValue(field:ClassField):Bool {
						return switch (field.type.follow()) {
							case TFun(args, _): args.length > 0 && args[0].name == 'this';
							default: false;
						}
					}

					/**
					 * Whether `type`'s class declares `name`, walking its superclasses.
					 *
					 * Anything that is not a class answers yes. A `get_` or `set_` call is only unsafe
					 * when a class is the receiver and does not declare that accessor, which is how an
					 * extern `(get, set)` property prints (`Tls.set_value`).
					 */
					function declaresField(type:Type, name:String):Bool {
						return switch (type.follow()) {
							case TInst(ref, _):
								var cls:ClassType = ref.get();

								while (cls != null) {
									for (field in cls.fields.get())
										if (field.name == name)
											return true;

									cls = cls.superClass == null ? null : cls.superClass.t.get();
								}

								return false;

							default:
								return true;
						}
					}

					/**
					 * A private type nested in `t`, or null when every name in it can be written from
					 * the bridge module.
					 *
					 * Asked only where a type name is actually printed: a local's type, the parameters
					 * of a `new`, and an explicit cast. A field whose private type prints as `[]` does
					 * not name it.
					 */
					function privateName(t:Type):Null<String> {
						if (t == null)
							return null;

						return switch (t) {
							case TInst(r, params):
								var c = r.get();
								if (c.isPrivate)
									typePath(c.module, c.name);
								else {
									var found:Null<String> = null;
									for (p in params)
										if (found == null)
											found = privateName(p);
									found;
								}
							case TEnum(r, params):
								var c = r.get();
								if (c.isPrivate)
									typePath(c.module, c.name);
								else {
									var found:Null<String> = null;
									for (p in params)
										if (found == null)
											found = privateName(p);
									found;
								}
							case TAbstract(r, params):
								var c = r.get();
								if (c.isPrivate)
									typePath(c.module, c.name);
								else {
									var found:Null<String> = null;
									for (p in params)
										if (found == null)
											found = privateName(p);
									found;
								}
							case TType(r, params):
								if (r.get().isPrivate)
									privateName(t.follow());
								else {
									var found:Null<String> = null;
									for (p in params)
										if (found == null)
											found = privateName(p);
									found;
								}
							case TFun(args, ret):
								var found:Null<String> = privateName(ret);
								for (a in args)
									if (found == null)
										found = privateName(a.t);
								found;
							case TLazy(f):
								privateName(f());
							default:
								null;
						}
					}

					function look(t:TypedExpr):Void {
						if (t == null || reason != null)
							return;

						var named:Null<String> = switch (t.expr) {
							case TVar(v, _):
								privateName(v.t);
							case TNew(_, params, _):
								var found:Null<String> = null;
								for (p in params)
									if (found == null)
										found = privateName(p);
								found;
							case TCast(_, m) if (m != null):
								privateName(t.t);
							default:
								null;
						};
						if (named != null) {
							reason = 'it names $named, which is private';
							return;
						}

						switch (t.expr) {
							case TNew(c, _, _):
								reason = why(c.get(), 'constructs');

							case TTypeExpr(TClassDecl(c)):
								var cls:ClassType = c.get();

								if (cls.name.endsWith('_Impl_'))
									reason = 'it names the implementation of abstract ${cls.module}, which is reachable under no name';
								else
									reason = why(cls, 'names');

							case TField(_, FStatic(c, cf)):
								var cls:ClassType = c.get();

								if (cls.name.endsWith('_Impl_')) {
									/**
									 * A plain static of an abstract is rebuilt by `requalify`. What has no
									 * form reachable from outside is an instance member stored as a static
									 * on `_Impl_`: an `:impl` method, a `@:to` conversion (no `:impl` meta;
									 * `ByteArray.toBytes` prints as a static access of an instance field),
									 * a member whose first parameter is `this`, and `_new`.
									 */
									if (cf.get().meta.has(':impl') || cf.get().meta.has(':to') || cf.get().name == '_new'
										|| takesValue(cf.get()))
										reason = 'it calls ${cf.get().name} on abstract ${cls.module}, which has no form reachable from outside';

									return;
								}

								reason = why(cls, 'reads a static of');

							/**
							 * The rebuilt constructor is a method of the subclass. A `final` field can
							 * only be written by the class that declares it, so `kept = 1` becomes
							 * "cannot be accessed for writing".
							 */
							case TBinop(OpAssign | OpAssignOp(_), {expr: TField(_, FInstance(_, _, cf))}, _) if (cf.get().isFinal):
								reason = 'it assigns ${cf.get().name}, which is final';

							case TBinop(OpAssign | OpAssignOp(_), {expr: TLocal(v)}, _) if (v.name == 'this'):
								reason = 'it inlines an abstract\'s constructor, which assigns to `this`';

							/**
							 * An extern `(get, set)` property is already `n.set_value(0)` or `n.get_value()`
							 * in the typed AST (`FDynamic`). getTypedExpr keeps that call, and the extern
							 * does not declare it (`sys.thread.Tls`). A class that does declare the
							 * accessor, and a `Dynamic` receiver, still compile.
							 */
							case TCall({expr: TField(owner, FDynamic(name))}, _)
								if ((name.startsWith('set_') || name.startsWith('get_')) && !declaresField(owner.t, name)):
								reason = 'it reaches a property through $name, which its class does not declare';

							/**
							 * The same loss in the form it takes once the compiler has reduced it further: a
							 * write whose value no longer carries the abstract its field is declared as.
							 */
							case TBinop(OpAssign | OpAssignOp(_), {expr: TField(_, FInstance(_, _, cf))},
								{expr: TCast(_, _)}):
								switch (cf.get().type) {
									case TAbstract(declared, _) if (!declared.get().meta.has(':coreType')
										&& declared.get().name != 'Null'):
										reason = 'it writes ${cf.get().name} through a cast the compiler put there '
											+ 'in place of ${declared.toString()}, which no source may write';
									default:
								}

							/**
							 * A `for` over an array is two temps whose name is a backtick. `getTypedExpr`
							 * prints both as `_`, so `while (_ < _.length)` compares the array to an `Int`.
							 */
							case TBlock(el):
								var temps:Int = 0;
								for (s in el)
									switch (s.expr) {
										case TVar(v, _) if (v.name == '`' || v.name == '_' || ~/^[.]?_g\d*$/.match(v.name)):
											temps++;
										default:
									}
								if (temps > 1)
									reason = 'it repeats a for-loop temp, which getTypedExpr prints as one name';

							default:
						}

						if (reason == null)
							haxe.macro.TypedExprTools.iter(t, look);
					}

					look(e);
					return reason;
				}

				/**
				 * Whether a typed initializer references `this` anywhere.
				 *
				 * Such an initializer cannot be re-emitted into the constructor: either it reads instance
				 * state that is not set up yet, or (for an inlined abstract like `FlxPoint.get`) its body
				 * assigns to `this`, which is illegal outside that abstract.
				 *
				 * @param e The expression to test, or null.
				 * @return Whether `this` is reached.
				 */
				function referencesThis(e:TypedExpr):Bool {
					if (e == null)
						return false;

					switch (e.expr) {
						case TConst(TThis):
							return true;
						case TLocal(v) if (v.name == 'this'):
							return true;
						default:
					}

					var found:Bool = false;
					haxe.macro.TypedExprTools.iter(e, function(sub) {
						if (referencesThis(sub))
							found = true;
					});
					return found;
				}

				/**
				 * Whether a field initializer can be lifted into the bridge as-is.
				 *
				 * A pooled initializer such as `_lastClipRect = FlxRect.get(Math.NaN)` inlines to a block
				 * calling PRIVATE pool helpers. Those must still run, or the field stays null and the sprite
				 * crashes in `draw`, so a re-emitted init is wrapped in `@:privateAccess`.
				 *
				 * @param e The initializer, or null.
				 * @return Whether it is safe to re-emit.
				 */
				function reemittable(e:TypedExpr):Bool {
					return e != null && !referencesThis(e);
				}

				/**
				 * Collects a class's member initializers, which run before its constructor body and would
				 * otherwise be lost when the constructor chain is rebuilt.
				 *
				 * @param type The class to collect from.
				 * @return The initializer assignments.
				 */
				function fieldInits(type:ClassType):Array<Expr> {
					var inits:Array<Expr> = [];

					if (type == cls)
						return inits;

					for (field in type.fields.get()) {
						switch (field.kind) {
							default:
							case FVar(_, write):
								switch (write) {
									case AccNormal, AccCall, AccInline, AccNo:
									default: continue;
								}

								var e = field.expr();
								if (!reemittable(e))
									continue;

								var value:Expr = requalify(e, mapTyped(e));
								inits.push(macro std.Reflect.setField(this, $v{field.name}, @:privateAccess $value));
						}
					}

					return inits;
				}

				/**
				 * A field initializer that would be lifted, but cannot be written from the bridge.
				 *
				 * `var box:Box = new Box(new Hidden())` is not part of the constructor expression the
				 * body check sees, and the field's own type is public. The lifted `new Hidden()` still
				 * names a private type (`Cannot access private type`).
				 *
				 * @param type The class whose initializers are considered.
				 * @return Why one cannot be re-emitted, or null.
				 */
				function fieldInitProblem(type:ClassType):Null<String> {
					if (type == cls)
						return null;

					for (field in type.fields.get()) {
						switch (field.kind) {
							case FVar(_, write):
								switch (write) {
									case AccNormal, AccCall, AccInline, AccNo:
										var e:TypedExpr = field.expr();
										if (e == null || !reemittable(e))
											continue;
										var problem:Null<String> = reemittableConstructor(e);
										if (problem != null)
											return problem;
									default:
								}
							default:
						}
					}

					return null;
				}

				/**
				 * Rebuilds a class's constructor as an anonymous function, walking up the superclass chain.
				 *
				 * @param type The class whose constructor is rebuilt.
				 * @return The constructor as a function expression.
				 */
				function mapConstructor(type:ClassType, ?types:Array<Type>):Expr {
					/**
					 * The `extends` clause's arguments, bound before this class's body is rebuilt.
					 *
					 * A chain is walked up one class at a time and only the class was carried, so a
					 * parameter bound two levels down was not in scope by the time the body naming it was
					 * reached: `new FlxTypedGroup<T>(size)` came back out as `T`.
					 */
					if (types != null)
						for (i => given in types)
							if (i < type.params.length)
								generics.set(type.params[i].name, bindType(toCT(given)));

					if (type.constructor == null) {
						var initProblem:Null<String> = fieldInitProblem(type);
						if (initProblem != null) {
							nativeSuper = true;
							nativeSuperArgs = [];
							return {
								pos: pos,
								expr: EFunction(FAnonymous, {
									args: [],
									expr: macro throw $v{typePath(type.module, type.name)}
										+ ' is constructed by Haxe, so its rebuilt constructor must not be called',
									ret: macro :Void
								})
							};
						}

						var inits:Array<Expr> = fieldInits(type);

						if (type.superClass != null) {
							switch (mapConstructor(type.superClass.t.get(), type.superClass.params).expr) {
								case EFunction(_, fun):
									inits.push(fun.expr);
									return {
										pos: pos,
										expr: EFunction(FAnonymous,
											{args: fun.args, expr: macro $b{inits}, ret: fun.ret})
									};
								default:
							}
						}

						return {
							pos: pos,
							expr: EFunction(FAnonymous, {args: [], expr: macro $b{inits}, ret: macro :Void})
						};
					}
					var constr = type.constructor.get();

					var args = null, ret = null;
					switch (constr.type) {
						default:
						case TFun(aargs, rret):
							args = aargs;
							ret = rret;
						case TLazy(lazy):
							switch (lazy()) {
								default:
								case TFun(aargs, rret):
									args = aargs;
									ret = rret;
							}
					}

					var typedConstr:TypedExpr = constr.expr();

					var refusal:Null<String> = reemittableConstructor(typedConstr);
					if (refusal == null)
						refusal = fieldInitProblem(type);

					if (refusal != null) {
						/**
						 * A base whose constructor cannot be rebuilt may still be written out by hand.
						 *
						 * Rebuilding turns the compiler's own output back into source, and some of that
						 * does not survive the trip: `h3d.scene.Object` sets its flags through an abstract
						 * whose methods mutate `this`, so every flag property inlines to arithmetic on the
						 * underlying `Int` against a field typed as the abstract, which no source may
						 * write. None of that is a fact about the class. The same constructor written out
						 * in ordinary source types perfectly well, because at source level those
						 * operations are ordinary.
						 *
						 * So a base may carry a shim: `hxscript.shim.<its path, flattened>` with a static
						 * `init` taking the instance and the base constructor's arguments. When one is
						 * there it becomes the body of `__constructSuper`, and everything downstream is
						 * unchanged: `super(...)` in a script still calls that, on an instance allocated
						 * the same way, so nothing about how a bridge is built or constructed moves.
						 *
						 * A base with no shim is refused exactly as before, with the reason and the
						 * remedy.
						 */
						var shim:Null<Array<String>> = shimFor(type);

						if (shim == null) {
							/**
							 * Nothing to rebuild it from, so it is not rebuilt: Haxe constructs it.
							 *
							 * The bridge gets a real constructor calling a real `super`. On hxcpp and
							 * HashLink that one can be run on an instance that exists, so the script's
							 * `super(...)` does. Elsewhere the instance is allocated through it rather
							 * than emptily, which `Construction.constructed` deals with.
							 */
							nativeSuper = true;
							nativeSuperArgs = args;

							return {
								pos: pos,
								expr: EFunction(FAnonymous, {
									args: [for (arg in args) {name: arg.name, opt: arg.opt, type: toCT(arg.t)}],
									expr: macro throw $v{typePath(type.module, type.name)}
										+ ' is constructed by Haxe, so its rebuilt constructor must not be called',
									ret: macro :Void
								})
							};
						}

						var passed:Array<Expr> = [macro this];
						for (arg in args)
							passed.push(macro $i{arg.name});

						return {
							pos: pos,
							expr: EFunction(FAnonymous, {
								args: [for (arg in args) {name: arg.name, opt: arg.opt, type: toCT(arg.t)}],
								expr: {pos: pos, expr: ECall(macro $p{shim}, passed)},
								ret: macro :Void
							})
						};
					}

					/**
					 * An inlined abstract method prints its receiver as `var this = ...`, and every
					 * later `this` in that block means the receiver. Left as `this`, it is the instance,
					 * so `scrollFactor.set` writes the sprite. Renaming the local, and the `this` after
					 * it until the block ends, keeps the constructor rebuilt.
					 *
					 * Except where the typer kept the instance: the call's arguments are bound in the
					 * same block, so in `byId.set(this.id, this)` both `this` of the arguments are the
					 * instance, printed like the receiver. `instanceThis` holds where those are, less
					 * any position the receiver also has: an implicit conversion moves the inlined body
					 * onto the field it converts, so there both are at `id`, and the receiver wins.
					 */
					var receivers:Int = 0;

					function thisKey(p:Position):String {
						var info = Context.getPosInfos(p);
						return info.file + ':' + info.min + ':' + info.max;
					}

					var instanceThis:Map<String, Bool> = [];
					var receiverThis:Map<String, Bool> = [];

					function findInstanceThis(t:TypedExpr):Void {
						switch (t.expr) {
							case TConst(TThis):
								instanceThis.set(thisKey(t.pos), true);
							case TLocal(v) if (v.name == 'this'):
								receiverThis.set(thisKey(t.pos), true);
							default:
						}
						haxe.macro.TypedExprTools.iter(t, findInstanceThis);
					}
					findInstanceThis(typedConstr);
					for (key in receiverThis.keys())
						instanceThis.remove(key);

					function renameReceiver(e:Expr, to:Null<String>):Expr {
						return switch (e.expr) {
							case EConst(CIdent('this')) if (to != null && !instanceThis.exists(thisKey(e.pos))):
								{pos: e.pos, expr: EConst(CIdent(to))};

							case EBlock(exprs):
								var current:Null<String> = to;
								var out:Array<Expr> = [];

								for (statement in exprs) {
									switch (statement.expr) {
										case EVars(vars):
											var renamed:Array<Var> = [];

											for (v in vars) {
												var value:Null<Expr> = v.expr == null ? null : renameReceiver(v.expr, current);

												if (v.name == 'this')
													current = '__receiver' + (receivers++);

												renamed.push({
													name: v.name == 'this' ? current : v.name,
													type: v.type,
													expr: value,
													isFinal: v.isFinal,
													isStatic: v.isStatic,
													meta: v.meta
												});
											}

											out.push({pos: statement.pos, expr: EVars(renamed)});

										default:
											out.push(renameReceiver(statement, current));
									}
								}

								{pos: e.pos, expr: EBlock(out)};

							default:
								e.map(function(sub:Expr):Expr return renameReceiver(sub, to));
						}
					}

					var expr = renameReceiver(requalify(typedConstr, Context.getTypedExpr(typedConstr)), null);
					switch (expr.expr) {
						default:
						case EFunction(_, fun):
							expr = fun.expr;
					}

					/**
					 * Drops the `null`s `getTypedExpr` appended for omitted optional arguments.
					 *
					 * The typer marks those `null`s with the call's own position. A `null` written in
					 * the source carries its own, so it stays, including one in the middle of a call.
					 * A basic-type parameter cannot take the ones the typer inserted.
					 *
					 * @param call The call or `new`, whose position the inserted `null`s share.
					 * @param params Its printed arguments.
					 * @return The arguments that were written.
					 */
					function written(call:Expr, params:Array<Expr>):Array<Expr> {
						var at = Context.getPosInfos(call.pos);
						var out:Array<Expr> = params.copy();

						while (out.length > 0) {
							var last:Expr = out[out.length - 1];
							var p = Context.getPosInfos(last.pos);

							switch (last.expr) {
								case EConst(CIdent('null')) if (p.min == at.min && p.max == at.max && p.file == at.file):
									out.pop();
								default:
									break;
							}
						}

						return out;
					}

					/** @return Whether an expression is a number or a truth value written down, which an inlined call puts in place of an argument. */
					function isFixed(e:Expr):Bool {
						return switch (e.expr) {
							case EConst(CInt(_) | CFloat(_) | CIdent('true' | 'false')): true;
							case EParenthesis(inner) | EUnop(OpNeg, false, inner): isFixed(inner);
							case _: false;
						}
					}

					function mapSuper(e:Expr) {
						return switch (e.expr) {
							/** Haxe refuses to compare one with null where a static platform has no null for it. */
							case EBinop(op = OpEq | OpNotEq, fixed, {expr: EConst(CIdent('null'))}) if (isFixed(fixed)):
								macro $v{op == OpNotEq};

							case ENew(t, params):
								if (StringTools.endsWith(t.name, '_Impl_'))
									t.name = t.name.replace('_Impl_', '');

								{
									pos: pos,
									expr: ENew(t, [for (param in written(e, params)) mapSuper(param)])
								}

							case ECall(callee, params):
								{
									pos: pos,
									expr: ECall(switch (callee.expr) {
										case EConst(CIdent('super')):
											mapConstructor(type.superClass.t.get(), type.superClass.params);
										default:
											mapSuper(callee);
									}, [for (param in written(e, params)) mapSuper(param)])
								}

							case EConst(CIdent('super')):
								mapConstructor(type.superClass.t.get(), type.superClass.params);

							default:
								e.map(mapSuper);
						}
					}

					/**
					 * `getTypedExpr` prints the iterator a loop over an abstract calls (an OpenFL
					 * `Vector`) as `for (x in (cast v).iterator())`. That `cast` has no type, so the
					 * reprinted loop calls `iterator()` on a monomorph and iterates a `Dynamic` value,
					 * which the compiler rejects. The call takes the abstract value itself.
					 */
					function uncast(e:Expr):Expr {
						return switch (e.expr) {
							case EParenthesis(sub) | ECast(sub, null): uncast(sub);
							default: e;
						}
					}

					function uncastIterables(e:Expr):Expr {
						return switch (e.expr) {
							case EFor({expr: EBinop(op = OpIn | OpArrow, v, iterable), pos: itPos}, body):
								var it:Expr = uncast(iterable);
								it = switch (it.expr) {
									case ECall({expr: EField(receiver, name), pos: fieldPos}, args):
										{pos: it.pos, expr: ECall({pos: fieldPos, expr: EField(uncast(receiver), name)}, args)};
									default: it;
								}
								{pos: e.pos, expr: EFor({pos: itPos, expr: EBinop(op, v, uncastIterables(it))}, uncastIterables(body))};

							default:
								e.map(uncastIterables);
						}
					}

					var constrExpr = uncastIterables(expr).map(mapSuper);
					var body:Array<Expr> = switch (constrExpr) {
						case {pos: _, expr: EBlock(a)}: a;
						case e: [e];
					}

					body = fieldInits(type).concat(body);
					constrExpr = macro $b{body};

					/**
					 * An argument whose name is also a package hides that package in the rebuilt body.
					 *
					 * `getTypedExpr` writes a static call as `demo.Service.ping()`. Inside
					 * `new(demo:Service)` that path is a field read of the argument, and the compile
					 * stops on `demo.Service has no field Service`. The argument is renamed. The
					 * package path is left as it is.
					 */
					var argNames:Map<String, Bool> = [for (a in args) a.name => true];
					var shadowed:Map<String, String> = [];

					function identChain(e:Expr):Null<Array<String>> {
						return switch (e.expr) {
							case EConst(CIdent(name)): [name];
							case EField(owner, name, _):
								var rest:Null<Array<String>> = identChain(owner);
								if (rest == null)
									null;
								else {
									rest.push(name);
									rest;
								}
							default: null;
						}
					}

					function chainIsType(parts:Array<String>):Bool {
						if (parts.length < 2)
							return false;
						var acc:String = parts[0];
						for (i in 1...parts.length) {
							acc += "." + parts[i];
							try {
								Context.getType(acc);
								return true;
							} catch (_:Dynamic) {}
						}
						return false;
					}

					function findShadow(e:Expr):Expr {
						var parts:Null<Array<String>> = identChain(e);
						if (parts != null && argNames.exists(parts[0]) && chainIsType(parts))
							shadowed.set(parts[0], '__hxscript_' + parts[0]);
						return e.map(findShadow);
					}

					findShadow(constrExpr);

					function unshadow(e:Expr):Expr {
						return switch (e.expr) {
							case EField(_, _, _):
								var parts:Null<Array<String>> = identChain(e);
								if (parts != null && chainIsType(parts))
									e;
								else
									e.map(unshadow);
							case EConst(CIdent(name)) if (shadowed.exists(name)):
								{pos: e.pos, expr: EConst(CIdent(shadowed.get(name)))};
							default:
								e.map(unshadow);
						}
					}

					if (!Lambda.empty(shadowed))
						constrExpr = unshadow(constrExpr);

					var defaults:Array<Expr> = [];
					switch (constr.expr().expr) {
						default:
						case TFunction(fun):
							for (arg in fun.args) {
								if (arg.value == null) {
									defaults.push(null);
									continue;
								}

								/** A text of an argument that is one is written as it was declared (`options:String = ""`), any other value cast. */
								switch (arg.value.expr) {
									case TConst(TString(s)) if (isStdString(arg.v.t)):
										defaults.push(macro $v{s});
									default:
										var expr = Context.getTypedExpr(arg.value);
										defaults.push(macro cast $expr);
								}
							}
					}
					return {
						pos: pos,
						expr: EFunction(FAnonymous, {
							args: [
								for (i => arg in args) {
									/** One with a value in place of null never is null, and hxcpp keeps what may be as `Dynamic`. */
									var defaultValue:Expr = defaults[i];
									var isEmpty:Bool = defaultValue == null || defaultValue.expr.match(ECast({expr: EConst(CIdent('null'))}, _));
									{
										name: shadowed.exists(arg.name) ? shadowed.get(arg.name) : arg.name,
										value: defaultValue == null ? null : unshadow(defaultValue),
										opt: (defaultValue == null ? arg.opt : null),
										type: bindType(toCT(isEmpty ? arg.t : unnulled(arg.t)))
									}
								}
							],
							expr: constrExpr,
							ret: toCT(ret)
						})
					};
				}

				var rebuilt:Expr = mapConstructor(type, types);
				var inPlace:Bool = nativeSuper && !Context.defined('cppia') && (Context.defined('cpp') || Context.defined('hl'));
				if (inPlace)
					rebuilt = constructorInPlace(superArgumentsOf(type));

				switch (rebuilt.expr) {
					default:
					case EFunction(_, fun):
						hasConstructor = true;

						/** neko has no function kept as a value that takes more than five arguments. */
						if (Context.defined('neko') && fun.args.length > 5) {
							var given:Array<Expr> = [for (i in 0...fun.args.length) macro __given[$v{i}]];
							constructing = macro std.Reflect.makeVarArgs(function(__given:Array<Dynamic>):Dynamic {
								__constructSuper($a{given});
								return null;
							});
						}

						fields.push({
							pos: pos,
							meta: [{pos: pos, name: ':privateAccess'}],
							name: '__constructSuper',
							kind: FFun({
								args: fun.args,
								expr: {pos: pos, expr: EMeta({pos: pos, name: ':privateAccess'}, fun.expr)},
								ret: fun.ret
							})
						});
				}

				/**
				 * A real constructor, for a base whose own could not be rebuilt.
				 *
				 * This is what makes the base run as Haxe compiled it rather than as something turned
				 * back into source, so nothing about it has to survive that trip. Allocation moves with
				 * it: `ScriptedClass` builds one of these through `Type.createInstance` instead of
				 * emptily, which is why it needs the base's arguments before the instance exists.
				 */
				if (nativeSuper && !fields.exists(function(f:Field):Bool return f.name == 'new')) {
					/**
					 * The signature is the immediate base's, not that of whichever ancestor could not be
					 * rebuilt. Those are often different: `h3d.scene.Interactive` takes a collider and a
					 * parent while the `h3d.scene.Object` below it takes only a parent, and generating
					 * the ancestor's signature made `super(parent)` pass a parent where a collider goes.
					 */
					var direct:Array<{name:String, opt:Bool, t:Type}> = superArgumentsOf(type);

					var construct:Expr = {
						pos: pos,
						expr: ECall({pos: pos, expr: EConst(CIdent('super'))}, [for (arg in direct) macro $i{arg.name}])
					};

					fields.push({
						pos: pos,
						access: [APublic],
						meta: [{pos: pos, name: ':keep'}],
						name: 'new',
						kind: FFun({
							args: [for (arg in direct) {name: arg.name, opt: arg.opt, type: toCT(arg.t)}],
							expr: inPlace ? construct : macro {
								hxscript.types.Construction.begin(this);
								$construct;
							},
							ret: macro :Void
						})
					});

					if (!inPlace)
						fields.push({
							pos: pos,
							access: [APublic, AStatic],
							name: '__nativeSuper',
							kind: FVar(macro :Bool, macro true)
						});
				}
			}

			for (field in typeFields) {
				if (ignoreFields.contains(field.name))
					continue;

				if (!knownFields.contains(field.name))
					knownFields.push(field.name);

				switch (field.kind) {
					case FMethod(kind):
						/**
						 * Inline `toString` is skipped below (it cannot be overridden) but it is
						 * still inherited. If we then emit our own `toString` without `override`,
						 * Haxe errors (`lime.math.Vector4`). Count it before that skip.
						 */
						if (field.name == 'toString')
							hasToString = true;

						if (omittedFields.contains(field.name) || dynamicFields.contains(field.name))
							continue;

						if (field.meta.has(':generic')) {
							omittedFields.push(field.name);
							continue;
						}

						if (kind.match(MethDynamic)) {
							dynamicFields.push(field.name);
							continue;
						}

						switch (kind) {
							case MethInline:
								if (!inlinedFields.contains(field.name))
									inlinedFields.push(field.name);
								omittedFields.push(field.name);
								continue;
							case MethMacro:
								omittedFields.push(field.name);
								continue;
							default:
								if (field.isFinal) {
									omittedFields.push(field.name);
									continue;
								}
						}

						/**
						 * A `toString` that takes arguments stays the host's. hxcpp hides the one every object has behind
						 * such a method, and the class it generates for scripts then does not compile.
						 */
						var takesArguments:Bool = switch (TypeTools.follow(field.type)) {
							case TFun(taken, _): taken.length > 0;
							case _: true;
						};

						if (field.name != 'toString' || !takesArguments) {
							var args:Array<{t:Type, opt:Bool, name:String}> = null, ret = null, expr:Expr;
							switch (field.type) {
								default:
								case TFun(aargs, rret):
									args = aargs;
									ret = rret;
								case TLazy(lazy):
									switch (lazy()) {
										default:
										case TFun(aargs, rret):
											args = aargs;
											ret = rret;
									}
							}
							if (args == null)
								continue;
							var gathers:Bool = args.length > 0 && isRest(args[args.length - 1].t);

							var defaults:Array<Null<Expr>> = defaultsOf(field);
							var top:Null<Array<Type>> = defaults.exists(value -> value != null) ? takenAtTop(type, field.name) : null;
							var omissions:Array<Omission> = [for (i => arg in args) defaults[i] == null ? null : omission(arg, i, defaults[i], top[i])];

							var argsArray:Array<Expr> = [for (i => arg in args) omissions[i] == null ? macro cast $i{arg.name} : macro cast ${omissions[i].value}];
							var superArgs:Array<Expr> = [for (i => arg in args) omissions[i] == null ? macro $i{arg.name} : omissions[i].value];
							var handed:Expr = macro $a{argsArray};
							if (gathers) {
								var last:String = args[args.length - 1].name;
								handed = macro ($a{argsArray.slice(0, -1)} : Array<Dynamic>).concat(cast $i{last}.toArray());
								superArgs[superArgs.length - 1] = {expr: EUnop(OpSpread, false, macro $i{last}), pos: pos};
							}

							var isVoid:Bool = switch (ret) {
								case TAbstract(t, _): (t.get().name == 'Void');
								default: false;
							}
							var f:String = field.name;

							/**
							 * What the script's member is called on. A script's own function is a closure
							 * and ignores it, but the base's methods are held among the instance's locals
							 * too, and on JavaScript and neko one read off the instance is not bound to it:
							 * called on the interpreter, `addEventListener` inside a scripted subclass of an
							 * NME `Sprite` stored its listener on the interpreter object. The instance is
							 * passed there instead. Elsewhere the method is bound, so nothing changes.
							 */
							var unbound:Bool = Context.defined('js') || Context.defined('neko');
							var receiver:Expr = unbound ? macro this : macro __interp;

							/**
							 * Every local here is `__` prefixed, because this body is written around a
							 * method whose parameters it does not choose. One of them was called `r`,
							 * which is what `h3d.scene.Object` names a colour component, and the
							 * generated `var r:Dynamic` then shadowed the argument: the call passed the
							 * uninitialised temp instead of the value, and Haxe caught it as `Local
							 * variable r used without being initialized`. A name a base cannot plausibly
							 * use is the whole fix.
							 */
							var run:Expr = macro var __result:Dynamic = hxscript.types.Construction.callOverride(this, $receiver, __name, $handed);
							var tests:Array<Expr> = [for (i => one in omissions) if (one != null && one.test != null && i < 32) macro if (${one.test}) __out |= $v{1 << i}];
							if (tests.length > 0)
								run = macro @:mergeBlock {
									var __out:Int = 0;
									$b{tests};
									var __result:Dynamic = hxscript.types.Construction.callOverride(this, $receiver, __name, $handed, __out);
								};

							expr = macro {
								var __name:String = $v{f};
								if (__vars != null) {
									if (__func == __name)
										__func = '';
									else if (__vars.exists(__name)) {
										$run;
										${isVoid ? macro return : Members.isClass(ret) ? macro return cast hxscript.types.Lending.given(__result) : macro return cast __result}
									}
								}

								if (__safe) {
									try {
										${isVoid ? macro super.$f($a{superArgs}) : macro return super.$f($a{superArgs})}
									} catch (__e:Dynamic) {
										__base.threw(__e, __name);
										__base.onInstanceError(__e, __name, this);
										${isVoid?macro return:macro return cast null}
									}
								} else {
									${isVoid ? macro super.$f($a{superArgs}) : macro return super.$f($a{superArgs})}
								}
							};

							var buildField:Field = fields.find(function(f:Field) return (f.name == field.name));
							if (buildField == null) {
								var access:Array<Access> = [AOverride];
								if (field.isPublic)
									access.push(APublic);
								if (field.isExtern)
									access.push(AExtern);
								if (field.isAbstract)
									access.push(AAbstract);

								var ownParams:Array<TypeParamDecl> = [
									for (p in field.params) {
										var constraints:Array<ComplexType> = switch (p.t) {
											case TInst(t, _):
												switch (t.get().kind) {
													case KTypeParameter(cs): [for (c in cs) toCT(c)];
													default: [];
												}
											default: [];
										}

										{name: p.name.substr(p.name.lastIndexOf('.') + 1), constraints: constraints};
									}
								];
								var ownParamNames:Array<String> = [for (p in ownParams) p.name];

								var cantInfer:Bool = false;
								/**
								 * Substitutes a bound concrete type for a type parameter.
								 *
								 * @param t The type to substitute in.
								 * @return The type with parameters resolved.
								 */
								function mapGeneric(t:ComplexType) {
									if (t == null)
										return macro :Dynamic;

									switch (t) {
										case TPath(p):
											var short:String = p.name.substr(p.name.lastIndexOf('.') + 1);

											if (generics.exists(p.name)) {
												return generics.get(p.name);
											} else if (generics.exists(short) && p.name != short) {
												return generics.get(short);
											} else if (ownParamNames.indexOf(short) >= 0) {
												return TPath({pack: [], name: short, params: p.params});
											} else if (short.length == 1) {
												cantInfer = true;
												return t;
											} else {
												if (p != null) {
													for (i => param in p.params)
														p.params[i] = switch (param) {
															case TPType(p): TPType(mapGeneric(p));
															default: param;
														}
												}
												return t;
											}
										case TOptional(t):
											return TOptional(mapGeneric(t));
										case TNamed(n, t):
											return TNamed(n, mapGeneric(t));
										case TFunction(args, ret):
											return TFunction([for (arg in args) mapGeneric(arg)], mapGeneric(ret));
										case TParent(t):
											return TParent(mapGeneric(t));
										default:
											return t;
									}
								}

								var accessible:Bool = typeAccessible(ret);
								for (arg in args)
									if (!typeAccessible(arg.t))
										accessible = false;
								if (!accessible) {
									omittedFields.push(f);
									if (traceBuild)
										Context.info('Skipping $f of ${cls.name}: signature uses an inaccessible type',
											pos);
									continue;
								}

								var args:Array<FunctionArg> = [
									for (i => arg in args) {
										var omission:Null<Omission> = omissions[i];
										var standIn:Null<Expr> = omission?.standIn;
										{
											name: omission?.name ?? arg.name,
											value: standIn,
											type: omission == null ? mapGeneric(toCT(arg.t)) : omission.type,
											opt: omission == null ? arg.opt : standIn == null
										}
									}
								];
								/**
								 * A call through `Dynamic` leaves the return as an unbound monomorph.
								 * Printing that as `Dynamic` makes the override disagree with the parent
								 * (`Dynamic should be Unknown`). Leaving the return off lets it stay open.
								 */
								var ret = switch (ret) {
									case TMono(r) if (r.get() == null): null;
									case TLazy(f):
										switch (f()) {
											case TMono(r) if (r.get() == null): null;
											default: mapGeneric(toCT(ret));
										}
									default: mapGeneric(toCT(ret));
								};

								if (cantInfer) {
									omittedFields.push(f);
									if (traceBuild)
										Context.info('Couldn\'t override field $f of ${cls.name}', pos);
									continue;
								}

								fields.push({
									pos: pos,
									access: access,
									name: f,
									kind: FFun({
										args: args,
										expr: expr,
										ret: ret,
										params: ownParams
									})
								});
							}
						}

					case FVar(_, _):
				}
			}

			if (type.superClass != null)
				setFields(type.superClass.t.get(), types == null ? type.superClass.params : [for (given in type.superClass.params) given.applyTypeParameters(type.params, types)]);
		}
		setFields(cls /*, [for (param in cls.params) param.t]*/);

		if (!hasToString) {
			fields.push({
				pos: pos,
				access: [APublic],
				name: 'toString',
				kind: FFun({
					args: [],
					expr: macro {
						if (__vars != null && __vars.exists('toString'))
							return __vars.get('toString').r();

						return __base.path;
					},
					ret: macro :String
				})
			});
		}
		if (!hasConstructor) {
			fields.push({
				pos: pos,
				name: '__constructSuper',
				kind: FFun({
					args: [],
					expr: macro {
						if (!hxscript.types.ScriptedTools.isConstructible(__base))
							throw '${__base.path} does not have a constructor';
					},
					ret: macro :Void
				})
			});
		}

		var newExpr = macro {
			__vars = new Map();
			__func = '';
			__fields = [];

			__base = base;
			__safe = base.safe;
			__interp = std.Type.createInstance(hxscript.Config.interpClass, [base.interp.environment, this]);

			var entry:Dynamic = hxscript.types.Construction.bind(this, base, __interp, __vars, __fields, $constructing, arguments != null);

			/** Built before the constructor runs, so a compiled constructor body can reach a slot too. */
			if (hxscript.types.ScriptedTools.wantsSlots)
				__slots = hxscript.types.ScriptedTools.slotsFor(base, __vars);

			if (arguments == null)
				return;

			if (__safe) {
				try {
					hxscript.runtime.Wide.run(this, entry, arguments);
				} catch (e:Dynamic) {
					base.threw(e, 'new');
					base.onInstanceError(e, 'new', this);
				}
			} else {
				hxscript.runtime.Wide.run(this, entry, arguments);
			}
		};
		fields.push({
			pos: pos,
			name: '__scriptConstruct',
			kind: FFun({
				args: [
					{name: 'base', type: macro :hxscript.types.ScriptedClass},
					{name: 'arguments', type: macro :Array<Dynamic>}
				],
				expr: newExpr,
				ret: macro :Void
			})
		});

		var superClass = cls.superClass?.t.get();
		var path:Array<String>;

		if (superClass != null) {
			path = superClass.pack.copy();
			path.push(superClass.name);
		} else {
			path = cls.pack.copy();
			path.push(cls.name);
		}

		/**
		 * @param name What holds the name of a field.
		 * @return Whether the host's part of the instance has it.
		 */
		function hostHas(name:Expr):Expr {
			if (bridgeOnly.length == 0)
				return macro (instanceFields.contains($name) || std.Reflect.hasField(this, $name));

			return macro (instanceFields.contains($name) || (!bridgeFields.contains($name) && std.Reflect.hasField(this, $name)));
		}

		if (bridgeOnly.length > 0)
			fields.push({
				pos: pos,
				access: [AStatic],
				name: 'bridgeFields',
				kind: FVar(macro :Array<String>, macro $v{bridgeOnly}),
			});

		fields = fields.concat([
			{
				pos: pos,
				name: '__base',
				kind: FVar(macro :hxscript.types.ScriptedClass),
			},
			{
				pos: pos,
				name: '__safe',
				kind: FVar(macro :Bool),
			},
			{
				pos: pos,
				access: [AStatic, APublic],
				name: 'instanceFields',
				kind: FVar(macro :Array<String>, macro $v{knownFields}),
			},
			{
				pos: pos,
				access: [AStatic, APublic],
				name: 'inlinedFields',
				kind: FVar(macro :Array<String>, macro $v{inlinedFields}),
			},
			{
				pos: pos,
				access: [AStatic, APublic],
				name: 'unexposedFields',
				kind: FVar(macro :Array<String>, macro $v{omittedFields}),
			},
			{
				pos: pos,
				name: '__vars',
				kind: FVar(macro :Map<String, hxscript.runtime.Variable>),
			},
			{
				pos: pos,
				name: '__slots',
				kind: FVar(macro :haxe.ds.Vector<hxscript.runtime.Variable>),
			},
			{
				pos: pos,
				name: '__fields',
				kind: FVar(macro :Array<String>),
			},
			{
				pos: pos,
				name: '__func',
				kind: FVar(macro :String),
			},
			{
				pos: pos,
				name: '__interp',
				kind: FVar(macro :hxscript.runtime.Interp),
			},
			{
				pos: pos,
				access: [APublic, AStatic],
				name: 'getBaseClass',
				kind: FFun({
					args: [],
					expr: macro return $v{path.join('.')},
					ret: macro :String
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'reflectHasField',
				kind: FFun({
					args: [{name: 'field', type: macro :String}],
					expr: macro {
						if (hxscript.macro.Scripted.ignoreFields.contains(field))
							return false;
						return (${hostHas(macro field)} || __vars.exists(field));
					},
					ret: macro :Bool
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'reflectGetField',
				kind: FFun({
					args: [{name: 'field', type: macro :String}],
					expr: macro {
						var __kept:Bool = hxscript.types.AbstractTools.takesBox();
						if (hxscript.macro.Scripted.ignoreFields.contains(field))
							return null;
						if (${hostHas(macro field)}) {
							return std.Reflect.field(this, field);
						} else if (__vars.exists(field)) {
							var __slot:hxscript.runtime.Variable = __vars.get(field);
							return __kept ? __slot.a ?? __slot.r : hxscript.types.AbstractTools.opened(__slot.r);
						}
						return null;
					},
					ret: macro :Dynamic
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'reflectSetField',
				kind: FFun({
					args: [{name: 'field', type: macro :String}, {name: 'value', type: macro :Dynamic}],
					expr: macro {
						if (hxscript.macro.Scripted.ignoreFields.contains(field))
							return null;
						if (${hostHas(macro field)}) {
							std.Reflect.setField(this, field, value);
							return std.Reflect.field(this, field);
						} else if (__vars.exists(field)) {
							return __interp.keepIn(__vars.get(field), value);
						}
						return null;
					},
					ret: macro :Dynamic
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'reflectGetProperty',
				kind: FFun({
					args: [{name: 'property', type: macro :String}],
					expr: macro {
						var __kept:Bool = hxscript.types.AbstractTools.takesBox();
						if (hxscript.macro.Scripted.ignoreFields.contains(property))
							return null;
						if (${hostHas(macro property)}) {
							return std.Reflect.getProperty(this, property);
						} else if (__vars.exists(property)) {
							var __value:Dynamic = __interp.getLocal(property, __vars);
							return __kept ? __value : hxscript.types.AbstractTools.opened(__value);
						}
						return null;
					},
					ret: macro :Dynamic
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'reflectSetProperty',
				kind: FFun({
					args: [{name: 'property', type: macro :String}, {name: 'value', type: macro :Dynamic}],
					expr: macro {
						if (hxscript.macro.Scripted.ignoreFields.contains(property))
							return null;
						if (${hostHas(macro property)}) {
							std.Reflect.setProperty(this, property, value);
							return std.Reflect.getProperty(this, property);
						} else if (__vars.exists(property)) {
							return __interp.setLocal(property, value, __vars);
						}
						return null;
					},
					ret: macro :Dynamic
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'reflectListFields',
				kind: FFun({
					args: [],
					/**
						`Reflect.fields` answers with what an instance stores. The slots carry a class's
						methods beside its variables, properties nothing is stored for, and what `super`
						is in each class above, so each is asked of the class.
					**/
					expr: macro {
						var fields = [
							for (f in std.Reflect.fields(this))
								if (!hxscript.macro.Scripted.ignoreFields.contains(f)) f
						];
						for (f in __vars.keys()) {
							if (hxscript.macro.Scripted.ignoreFields.contains(f) || fields.contains(f))
								continue;
							if (__base == null || __base.stores(f))
								fields.push(f);
						}
						return fields;
					},
					ret: macro :Array<String>
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'typeGetClass',
				kind: FFun({
					args: [],
					expr: macro {return __base;},
					ret: macro :hxscript.types.ScriptedClass
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'typeCreateInstance',
				kind: FFun({
					args: [{name: 'args', type: macro :Array<Dynamic>}],
					expr: macro {throw 'Invalid'; return null;},
					ret: macro :Dynamic
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'typeCreateEmptyInstance',
				kind: FFun({
					args: [],
					expr: macro {throw 'Invalid'; return null;},
					ret: macro :Dynamic
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'typeGetInstanceFields',
				kind: FFun({
					args: [],
					expr: macro {return [];},
					ret: macro :Array<String>
				})
			},
			{
				pos: pos,
				access: [APublic],
				name: 'typeGetClassFields',
				kind: FFun({
					args: [],
					expr: macro {return [];},
					ret: macro :Array<String>
				})
			}
		]);

		return fields.concat(showing(cls, pos));
	}

	#if macro
	/**
	 * What lets the host reach the members a script gives an object, see `Shown`. HashLink asks a method of the object for
	 * a field it has not got. On hxcpp a class behind the bridge does that, which `blank` makes an object of, and it tells the
	 * class of the script too, see `Lending`.
	 */
	static function showing(cls:ClassType, pos:haxe.macro.Expr.Position):Array<haxe.macro.Expr.Field> {
		if (Context.defined('hl'))
			return [{
				pos: pos,
				meta: [{name: ':keep', pos: pos}],
				name: '__get_field',
				kind: FFun({
					args: [{name: 'hash', type: macro :Int}],
					expr: macro return hxscript.runtime.Shown.find(this, hash),
					ret: macro :Dynamic
				})
			}];
		if (!Context.defined('cpp') || Context.defined('cppia'))
			return [];

		var own:String = cls.name + '_obj';
		var shown:String = '::hxscript::runtime::Shown_obj';
		var lending:String = '::hxscript::types::Lending_obj';
		cls.meta.add(':cppNamespaceCode', [macro $v{'
class ${cls.name}_shown : public $own
{
public:
	::hx::Val __Field(const ::String &inName, ::hx::PropertyAccess inCallProp)
	{
		::hx::Val found = $own::__Field(inName, inCallProp);
		if (::Dynamic(found).mPtr) return found;
		return $shown::get(this, inName, inCallProp == ::hx::paccAlways);
	}
	::hx::Val __SetField(const ::String &inName, const ::hx::Val &inValue, ::hx::PropertyAccess inCallProp)
	{
		if ($shown::has(this, inName)) return $shown::set(this, inName, ::Dynamic(inValue), inCallProp == ::hx::paccAlways);
		return $own::__SetField(inName, inValue, inCallProp);
	}
	::hx::Class __GetClass() const
	{
		return $lending::told($own::__GetClass(), (::hx::Object *)this);
	}
};
'}], pos);
		var made:String = 'new ${cls.name}_shown()';
		return [{
			pos: pos,
			access: [AStatic, APublic],
			meta: [{name: ':keep', pos: pos}],
			name: 'blank',
			kind: FFun({
				args: [],
				expr: macro {
					if (hxscript.runtime.Shown == null || hxscript.types.Lending == null)
						return null;
					return untyped __cpp__($v{'::Dynamic($made)'});
				},
				ret: macro :Dynamic
			})
		}];
	}
	#end

	/**
	 * Collects every generated bridge class at compile time and emits runtime code that maps each
	 * native base class to the bridge that makes it scriptable. One the host wrote goes before one
	 * the setup made.
	 *
	 * @return An expression evaluating to a `Map` from native base class to its bridge class.
	 */
	public static macro function listScriptedClasses() {
		Context.onAfterTyping(function(types) {
			var self = TypeTools.getClass(Context.getType(_name));
			if (self.meta.has('typedScripted'))
				return;

			var map:Array<String> = [];

			for (type in types) {
				switch (type) {
					case TClassDecl(r):
						var c = r.get();
						if (c.interfaces.length > 0 && c.interfaces[0].t.get().name == 'IScriptedInstance') {
							var p = c.pack.copy();
							p.push(c.name);
							map.push(p.join('.'));
						}
					default:
				}
			}

			self.meta.add('typedScripted', [macro $v{haxe.Serializer.run(map)}], self.pos);
		});

		return macro {
			var meta:Array<String> = cast haxe.Unserializer.run(haxe.rtti.Meta.getType($p{_name.split('.')})
				.typedScripted[0]);
			var map:Map<String, Dynamic> = [];

			for (cls in meta) {
				var scripted:Dynamic = std.Type.resolveClass(cls);
				var base:String = scripted.getBaseClass();
				if (!map.exists(base) || !StringTools.startsWith(cls, 'hxscript.wired.'))
					map.set(base, cast scripted);
			}

			cast map;
		}
	}
}
