package hxscript.macro;

#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;
import haxe.macro.Expr;

/**
 * Makes the natives of HashLink functions of the class they are declared in.
 *
 * A class carries no native at runtime, which leaves a script without `Sys.time` and its like.
 */
class Natives {
	/** What the name of a native begins with once a function has taken its place. */
	static inline final BEHIND:String = 'hxscript_native_';

	/**
	 * Asks for it where a type is built.
	 *
	 * @param path The type.
	 */
	public static function reveal(path:String):Void {
		if (Context.defined('hl'))
			Compiler.addGlobalMetadata(path, '@:build(hxscript.macro.Natives.build())', false, true, false);
	}

	/** @return The fields of the class that is built with a function in the place of each public static native, or null for no such native. */
	public static function build():Null<Array<Field>> {
		var fields:Array<Field> = Context.getBuildFields();
		var behind:Array<Field> = [];

		for (field in fields) {
			var native:Null<MetadataEntry> = Lambda.find(field.meta ?? [], entry -> entry.name == ':hlNative');
			var access:Array<Access> = field.access ?? [];
			if (native == null || !access.contains(APublic) || !access.contains(AStatic))
				continue;

			switch [field.kind, native.params ?? []] {
				case [FFun(made), [_.expr => EConst(CString(library)), _.expr => EConst(CString(name))]] if (made.ret != null):
					behind.push(moved(field, made, library, name));
					field.meta.remove(native);
					field.access = access.contains(AInline) ? access : access.concat([AInline]);
					field.kind = FFun(calling(made, BEHIND + field.name, field.pos));
				case _:
			}
		}

		return behind.length == 0 ? null : fields.concat(behind);
	}

	/** @return The native itself, under a name of its own. */
	static function moved(field:Field, made:Function, library:String, name:String):Field {
		return {
			name: BEHIND + field.name,
			access: [APrivate, AStatic],
			meta: [
				{name: ':hlNative', params: [macro $v{library}, macro $v{name}], pos: field.pos},
				{name: ':noCompletion', pos: field.pos}
			],
			kind: FFun({args: [for (arg in made.args) {name: arg.name, type: arg.type, opt: arg.opt, value: arg.value}], ret: made.ret, expr: made.expr, params: made.params}),
			pos: field.pos
		};
	}

	/** @return A function that takes the same as another and hands it to the one of a name. */
	static function calling(made:Function, name:String, pos:Position):Function {
		var given:Array<Expr> = [for (arg in made.args) macro @:pos(pos) $i{arg.name}];
		var call:Expr = macro @:pos(pos) $i{name}($a{given});
		return {
			args: made.args,
			params: made.params,
			ret: made.ret,
			expr: made.ret.match(TPath({pack: [], name: 'Void'})) ? call : macro @:pos(pos) return $call
		};
	}
}
#end
