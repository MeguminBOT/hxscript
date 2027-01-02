package hxscript.types;

import hxscript.proxy.ReflectProxy;
import hxscript.proxy.TypeProxy;
import hxscript.runtime.Interp;
import hxscript.syntax.Expr;
import hxscript.Environment;
import hxscript.Module;

using StringTools;
using hxscript.types.TypeCollection;

/**
 * A script-declared `typedef`. An alias to a named type resolves to that type; a structural typedef
 * (anonymous structure or function) has no runtime class and erases to `Dynamic`.
 */
@:access(hxscript.runtime.Interp)
class ScriptedTypedef implements IScriptedType {
	/** The typedef's short name. */
	public var name:String;

	/** The module that declares this typedef. */
	public var module:Module;

	/** The typedef's package segments. */
	public var pack:Array<String>;

	/** The typedef's fully-qualified path. */
	public var path:String;

	/** The resolved aliased type, for a non-structural typedef. */
	public var alias:Dynamic;

	/** True for structural (anonymous-structure or function) typedefs, which have no runtime class;
		they are matched by shape (see `structFields`) rather than by identity. */
	public var structural:Bool = false;

	/**
	 * For an anonymous-structure typedef, the names of the fields it requires; null for a function
	 * typedef (which has no matchable shape). Used by `matchesStructure` for `is`/`cast`.
	 */
	public var structFields:Array<String> = null;

	/** The same fields with their annotations, so `matchesStructure` can check field types too. */
	public var structFieldTypes:Array<{name:String, t:CType, ?meta:Metadata}> = null;

	/** The type a typedef that is no structure stands for, as it is written. Null for a structure. */
	public var stands(default, null):Null<CType> = null;

	/** The interpreter that resolved this typedef, used to check field types against its imports. */
	public var checker(default, null):Interp = null;

	/** Whether any typedef brings functions along for its values with `@:using`. */
	public static var isBringing(default, null):Bool = false;

	/** The parsed typedef declaration. */
	var decl:TypeDecl;

	/** True if initialization failed. */
	public var failed:Bool = false;

	/** What initialization failed with, or null. */
	public var failure:Null<String> = null;

	/** True once initialized. */
	public var initialized:Bool = false;

	/** True while initializing (guards re-entrancy). */
	public var initializing:Bool = false;

	/**
	 * Creates the runtime typedef from its declaration.
	 *
	 * @param decl The parsed typedef declaration.
	 * @param module The declaring module, if any.
	 */
	public function new(decl:TypeDecl, ?module:Module) {
		this.name = decl.name;
		this.pack = TypeTools.packOf(module, decl.isPrivate);
		this.module = module;
		this.decl = decl;

		path = TypeTools.pathToString(name, pack);
		if (Lambda.exists(decl.meta, entry -> entry.name == ':using'))
			isBringing = true;
	}

	/** What `extensions` answered. */
	var bound:Null<Array<Dynamic>> = null;

	/** Whether `extensions` was asked before. */
	var isBound:Bool = false;

	/**
	 * @param env The world the typedef belongs to.
	 * @return The types `@:using` names on it, then those on the typedef it stands for, or null for none.
	 */
	public function extensions(?env:Environment):Null<Array<Dynamic>> {
		if (isBound)
			return bound;

		isBound = true;
		bound = ScriptedTools.boundTypes(decl.meta, module, env);
		switch (stands) {
			case CTPath(named, _):
				var further:Null<ScriptedTypedef> = checker.typedefNamed(named.join('.'));
				var brought:Null<Array<Dynamic>> = further == null || further == this ? null : further.extensions(env);
				if (brought != null)
					bound = bound == null ? brought : bound.concat(brought);
			case _:
		}
		return bound;
	}

	/**
	 * Resolves the alias: a named type becomes `alias`, a `Map<...>` is specialized to the right map
	 * implementation from its key type, and any other structural shape sets `structural`.
	 *
	 * @param env The world used to resolve the target, if any.
	 * @param baseInterp An interpreter whose imports help resolve the target.
	 * @param restore Unused; present for interface-uniform signatures.
	 * @throws String If the target type is unknown or an unsupported `Map` shape.
	 */
	public function init(?env:Environment, ?baseInterp:Interp, restore:Bool = true):Void {
		alias = null;
		structural = false;
		full = null;
		isHolding = null;

		switch (bare(decl.t)) {
			case hxscript.syntax.Expr.CType.CTPath(path, params):
				var fullPath:String = path.join('.');

				if (fullPath == 'Map') {
					if (params == null || params.length < 2)
						throw 'Not enough type parameters for Map';
					else if (params.length > 2)
						throw 'Too many type parameters for Map';

					switch (params[0]) {
						case CTAnon(_):
							alias = haxe.ds.ObjectMap;
						case CTPath(path, _):
							var fullPath:String = path.join('.');

							if (fullPath == 'String') {
								alias = haxe.ds.StringMap;
							} else if (fullPath == 'Int') {
								alias = haxe.ds.IntMap;
							} else {
								var type:TypeInfo = null;
								var r = (TypeTools.resolve(fullPath, env) ?? baseInterp.imports.kept(fullPath));
								if (r is Class) {
									type = TypeCollection.main.fromCompilePath(TypeProxy.getClassName(r))[0];
								} else if (r == null) {
									throw hxscript.error.Printer.errorToString(EUnknownType(fullPath));
								}

								if (type?.kind == 'class') {
									alias = haxe.ds.ObjectMap;
								}
							}
						default:
					}

					if (alias == null) {
						var p = new Printer();
						throw 'Map of type <${p.typeToString(params[0])}, ${p.typeToString(params[1])}> is not accepted';
					}
				} else {
					alias = baseInterp.typeNamed(fullPath) ?? baseInterp.resolve(fullPath);
					if (alias is ScriptedTypedef && (cast alias : ScriptedTypedef).alias != null)
						alias = (cast alias : ScriptedTypedef).alias;
				}

				if (alias == null)
					throw hxscript.error.Printer.errorToString(EUnknownType(fullPath));

				if (alias != this) {
					stands = decl.t;
					checker = baseInterp;
				}

			case CTAnon(_) | CTIntersect(_):
				structural = true;
				structFieldTypes = fieldsOf(decl.t, env, baseInterp);
				structFields = [for (f in structFieldTypes) f.name];
				checker = baseInterp;

			default:
				structural = true;
		}
	}

