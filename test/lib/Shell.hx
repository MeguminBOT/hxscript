/**
 * Output, arguments, environment and exit code, on whichever target a test runs on.
 *
 * js has no `Sys`, and `trace` writes a source position in front of every line, which a program reading
 * the output would have to take off again.
 */
class Shell {
	/**
	 * Writes one line and flushes it, so that what a dying process printed last is not lost.
	 *
	 * @param text The line.
	 */
	public static function line(text:String):Void {
		#if sys
		Sys.println(text);
		Sys.stdout().flush();
		#elseif js
		js.Syntax.code("require('fs').writeSync(1, {0})", text + '\n');
		#end
	}

	/**
	 * @param text A text.
	 * @return It on one line without tabs, so that a row it is a cell of stays a row.
	 */
	public static function flat(text:String):String {
		return StringTools.replace(StringTools.replace(StringTools.replace(text, '\r', '\\r'), '\n', '\\n'), '\t', '\\t');
	}

	/** @return The arguments the program was started with. */
	public static function args():Array<String> {
		#if sys
		return Sys.args();
		#elseif js
		return js.Syntax.code('process.argv.slice(2)');
		#end
	}

	/**
	 * @param name An environment variable.
	 * @return What it holds, or null when it is not set.
	 */
	public static function env(name:String):Null<String> {
		#if sys
		return Sys.getEnv(name);
		#elseif js
		var held:Null<String> = js.Syntax.code('process.env[{0}]', name);
		return held == null ? null : held;
		#end
	}

	/**
	 * @param path A file.
	 * @return The text in it.
	 */
	public static function read(path:String):String {
		#if sys
		return sys.io.File.getContent(path);
		#elseif js
		return js.Syntax.code("require('fs').readFileSync({0}, 'utf8')", path);
		#end
	}

	/**
	 * Ends the program.
	 *
	 * js only notes the code, so that output still on its way is written before node ends by itself.
	 *
	 * @param code The exit code.
	 */
	public static function exit(code:Int):Void {
		#if sys
		Sys.exit(code);
		#elseif js
		js.Syntax.code('process.exitCode = {0}', code);
		#end
	}
}
