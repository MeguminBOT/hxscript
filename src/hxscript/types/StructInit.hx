package hxscript.types;

import hxscript.runtime.Interp;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr;

/** Classes marked `@:structInit`: what is written as a structure where such a class is wanted makes an object of it. */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.runtime.Interp)
class StructInit {
	/** Whether some class of a script is marked so. */
	public static var any(default, null):Bool = false;

	/** Notes a class that is declared. */
	public static function note(decl:ClassDecl):Void {
		if (!any && isMarked(decl)) {
			any = true;
			Shapes.expect();
		}
	}

	/** @return Whether a class is marked so. */
	public static inline function isOn(type:ScriptedClass):Bool {
		return any && isMarked(type.decl);
	}

	static function isMarked(decl:ClassDecl):Bool {
		if (decl.meta != null)
			for (entry in decl.meta)
				if (entry.name == ':structInit')
					return true;
		return false;
	}

	/**
	 * Gives such a class that has no constructor the one Haxe writes for it, which takes its variables and what the
	 * constructor above takes.
	 *
	 * @param type The class.
	 */
	public static function complete(type:ScriptedClass):Void {
		if (!isOn(type) || constructor(type) != null)
			return;

		var pos:Position = type.interp.position;
		if (type.module != null && type.module.decls != null)
			for (part in type.module.decls)
				if (part.d.match(DClass(_ == type.decl => true)))
					pos = part.pos;

		inline function mk(e:ExprDef):Expr
			return {e: e, pos: pos};

		var args:Array<Argument> = [];
		var body:Array<Expr> = [];
		for (field in type.decl.fields)
			switch (field.kind) {
				case KVar(v) if (!field.access.contains(AStatic) && v.set != 'never' && !(v.isFinal == true && v.expr != null)):
					var isOptional:Bool = v.expr != null || Lambda.exists(field.meta, entry -> entry.name == ':optional');
					args.push({name: field.name, t: v.type, opt: isOptional});
					var given:Expr = mk(EBinop('=', mk(EField(mk(EIdent('this')), field.name, false)), mk(EIdent(field.name))));
					body.push(v.expr == null ? given : mk(EIf(mk(EBinop('!=', mk(EIdent(field.name)), mk(EIdent('null')))), given)));
				case _:
			}

		if (type.extending != null) {
			var above:Null<ScriptedClass> = type.extending is ScriptedClass ? cast type.extending : null;
			if (above != null)
				complete(above);
			var taken:Array<Argument> = above == null ? [] : parameters(above) ?? [];
			body.unshift(mk(ECall(mk(EIdent('super')), [for (arg in taken) mk(EIdent(arg.name))])));
			for (arg in taken)
				args.push({name: arg.name, t: arg.t, opt: arg.opt == true || arg.value != null, rest: arg.rest});
		}

		type.decl.fields.push({
			name: 'new',
			meta: [],
			access: [APublic],
			kind: KFunction({args: args, expr: mk(EBlock(body)), ret: null})
		});
	}

	/** @return The constructor a class declares itself, or null. */
	static function constructor(type:ScriptedClass):Null<FunctionDecl> {
		for (field in type.decl.fields)
			if (field.name == 'new')
				switch (field.kind) {
					case KFunction(fn): return fn;
					case _:
				}
		return null;
	}

	/** @return What the constructor of a class takes, which may be that of one above it, or null when there is none. */
	public static function parameters(type:ScriptedClass):Null<Array<Argument>> {
		return constructor(holder(type))?.args;
	}

	/** @return The class that declares the constructor of a class, or the class itself when there is none. */
	public static function holder(type:ScriptedClass):ScriptedClass {
		var at:ScriptedClass = type;
		while (constructor(at) == null && at.extending is ScriptedClass)
			at = cast at.extending;
		return constructor(at) == null ? type : at;
	}

	/**
	 * @param t A type as written.
	 * @param reader The interpreter of the module it is written in.
	 * @return The class of a script it is, when that is marked so, or null.
	 */
	public static function wanted(t:Null<CType>, reader:Interp):Null<ScriptedClass> {
		if (!any)
			return null;

		return switch (t) {
			case CTPath(['Null'], [inner]) | CTOpt(inner) | CTParent(inner) | CTNamed(_, inner): wanted(inner, reader);
			case CTPath(['Dynamic'], _): null;
			case CTPath(path, _):
				var named:Dynamic = reader.typeNamed(path.join('.'));
				if (named is ScriptedTypedef)
					named = (cast named : ScriptedTypedef).alias;
				named is ScriptedClass && isOn(cast named) ? cast named : null;
			case _: null;
		}
	}

	/**
	 * Makes an object of a structure that was read before it was known what is wanted.
	 *
	 * @param v What was read.
	 * @param t The type that is wanted.
	 * @param reader The interpreter of the module the type is written in.
	 * @return An object, when it is a structure and the type a class marked so, or the value.
	 */
	public static function taken(v:Dynamic, t:Null<CType>, reader:Interp):Dynamic {
		var of:Null<ScriptedClass> = t == null || !AbstractTools.isStructure(v) ? null : wanted(t, reader);
		return of == null ? v : made(of, v, reader);
	}

	/**
	 * @param of The class.
	 * @param held A structure.
	 * @param reader The interpreter that needs the object.
	 * @return An object of the class, made of what the structure holds.
	 */
	public static function made(of:ScriptedClass, held:Dynamic, reader:Interp):Dynamic {
		if (!of.initialized)
			reader.ready(of);

		var params:Array<Argument> = parameters(of) ?? [];
		var names:Array<String> = Reflect.fields(held);
		var args:Array<Dynamic> = [for (_ in params) null];
		for (i => at in places(of, params, names))
			args[at] = Reflect.field(held, names[i]);
		return reader.construct(of, args);
	}

	/**
	 * @param type The class.
	 * @param params What its constructor takes.
	 * @param names The fields that are written.
	 * @return Which argument each of the fields is.
	 * @throws String When one is none, or one that is needed is missing.
	 */
	public static function places(type:ScriptedClass, params:Array<Argument>, names:Array<String>):Array<Int> {
		var places:Array<Int> = [];
		for (name in names) {
			var at:Int = params.length;
			while (--at >= 0)
				if (params[at].name == name)
					break;
			if (at < 0)
				throw '${type.path} has no field $name to start with';
			places.push(at);
		}

		for (i => param in params)
			if (param.opt != true && param.value == null && param.rest != true && !places.contains(i))
				throw 'Object requires field ${param.name}';
		return places;
	}
}
