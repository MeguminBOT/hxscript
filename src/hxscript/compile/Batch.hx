package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.syntax.Expr;
import hxscript.types.IScriptedType;

/** One module of a batch: what a compiler reads of it, or why it is left to the interpreter. */
typedef Ready = {
	/** Its declarations, or null when it is left out. */
	var decls:Null<Array<ModuleDecl>>;

	/** Why it is left out, or null. */
	var reason:Null<Unsupported>;
}

/** What a host has told the compiler about names its scripts write, besides what their interpreters know. */
typedef Offered = {
	/** Names that stand for a static of the host, each written `name=owner.path::field`. */
	var statics:Array<String>;

	/** Names that get their value later, each written `name` or `name:Type`. */
	var names:Array<String>;

	/** Whether a name that holds a value may be asked for while the script runs. Where it may not, its module is left out. */
	var isAsked:Bool;

	/** Whether the host loads the bytecode by itself, which then has to give the statics their first values itself. */
	var ?isApart:Bool;
}

/**
 * Makes modules ready for a compiler together, as what one of them does with a list decides how another one may read it.
 * The abstracts of the standard library that they use come along as modules of their own.
 */
class Batch {
	/** How often everything is done again before giving up on what the modules hold. */
	static inline var ROUNDS:Int = 16;

	/** What was made of each module, in the order given. */
	public var ready(default, null):Array<Ready> = [];

	/** What was made of the abstracts of the standard library, by path. */
	public var library(default, null):Map<String, Ready> = [];

	/** What the modules declare. */
	var world:World;

	/**
	 * @param modules The modules, which have started. Null stands for one that is left out in any case.
	 * @param offered What the host has told about names.
	 */
	public function new(modules:Array<Null<Module>>, ?offered:Offered) {
		world = new World(offered);
		for (module in modules)
			if (module != null)
				world.gather(module);

		for (_ in 0...ROUNDS) {
			world.start();
			ready = [for (module in modules) module == null ? {decls: null, reason: null} : lowered(module)];
			library = [];
			addLibrary();
			if (!world.isOutdated) {
				world.tell();
				return;
			}
		}

		for (i => module in modules)
			if (module != null)
				ready[i] = {decls: null, reason: new Unsupported('what its variables hold does not settle')};
	}

	/** Makes the abstracts of the standard library ready that are used, by one of themselves too. */
	function addLibrary():Void {
		var isOver:Bool = false;
		while (!isOver) {
			isOver = true;
			for (path => type in world.library)
				if (!library.exists(path)) {
					library.set(path, lowered(type.module));
					isOver = false;
				}
		}
	}

	/** Whatever else goes wrong with a module leaves it to the interpreter as well. */
	function lowered(module:Module):Ready {
		Types.restart();
		try {
			return {decls: Lower.run(world, module), reason: null};
		} catch (e:Unsupported) {
			return {decls: null, reason: e};
		} catch (e:haxe.Exception) {
			return {decls: null, reason: new Unsupported('the compiler failed on it: ' + e.message)};
		}
	}
}
#end
