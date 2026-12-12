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

		cls.meta.add(':access', [macro hxscript.Module], pos);
		cls.meta.add(':access', [macro hxscript.runtime.Interp], pos);
		cls.meta.add(':access', [macro hxscript.types.ScriptedClass], pos);

		var knownFields:Array<String> = [];
		var inlinedFields:Array<String> = [];
		var omittedFields:Array<String> = [];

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
		 * Whether a type is a class, interface, enum, structure or function: nullable without boxing,
		 * so an argument of it keeps its type with a default value. Untyped, the argument is Dynamic in
		 * the rebuilt body, where `for (k in map.keys())` on an `IMap` does not compile.
		 *
		 * `String` is left to the rule that already keeps it for a literal default: typed here, every
		 * bridge whose constructor has a `String` argument with another default (`EOFError`, `NetStream`,
		 * `TouchEvent`) would take it as a string where it builds today taking a `Dynamic`.
		 *
		 * @param t The argument's type.
		 * @return False for an abstract (`Int`, `Float`, `Bool`, `Null<Float>`...), `String` and `Dynamic`.
		 */
		function isReference(t:Type):Bool {
			if (t == null)
				return false;

			return switch (t) {
				case TInst(_.get() => {pack: [], name: 'String'}, _):
					false;
				case TLazy(f):
					isReference(f());
				case TType(_, _):
					isReference(t.follow());
				case TAbstract(a, params) if (a.get().name == 'Null' && params.length == 1):
					isReference(params[0]);
				case TInst(_, _) | TEnum(_, _) | TAnonymous(_) | TFun(_, _):
					true;
				default:
					false;
			}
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

		/** `haxe.Rest<T>` is varargs: it cannot be forwarded as a single super argument. */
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
								case KTypeParameter(t):
									generics.set(classParam.name, toCT(t[0].follow()));
									continue;
							}
					}
					generics.set(classParam.name, toCT(t.follow()));
				}
			}

			if (!hasConstructor && (type.constructor != null || type.superClass != null)) {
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
				 * Re-emits a typed expression as untyped syntax, requalifying every type it names so the
				 * result compiles in the generated bridge rather than in its original module.
				 *
				 * @param e The typed expression.
				 * @return The re-emittable expression.
				 */
				function mapTyped(e:TypedExpr):Expr {
					return switch (e.expr) {
						case TNew(c, tp, params):
							var c = c.get();

							var parts:Array<String> = c.module.split('.');
							var moduleName:String = parts.pop();
							var n:String = c.name;
							if (n.endsWith('_Impl_'))
								n = moduleName;

							{
								pos: pos,
								expr: ENew({
									pack: parts,
									name: moduleName,
									sub: (moduleName == n ? null : n),
									params: [for (p in tp) TPType(toCT(p))]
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
								{
									pos: x.pos,
									expr: ENew({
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
									}, [for (p in params) fix(p)])
								};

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
							case ECall({expr: EConst(CIdent(name))}, params) if (name.startsWith('$')):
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
						return null;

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

								var value:Expr = mapTyped(e);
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
							 * The bridge gets a real constructor calling a real `super`, and the instance
							 * is allocated through it rather than emptily. What that costs is that the
							 * base's arguments must be known before the instance exists, which is why
							 * `ScriptedClass` evaluates the script's `super(...)` arguments first and
							 * runs the rest of its constructor after.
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

					function mapSuper(e:Expr) {
						return switch (e.expr) {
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

								/**
								 * A string literal whose argument is `String` is reprinted as the source declared
								 * it (`options:String = ""`). A string constant of any other type, and every
								 * other default, stays `cast <expr>` with no type: writing `Null<Float>`
								 * makes hxcpp compile the argument as `Dynamic`.
								 */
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
									var defaultValue:Expr = defaults[i];
									var typed:Null<ComplexType> = defaultValue == null || isReference(arg.t) ? toCT(arg.t) : null;

									if (defaultValue != null)
										switch (defaultValue.expr) {
											case EConst(CString(_)):
												typed = macro :String;
											default:
										}

									{
										name: shadowed.exists(arg.name) ? shadowed.get(arg.name) : arg.name,
										value: defaultValue == null ? null : unshadow(defaultValue),
										opt: (defaultValue == null ? arg.opt : null),
										type: typed
									}
								}
							],
							expr: constrExpr,
							ret: toCT(ret)
						})
					};
				}

				switch (mapConstructor(type, types).expr) {
					default:
					case EFunction(_, fun):
						hasConstructor = true;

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

					fields.push({
						pos: pos,
						access: [APublic],
						name: 'new',
						kind: FFun({
							args: [for (arg in direct) {name: arg.name, opt: arg.opt, type: toCT(arg.t)}],
							expr: {
								pos: pos,
								expr: ECall({pos: pos, expr: EConst(CIdent('super'))},
									[for (arg in direct) macro $i{arg.name}])
							},
							ret: macro :Void
						})
					});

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

						if (omittedFields.contains(field.name))
							continue;

						if (field.meta.has(':generic')) {
							omittedFields.push(field.name);
							continue;
						}

						if (kind.match(MethDynamic)) {
							omittedFields.push(field.name);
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

						if (field.name == 'toString') {
							hasToString = true;
						} else {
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
							if (args == null || args.exists(function(a) return isRest(a.t))) {
								if (args != null) {
									omittedFields.push(field.name);
									if (traceBuild)
										Context.info('Skipping ${field.name} of ${cls.name}: signature uses haxe.Rest',
											pos);
								}
								continue;
							}

							var argsArray:Array<Expr> = new Array<Expr>();
							for (arg in args)
								argsArray.push(macro cast $i{arg.name});

							var superArgs:Array<Expr> = [for (arg in args) macro $i{arg.name}];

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
							expr = macro {
								var __name:String = $v{f};
								if (__interp != null && __func != __name && __interp.locals.exists(__name)) {
									var __previous:String = __func;
									__func = __name;
									var __result:Dynamic;
									if (__safe) {
										__interp.inTry = true;
										try {
											__result = std.Reflect.callMethod($receiver, __interp.getLocal(__name),
												$a{argsArray});
										} catch (__e:Dynamic) {
											__base.threw(__e, __name);
											__base.onInstanceError(__e, __name, this);
											__result = null;
										}
									} else {
										__result = std.Reflect.callMethod($receiver, __interp.getLocal(__name),
											$a{argsArray});
									}
									__func = __previous;
									${isVoid?macro return:macro return cast __result}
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

								var defaults:Array<Expr> = [];
								switch (field.expr().expr) {
									default:
									case TFunction(fun):
										for (arg in fun.args) {
											if (arg.value == null) {
												defaults.push(null);
												continue;
											}

											/** Same rule as a rebuilt constructor: only a real `String` keeps its type. */
											switch (arg.value.expr) {
												case TConst(TString(s)) if (isStdString(arg.v.t)):
													defaults.push(macro $v{s});
												default:
													var expr = Context.getTypedExpr(arg.value);
													defaults.push(macro cast $expr);
											}
										}
								}
								var args = [
									for (i => arg in args) {
										var defaultValue:Expr = defaults[i];
										var typed:Null<ComplexType> = defaultValue == null ? mapGeneric(toCT(arg.t)) : null;

										if (defaultValue != null)
											switch (defaultValue.expr) {
												case EConst(CString(_)):
													typed = macro :String;
												default:
											}

										{
											name: arg.name,
											value: defaultValue,
											type: typed,
											opt: (defaultValue == null ? arg.opt : null)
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
				setFields(type.superClass.t.get(), type.superClass.params);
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
						if (__interp.locals.exists('toString'))
							return __interp.locals.get('toString').r();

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
					expr: macro throw '${__base.path} does not have a constructor',
					ret: macro :Void
				})
			});
		}

		var newExpr = macro {
			__vars = new Map();
			__func = '';

			__base = base;
			__safe = base.safe;
			__interp = std.Type.createInstance(hxscript.Config.interpClass, [base.interp.environment, this]);
			__interp.ownerClass = base;
			__interp.pushStack(hxscript.runtime.ScriptStack.StackItem.SModule(base.module?.path ?? base.name));

			__interp.setDefaults(true, false);
			__interp.variables.set('this', this);
			__interp.variables.set('interp', __interp);

			for (u in base.interp.usings)
				__interp.usings.push(u);
			__interp.imports.fallback = base.interp.imports;

			/**
			 * Stood on rather than copied. Copying the class's table into every instance made a host's
			 * script API cost something per object spawned: 5.7us to construct at eight bound values
			 * and 12.9us at fifty-eight, growing with the API forever. A read falls through and a write
			 * does not, so an instance assigning to one of these still gets its own entry from that
			 * moment, which is what the copy gave it.
			 */
			__interp.variables.fallback = base.interp.variables;

			for (k => v in base.__vars)
				if (!__interp.locals.exists(k))
					__interp.locals.set(k, v);

			if (base.name != null && !__interp.variables.exists(base.name))
				__interp.variables.set(base.name, base);

			__fields = [];
			var constructor:Dynamic = null;

			/**
			 * The host base's fields bound by name, for every interpreter of this instance to hold. Null
			 * until there is one: most instances have no host base, and constructing one has been made
			 * cheap enough that an empty array each would show.
			 */
			var hostFields:Null<Array<String>> = null;

			/**
			 * The interpreter a class's own members are built and run on.
			 *
			 * A method resolves names in the module that declares it, as in Haxe. Built on the
			 * instance's interpreter, made for the most derived class, an ancestor's method from another
			 * module saw that class's imports, package and `using`s instead of its own: a name only its
			 * module imports threw `Unknown identifier`, and one the subclass's module imports from
			 * elsewhere ran that other class.
			 *
			 * So an ancestor from another module gets an interpreter of its own, standing on that class's
			 * names as the instance's stands on its class's. One from the same module has the same names
			 * and shares the instance's, which costs nothing. The instance is still one object: its
			 * fields are slots every method captures, whichever interpreter runs it, and a host base's
			 * fields are bound into each interpreter.
			 *
			 * @param t The scripted class whose members are being bound.
			 * @return The interpreter for them.
			 */
			function scopeFor(t:hxscript.types.ScriptedClass):hxscript.runtime.Interp {
				if (t == base || t.module == base.module)
					return __interp;

				var scope:hxscript.runtime.Interp = std.Type.createInstance(hxscript.Config.interpClass,
					[t.interp.environment, this]);
				scope.ownerClass = t;
				scope.pushStack(hxscript.runtime.ScriptStack.StackItem.SModule(t.module?.path ?? t.name));
				scope.setDefaults(true, false);
				scope.variables.set('this', this);
				scope.variables.set('interp', scope);

				for (u in t.interp.usings)
					scope.usings.push(u);
				scope.imports.fallback = t.interp.imports;
				scope.variables.fallback = t.interp.variables;

				if (hostFields != null)
					for (field in hostFields)
						scope.variables.set(field, __interp.variables.get(field));
				if (t.name != null && !scope.variables.exists(t.name))
					scope.variables.set(t.name, t);
				return scope;
			}

			/**
			 * Binds a native superclass instance's fields as interpreter locals, so a scripted override
			 * reads and writes the real object rather than a shadow copy.
			 *
			 * @param i The native instance.
			 */
			function setInstanceFields(i:Dynamic) {
				var instanceFields:Array<String> = i.instanceFields;
				if (instanceFields == null)
					return;

				var superLocals:Map<String, hxscript.runtime.Variable> = __interp.duplicateLocals();

				for (field in instanceFields) {
					if (hxscript.macro.Scripted.ignoreFields.contains(field))
						continue;

					if (!__interp.variables.exists(field)) {
						__interp.variables.set(field, hxscript.runtime.Reference.RProperty(this, field));
						if (hostFields == null)
							hostFields = [];
						hostFields.push(field);
					}

					var f = std.Reflect.field(this, field);
					if (std.Reflect.isFunction(f))
						superLocals.set(field, {ref: f});
				}

				/** Kept in `__vars` too, since a compiled body asks from outside any frame of the interpreter's. */
				var __superRef:hxscript.runtime.Variable = {
					ref: hxscript.runtime.Reference.RSuper(superLocals, __constructSuper,
						std.Type.getSuperClass(std.Type.getClass(this)))
				};
				__interp.locals.set('super', __superRef);
				__vars.set('super', __superRef);
			}
			/**
			 * Binds a scripted class's own fields as interpreter locals.
			 *
			 * @param t The scripted class.
			 * @param isSuper Whether it is being bound as an ancestor rather than the instance itself.
			 */
			function setFields(t:hxscript.types.ScriptedClass, isSuper:Bool = false) {
				var scope:hxscript.runtime.Interp = scopeFor(t);

				/**
				 * What `super` means inside this class's own bodies, taken before the scope holds
				 * this class's methods. A compiled body has no closure carrying a lexical `super` and
				 * has to ask the instance, and asking without saying which class is asking finds the
				 * nearest answer and calls itself forever.
				 */
				if (__interp.locals.exists('super'))
					__vars.set('super@' + t.path, __interp.locals.get('super'));

				for (field in t.decl.fields) {
					var f:String = field.name;

					if (f == 'new' || field.access.contains(AStatic))
						continue;

					switch (field.kind) {
						case KFunction(fun):
							__interp.locals.set(f, {ref: null, access: field.access});

						case KVar(v):
							if (instanceFields.contains(f)) {
								std.Reflect.setField(this, f, scope.exprReturn(v.expr));
							} else {
								var l:hxscript.runtime.Variable = {
									ref: null,
									access: field.access,
									get: v.get,
									set: v.set
								};
								if (v.get != null)
									l.get = v.get;
								if (v.set != null)
									l.set = v.set;

								// A `null` accessor is checked against the interpreter making the access,
								// which is only tracked once one is noted. Statics and locals noted theirs;
								// an instance field did not, so its own class was refused it too.
								hxscript.runtime.Interp.noteAccessor(v.get);
								hxscript.runtime.Interp.noteAccessor(v.set);

								__interp.locals.set(f, l);
							}
					}
				}

				var superLocals:Map<String, hxscript.runtime.Variable> = __interp.duplicateLocals();
				for (loc => v in t.__vars)
					superLocals.set(loc, v);

				var instanceFields:Array<String> = t.extending?.instanceFields;
				if (instanceFields != null) {
					for (field in instanceFields) {
						if (hxscript.macro.Scripted.ignoreFields.contains(field))
							continue;

						if (!__interp.variables.exists(field)) {
							__interp.variables.set(field, hxscript.runtime.Reference.RProperty(this, field));
							if (hostFields == null)
								hostFields = [];
							hostFields.push(field);
						}
						if (scope != __interp && !scope.variables.exists(field))
							scope.variables.set(field, __interp.variables.get(field));

						var f = std.Reflect.field(this, field);
						if (std.Reflect.isFunction(f))
							superLocals.set(field, {ref: f});
					}
				}

				for (field in t.decl.fields) {
					var f:String = field.name;

					if (field.access.contains(AStatic))
						continue;
					if (f != 'new')
						__fields.push(f);

					switch (field.kind) {
						case KFunction(fun):
							if (f == 'new') {
								/**
								 * Without its `super(...)` when Haxe already ran the base's constructor,
								 * so the arguments it passes are evaluated once rather than twice. They
								 * were evaluated before the instance existed, to make it.
								 */
								var body:hxscript.syntax.Expr = std.Reflect.field(std.Type.getClass(this),
									'__nativeSuper') == true ? hxscript.types.ScriptedTools.withoutSuper(fun.expr) : fun.expr;

								constructor = scope.buildFunction(f, fun.args, body, fun.ret, superLocals, true);
								continue;
							}

							/** A backend that compiled this method hands back a closure bound to this instance. */
							var __compiled:Dynamic = t.boundMember(f, this);
							__interp.locals.get(f).r = __compiled != null ? __compiled : scope.buildFunction(f,
								fun.args, fun.expr, fun.ret, superLocals);

						case KVar(v):
							if (__interp.locals.exists(f)) {
								var __value:Dynamic = (v.expr == null) ? null : scope.exprReturn(v.expr, v.type);
								var __slot:hxscript.runtime.Variable = __interp.locals.get(f);
								var __bound:hxscript.runtime.Variable = scope.bindDeclared(__value, v.type);
								__slot.r = __bound.r;
								__slot.a = __bound.a;
								if (__bound.t != null)
									__slot.t = __bound.t;
							}
					}

					__vars.set(f, __interp.locals.get(f));
					superLocals.set(f, __interp.locals.get(f));
				}

				if (isSuper) {
					/**
					 * The base is named only when `__constructSuper` is what will run, since that is the
					 * one whose parameters belong to the host class rather than to a script.
					 */
					var __superRef:hxscript.runtime.Variable = {
						ref: hxscript.runtime.Reference.RSuper(superLocals, constructor ?? __constructSuper,
							constructor != null ? null : std.Type.getSuperClass(std.Type.getClass(this)))
					};
					__interp.locals.set('super', __superRef);
					__vars.set('super', __superRef);
				}
			}

			/**
			 * Walks the inheritance chain from the top down, binding each ancestor's fields so a subclass
			 * override shadows the ancestor's rather than the other way round.
			 *
			 * @param extending The class or instance being extended.
			 */
			function setSuperFields(extending:Dynamic) {
				if (extending is hxscript.types.ScriptedClass) {
					var extend:hxscript.types.ScriptedClass = cast extending;

					if (extend.extending != null)
						setSuperFields(extend.extending);

					setFields(extend, true);
				} else if (extending != null) {
					setInstanceFields(extending);
				}
			}

			setSuperFields(base.extending);
			setFields(base);

			/** Built before the constructor runs, so a compiled constructor body can reach a slot too. */
			if (hxscript.types.ScriptedTools.wantsSlots)
				__slots = hxscript.types.ScriptedTools.slotsFor(base, __vars);

			var entry:Dynamic = (constructor ?? __constructSuper);

			if (__safe) {
				try {
					std.Reflect.callMethod(this, entry, arguments);
				} catch (e:Dynamic) {
					base.threw(e, 'new');
					base.onInstanceError(e, 'new', this);
				}
			} else {
				std.Reflect.callMethod(this, entry, arguments);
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
						return (instanceFields.contains(field) || std.Reflect.hasField(this,
							field) || __vars.exists(field));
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
						if (hxscript.macro.Scripted.ignoreFields.contains(field))
							return null;
						if (instanceFields.contains(field) || std.Reflect.hasField(this, field)) {
							return std.Reflect.field(this, field);
						} else if (__vars.exists(field)) {
							return __vars.get(field).r;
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
						if (instanceFields.contains(field) || std.Reflect.hasField(this, field)) {
							std.Reflect.setField(this, field, value);
							return std.Reflect.field(this, field);
						} else if (__vars.exists(field)) {
							return __vars.get(field).r = value;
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
						if (hxscript.macro.Scripted.ignoreFields.contains(property))
							return null;
						if (instanceFields.contains(property) || std.Reflect.hasField(this, property)) {
							return std.Reflect.getProperty(this, property);
						} else if (__vars.exists(property)) {
							return __interp.getLocal(property, __vars);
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
						if (instanceFields.contains(property) || std.Reflect.hasField(this, property)) {
							std.Reflect.setProperty(this, property, value);
							return std.Reflect.field(this, property);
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
						A method is not a field. `Reflect.fields` answers with what an instance
						stores, and the slots carry a class's methods beside its variables, so
						listing every slot named methods that no other spelling of the same question
						has ever listed. A backend that replaces the class agrees with `Reflect`
						rather than with the slots, which is how this was found.
					**/
					expr: macro {
						var fields = [
							for (f in std.Reflect.fields(this))
								if (!hxscript.macro.Scripted.ignoreFields.contains(f)) f
						];
						for (f in __vars.keys()) {
							if (hxscript.macro.Scripted.ignoreFields.contains(f) || fields.contains(f))
								continue;
							if (__base != null && __base.declaresMethod(f))
								continue;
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

		return fields;
	}

	/**
	 * Collects every generated bridge class at compile time and emits runtime code that maps each
	 * native base class to the bridge that makes it scriptable.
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
				map.set(scripted.getBaseClass(), cast scripted);
			}

			cast map;
		}
	}
}
