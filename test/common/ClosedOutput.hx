import hxscript.Script;

/**
 * A script that fails in a program whose output is closed, as that of a game started without a console is.
 *
 * Nothing it prints can be seen, so its exit code says how it went, see `test/closed-output.sh`.
 */
class ClosedOutput {
	/** What it ends with when the error of the script was only that. */
	static inline final SURVIVED:Int = 42;

	static function main():Void {
		var fails:Script = new Script('trace("said"); nowhere();', 'closed');
		fails.start();

		var after:Dynamic = new Script('trace("said"); 40 + 2;', 'closed').start();
		Shell.exit(fails.failed && after == 42 ? SURVIVED : 3);
	}
}
