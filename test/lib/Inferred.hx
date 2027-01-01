#if macro
import haxe.macro.Context;
import haxe.macro.Type;
import haxe.macro.TypedExprTools;
import sys.FileSystem;
import sys.io.File;
#end

/**
 * Writes down of what type Haxe takes every variable, every argument and every member of the twins to be, for `Inference`
 * to hold the library against.
 *
 *     haxe test/lib/inferred.hxml
 *
 * One line each, tab separated: `V module class.field line name offset type` for a variable or an argument, `M module class
 * field type` for a member and `T path parameters type` for a typedef, whose type parameters are named with commas between them.
 */
class Inferred {
	/** Stands for the rest of a type that goes on without an end. */
	public static inline final MORE:String = '...';

	#if !macro
	/** Names every twin, so that Haxe types all of them. */
	static function main():Void {
		for (twin in Twins.all())
			for (test in twin.tests)
				if (test.run == null)
					Shell.line(test.name);
	}
	#else
	/** How far a type goes on that has itself in it. */
	static inline final DEPTH:Int = 8;

	/** Where the lines of each file begin. */
	static var starts:Map<String, Array<Int>> = [];

	static var out:StringBuf = new StringBuf();

	/** @param into The file to write. */
	public static function write(into:String):Void {
		Context.onAfterTyping(function(types:Array<ModuleType>):Void {
			for (type in types)
				switch (type) {
					case TClassDecl(_.get() => c) if (c.pack[0] == 'twins'):
						members(c);
					case TTypeDecl(_.get() => t):
						out.add('T\t${t.pack.concat([t.name]).join('.')}\t${[for (param in t.params) param.name].join(',')}\t${show(t.type)}\n');
					case _:
				}

			var folder:String = haxe.io.Path.directory(into);
			if (!FileSystem.exists(folder))
				FileSystem.createDirectory(folder);
			File.saveContent(into, out.toString());
		});
	}

	static function members(c:ClassType):Void {
		var fields:Array<ClassField> = c.fields.get().concat(c.statics.get());
		if (c.constructor != null)
			fields.push(c.constructor.get());

		for (field in fields) {
			out.add('M\t${c.module}\t${c.name}\t${field.name}\t${show(field.type)}\n');
			var e:Null<TypedExpr> = field.expr();
			if (e != null)
				variables(e, '${c.module}\t${c.name}.${field.name}');
		}
	}

	static function variables(e:TypedExpr, within:String):Void {
		switch (e.expr) {
			case TVar(v, _) | TFor(v, _, _):
				line(v, e, within);
			case TFunction(f):
				for (arg in f.args)
					line(arg.v, e, within);
			case _:
		}
		TypedExprTools.iter(e, part -> variables(part, within));
	}

	/** Haxe names what it makes itself with a character no name begins with. */
	static function line(v:TVar, by:TypedExpr, within:String):Void {
		if (v.name.charAt(0) == '`' || v.name == 'this')
			return;

		var at:{file:String, min:Int, max:Int} = Context.getPosInfos(by.pos);
		out.add('V\t$within\t${lineOf(at.file, at.min)}\t${v.name}\t${at.min}\t${show(v.t)}\n');
	}

	/** @return The number of the line an offset into a file is on. */
	static function lineOf(file:String, at:Int):Int {
		if (!starts.exists(file)) {
			var bytes:haxe.io.Bytes = File.getBytes(file);
			starts.set(file, [0].concat([for (i in 0...bytes.length) if (bytes.get(i) == '\n'.code) i + 1]));
		}

		var of:Array<Int> = starts.get(file);
		var low:Int = 0;
		var high:Int = of.length - 1;
		while (low < high) {
			var mid:Int = (low + high + 1) >> 1;
			if (of[mid] <= at)
				low = mid;
			else
				high = mid - 1;
		}
		return low + 1;
	}

	static function named(pack:Array<String>, name:String, params:Array<Type>, depth:Int):String {
		var path:String = pack.concat([name]).join('.');
		if (path == 'haxe.ds.Map')
			path = 'Map';
		return params.length == 0 ? path : path + '<' + [for (one in params) show(one, depth + 1)].join(', ') + '>';
	}

	/** @return A type as text, without typedefs. What Haxe has not found out is `<?>`, a type parameter has its name in the same brackets. */
	static function show(t:Type, depth:Int = 0):String {
		if (depth > DEPTH)
			return MORE;

		return switch (t) {
			case TMono(_.get() => null): '<?>';
			case TMono(_.get() => of): show(of, depth);
			case TLazy(f): show(f(), depth);
			case TEnum(_.get() => e, params): named(e.pack, e.name, params, depth);
			case TInst(_.get() => c, params): c.kind.match(KTypeParameter(_)) ? '<${c.name}>' : named(c.pack, c.name, params, depth);
			case TAbstract(_.get() => a, params): named(a.pack, a.name, params, depth);
			case TType(_, _): show(Context.follow(t, true), depth);
			case TFun(args, ret): '(' + [for (arg in args) (arg.opt ? '?' : '') + show(arg.t, depth + 1)].join(', ') + ')->' + show(ret, depth + 1);
			case TAnonymous(_.get() => a):
				var fields:Array<ClassField> = a.fields.copy();
				fields.sort((a, b) -> Reflect.compare(a.name, b.name));
				'{' + [for (field in fields) field.name + ':' + show(field.type, depth + 1)].join(', ') + '}';
			case TDynamic(null): 'Dynamic';
			case TDynamic(of): 'Dynamic<' + show(of, depth + 1) + '>';
		}
	}
	#end
}
