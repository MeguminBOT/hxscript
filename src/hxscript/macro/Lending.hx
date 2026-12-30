package hxscript.macro;

#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.ExprTools;

/**
 * Has `Type` and `Std` know the classes of interpreted scripts on HashLink, where a class cannot answer for itself. On hxcpp one
 * can, see `types.Lending`.
 */
class Lending {
	/** The functions that are asked about a class. */
	static final ASKED:Array<String> = ['getSuperClass', 'createInstance', 'createEmptyInstance', 'getInstanceFields', 'getClassFields'];

	/** Marks the two to be built, before they are typed. */
	public static function start():Void {
		if (Context.defined('hl'))
			for (name in ['Type', 'Std'])
				Compiler.addMetadata('@:build(hxscript.macro.Lending.build())', name);
	}

	/** Puts the question whether a class stands for one of a script beside what they do. */
	public static function build():Array<Field> {
		var fields:Array<Field> = Context.getBuildFields();
		for (field in fields)
			switch (field.kind) {
				case FFun(f) if (field.name == 'getClass'):
					f.expr = telling(f.expr, macro $i{f.args[0].name});
				case FFun(f) if (field.name == 'isOfType'):
					f.expr = asking(f.expr);
				case FFun(f) if (ASKED.contains(field.name)):
					var type:Expr = macro $i{f.args[0].name};
					var name:String = field.name;
					var rest:Array<Expr> = [for (arg in f.args.slice(1)) macro $i{arg.name}];
					var body:Expr = f.expr;
					f.expr = macro {
						if (Std.isOfType($type, hxscript.types.LentClass))
							return cast(cast $type : hxscript.types.LentClass).$name($a{rest});
						$body;
					};
				case _:
			}
		return fields;
	}

	/** @return The same with a no of a type that is not simply a class asked again. */
	static function asking(e:Expr):Expr {
		return switch (e) {
			case macro $type.check($v): macro @:pos(e.pos) (@:pos(e.pos) $type.check($v) || $type.__implementedBy__ != null && hxscript.types.LentClass.isOf($type, $v));
			case _: ExprTools.map(e, asking);
		}
	}

	/** @return The same with every class that is given back handed through `LentClass.told`. */
	static function telling(e:Expr, o:Expr):Expr {
		return switch (e.expr) {
			case EReturn(found) if (found != null): macro @:pos(e.pos) return cast hxscript.types.LentClass.told($found, $o);
			case _: ExprTools.map(e, inner -> telling(inner, o));
		}
	}
}
#end
