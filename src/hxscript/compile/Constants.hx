package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;

/**
 * Makes classes of enum abstracts, with their constants and functions as statics. That is what the emitters know them as
 * in a module that comes without its names.
 */
class Constants {
	/**
	 * @param decls The declarations of a module.
	 * @return Them with a class in place of every enum abstract.
	 */
	public static function asClasses(decls:Array<ModuleDecl>):Array<ModuleDecl> {
		return [
			for (decl in decls)
				switch (decl.d) {
					case DAbstract(a) if (a.isEnum == true): {d: DClass(asClass(a)), pos: decl.pos};
					case _: decl;
				}
		];
	}

	static function asClass(a:AbstractDecl):ClassDecl {
		var next:Int = 0;
		var isCounted:Bool = a.underlying.match(CTPath(['Int'], _));

		return {
			name: a.name,
			meta: a.meta,
			params: a.params,
			extend: null,
			implement: [],
			fields: [
				for (f in a.fields)
					switch (f.kind) {
						case _ if (f.access.contains(AStatic)): f;
						case KFunction(fn) if (f.name != 'new'):
							{
								name: f.name,
								meta: f.meta,
								kind: KFunction({args: [({name: 'this', t: a.underlying} : Argument)].concat(fn.args), expr: fn.expr, ret: fn.ret, params: fn.params}),
								access: f.access.concat([AStatic])
							};
						case KVar(v) if (v.get == null && v.set == null):
							var value:Expr = v.expr ?? {e: EConst(isCounted ? CInt(next) : CString(f.name)), pos: {origin: a.name, line: 0}};
							switch (ExprTools.expr(value)) {
								case EConst(CInt(n)): next = n + 1;
								case _:
							}
							{
								name: f.name,
								meta: f.meta,
								kind: KVar({get: null, set: null, expr: value, type: v.type, isFinal: v.isFinal}),
								access: f.access.concat([AStatic, AInline])
							};
						case _: {name: f.name, meta: f.meta, kind: f.kind, access: f.access.concat([AStatic])};
					}
			],
			isPrivate: a.isPrivate,
			isExtern: false
		};
	}
}
#end
