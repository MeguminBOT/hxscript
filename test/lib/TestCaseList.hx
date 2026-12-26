import haxe.macro.Context;
import haxe.macro.Expr;

using StringTools;

/** Puts this program's part of `test/known-failing.txt` into it, since not every target can read a file. */
class TestCaseList {
	/** @return The reason for each check known to fail, by its name. */
	public static macro function read():Expr {
		var file:String = haxe.io.Path.directory(Context.resolvePath('TestCase.hx')) + '/../known-failing.txt';
		var column:String = 'suite-' + (Context.definedValue('hxs_suite') ?? Context.definedValue('target.name'));
		var entries:Array<Expr> = [];

		Context.registerModuleDependency('TestCase', file);

		for (fields in Listing.read(file))
			if (fields[0].split(',').contains(column))
				entries.push(macro $v{fields[1]} => $v{fields[2]});

		return entries.length == 0 ? macro new Map<String, String>() : macro $a{entries};
	}
}
