package hxscript.macro;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Type;
#end

/** Writes abstracts down in a form scripts can use, see `AbstractWriter`: those of the standard library and those a host lends. */
class Library {
	/** What the class with the host's functions is called inside a declaration. */
	public static inline var HOST:String = '__host';

	/** The package of what is made for an abstract a host lends. */
	public static inline var LENT:String = 'hxscript.lib.host';

	/** @return The class that holds the declaration of an abstract a host lends. */
	public static function lender(path:String):String {
		return LENT + '.Lent_' + StringTools.replace(path, '.', '_');
	}

	/**
	 * @param paths The abstracts, by path. One the Haxe in use does not have is left out.
	 * @param others Those whose declarations are written by hand, which the ones written here may name.
	 * @return A list with the declaration of each, as a script reads it, its path and the class with the host's functions.
	 */
	public static macro function declare(paths:Array<String>, others:Array<String>):Expr {
		var entries:Array<Expr> = [];

		for (path in others)
			abstractAt(path);

		for (path in paths) {
			var found:Null<AbstractType> = abstractAt(path);
			if (found != null)
				entries = entries.concat(written(found, false, part -> ['hxscript', 'lib', 'stdlib', 'host', 'Host' + [for (name in part.split('.')) name.charAt(0).toUpperCase() + name.substr(1)].join('')]));
		}

		return macro $a{entries};
	}

	/**
	 * @param module The module of an abstract of the host.
	 * @param name Its name.
	 * @return What `declare` answers, for that one.
	 */
	public static macro function lend(module:String, name:String):Expr {
		for (type in Context.getModule(module))
			switch (type) {
				case TAbstract(_.get() => found, _) if (found.name == name && found.impl != null):
					return macro $a{written(found, true, part -> LENT.split('.').concat(['Host_' + StringTools.replace(part, '.', '_')]))};
				case _:
			}

		return macro [];
	}

	#if macro
	/**
	 * Writes an abstract down, together with the private ones of the same module its properties are of.
	 *
	 * @param type The abstract.
	 * @param isOpen Whether scripts reach what is not public too.
	 * @param host Gives the path of the class with the host's functions for a path.
	 */
	static function written(type:AbstractType, isOpen:Bool, host:String->Array<String>):Array<Expr> {
		var parts:Array<{type:AbstractType, path:String, sample:Null<Expr>}> = partsOf(type);
		var names:Array<String> = [for (part in parts) part.path];

		return [
			for (part in parts.concat([{type: type, path: AbstractWriter.pathOf(type), sample: null}]))
				new AbstractWriter(part.type, isOpen, names, part.sample).define(host(part.path))
		];
	}

	/** @return The private abstracts of the same module its properties are of, each with an expression that is of one. */
	static function partsOf(type:AbstractType):Array<{type:AbstractType, path:String, sample:Null<Expr>}> {
		var module:Array<String> = type.module.split('.');
		var owner:ComplexType = TPath({
			pack: module.slice(0, -1),
			name: module[module.length - 1],
			sub: module[module.length - 1] == type.name ? null : type.name,
			params: [for (param in type.params) TPType(macro :Dynamic)]
		});

		return [
			for (field in type.impl.get().statics.get())
				switch (field) {
					case {kind: FVar(AccCall, _), type: TAbstract(_.get() => of, _)} if (of.isPrivate && of.impl != null && of.module == type.module):
						{type: of, path: AbstractWriter.pathOf(of), sample: {expr: EField(macro (null : $owner), field.name), pos: Context.currentPos()}};
					case _: continue;
				}
		];
	}

	static function abstractAt(path:String):Null<AbstractType> {
		return try {
			switch (Context.getType(path)) {
				case TAbstract(r, _) if (r.get().impl != null): r.get();
				case _: null;
			}
		} catch (e:Dynamic) {
			null;
		}
	}
	#end
}