	/** @return A type without the `Null` and the parentheses around it. */
	static function bare(t:CType):CType {
		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner): bare(inner);
			case _: t;
		}
	}

	/**
	 * The fields a structure requires, those of the structures it extends included.
	 *
	 * @param t The structure as written.
	 * @param env The world its names are looked up in, if any.
	 * @param baseInterp The interpreter whose imports it sees.
	 * @return The fields. Those of a structure of the host are not known at runtime and left out.
	 */
	static function fieldsOf(t:CType, env:Environment,
			baseInterp:Interp):Array<{name:String, t:CType, ?meta:Metadata}> {
		return switch (t) {
			case CTAnon(fields): fields;
			case CTParent(inner): fieldsOf(inner, env, baseInterp);
			case CTIntersect(types):
				var all:Array<{name:String, t:CType, ?meta:Metadata}> = [];
				for (part in types)
					all = all.concat(fieldsOf(part, env, baseInterp));
				all;
			case CTPath(path, _):
				var named:String = path.join('.');
				var found:Dynamic = baseInterp?.imports.kept(named) ?? TypeTools.resolve(named, env);
				var other:ScriptedTypedef = (found is ScriptedTypedef) ? cast found : null;
				if (other != null && !other.initialized && other.module != null)
					other.module.startType(env, other);
				(other == null || other.structFieldTypes == null) ? [] : other.structFieldTypes;
			case _: [];
		}
	}

	/** What `holds` answered, once that is sure. */
	var isHolding:Null<Bool> = null;

	/** How many structures `holds` is looking through, one inside the other. */
	static var looking:Int = 0;

	/** @return Whether it is a structure with a field that is of an abstract, or holds values of one. */
	public function holds():Bool {
		if (isHolding != null)
			return isHolding;
		if (checker == null || structFieldTypes == null)
			return false;

		var reader:Interp = checker;
		isHolding = false;
		looking++;
		var found:Bool = Lambda.exists(structFieldTypes, field -> reader.isAbstractType(field.t) || reader.holdsAbstracts(field.t));
		looking--;
		isHolding = found || looking == 0 ? found : null;
		return found;
	}

	/** What it stands for with the full path of every type in it, once that was asked for. */
	var full:Null<CType> = null;

	/** Whether that is being worked out. */
	var isAsked:Bool = false;

	/**
	 * @param params What is given for its type parameters, or null.
	 * @return The type it stands for with the full path of every type in it, or null when nothing here tells.
	 */
	public function meaning(params:Null<Array<CType>>):Null<CType> {
		var reader:Null<Interp> = checker ?? module?.interp;
		if (reader == null || isAsked || alias == this)
			return null;

		if (full == null) {
			isAsked = true;
			full = structFieldTypes != null ? reader.absolute(CTAnon(structFieldTypes)) : reader.behind(decl.t) ?? reader.absolute(decl.t);
			if (full != null && !full.match(CTPath(['Null'], _)) && decl.t.match(CTPath(['Null'], _)))
				full = CTPath(['Null'], [full]);
			isAsked = false;
		}
		return params == null || decl.params == null ? full : TypeParams.filled(full, decl.params, params);
	}

	/**
	 * Whether a value satisfies this typedef's structure: it has every field the typedef requires, each one
	 * matching its annotation. Optional fields (`?x:Int` or `@:optional`) may be absent. Only meaningful for
	 * an anonymous-structure typedef (`structFields` non-null).
	 *
	 * @param value The value to test.
	 * @param looked The structures it is in, or null.
	 * @return True if `value` satisfies the structure.
	 */
	public function matchesStructure(value:Dynamic, ?looked:Looked):Bool {
		if (value == null || structFields == null)
			return false;

		if (!TypeTools.isPlain(value)) {
			for (f in structFieldTypes ?? [for (name in structFields) {name: name, t: null}])
				if (!ExprTools.isOptionalField(f) && !TypeTools.answers(value, f.name))
					return false;
			return true;
		}

		if (checker == null || structFieldTypes == null) {
			for (f in structFields)
				if (!ReflectProxy.hasField(value, f))
					return false;
			return true;
		}

		if (looked != null && !looked.enter(value, this))
			return true;
		for (f in structFieldTypes) {
			if (!TypeTools.answers(value, f.name)) {
				if (ExprTools.isOptionalField(f))
					continue;
				return false;
			}
			var held:Dynamic = ReflectProxy.field(value, f.name);
			if (looked == null && Interp.isHolding(held))
				looked = new Looked(value, this);
			if (!checker.matchesType(held, f.t, looked) && (looked?.isReading != true || !checker.isReadAs(held, f.t)))
				return false;
		}
		looked?.leave();
		return true;
	}

	/** No-op: a typedef has no state to snapshot. */
	public function snapshot():Void {}
}
