import hxscript.Environment;
import hxscript.Module;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.types.ScriptedClass;

/**
 * Asks the questions of the conformance list, or with `TRY=<file>` runs worlds written in a file: modules between lines
 * of `----`, worlds between lines of `====`, `static function answer()` is asked. `MODE` is `interp`, `nojit` or `jit`,
 * and a module with `// interpreted` in it is not compiled.
 */
class TryHost {
	static function main():Void {
		if (Sys.getEnv('TRY') == null) {
			ConformanceProbe.main();
			return;
		}

		var mode:String = Sys.getEnv('MODE') ?? 'jit';
		#if hxscript_cppia
		Compiler.jit = mode == 'jit';
		#end

		var source:String = StringTools.replace(sys.io.File.getContent(Sys.getEnv('TRY')), '\r\n', '\n');
		var number:Int = 0;
		Fresh.start();
		for (part in source.split('\n====\n')) {
			if (Sys.getEnv('AFTER') == null)
				Fresh.start(Sys.getEnv('WITH')?.split(','));
			run(part, mode, number++);
		}
	}

	static function run(part:String, mode:String, number:Int):Void {
		Emitted.scope = 'world' + number;
		Compiler.reset();
		Fixtures.reset();

		var env:Environment = new Environment();
		env.variables.set('hostBound', 'bound');
		var entry:Null<String> = null;
		var offered:Array<Module> = [];

		for (code in part.split('\n----\n')) {
			var pack:EReg = ~/package\s+([a-zA-Z0-9_.]*)\s*;/;
			var path:Array<String> = pack.match(code) && pack.matched(1) != '' ? pack.matched(1).split('.') : [];
			path.unshift('w' + number);
			code = pack.match(code) ? pack.replace(code, 'package ' + path.join('.') + ';') : 'package ' + path.join('.') + ';' + code;
			code = StringTools.replace(code, '@.', 'w' + number + '.');
			var named:EReg = ~/(?:class|enum abstract|abstract|enum|typedef|interface)\s+([A-Z][A-Za-z0-9_]*)/;
			var all:EReg = ~/\/\/ module ([A-Za-z0-9_]+)/;
			var name:String = all.match(code) ? all.matched(1) : named.match(code) ? named.matched(1) : 'Main';

			var module:Module = new Module(code, name, path, path.concat([name]).join('/') + '.hx');
			env.addModule(module);
			if (code.indexOf('// interpreted') < 0)
				offered.push(module);

			var asked:Int = code.indexOf('function answer()');
			if (asked >= 0) {
				var before:String = code.substr(0, asked);
				var owner:EReg = ~/class\s+([A-Z][A-Za-z0-9_]*)/;
				while (owner.match(before)) {
					entry = path.concat([owner.matched(1)]).join('.');
					before = owner.matchedRight();
				}
			}
		}

		if (Sys.getEnv('START') != 'no' || mode == 'interp')
			env.start();

		var fn:Null<Dynamic> = null;
		var via:String = 'interpreted';
		if (mode != 'interp') {
			var report:Report = Compiler.compile(env, offered);
			for (left in report.skipped.concat(report.failed))
				Sys.println('  left ' + left.toString());
			#if (hxscript_cppia || hxscript_hl)
			var native:Null<Dynamic> = Compiler.substitute(entry);
			if (native != null) {
				fn = Reflect.field(native, 'answer');
				via = 'compiled';
			}
			#end
		}

		if (fn == null)
			fn = (cast env.resolve(entry) : ScriptedClass).reflectGetField('answer');

		if (Sys.getEnv('HXS_RECORD_TO') != null)
			return;

		try {
			Sys.println(via + ': ' + Std.string(Reflect.callMethod(null, fn, [])));
		} catch (e:haxe.Exception) {
			Sys.println(via + ': threw ' + e.message);
			if (Sys.getEnv('STACK') != null)
				Sys.println(haxe.CallStack.toString(e.stack));
		}
	}
}
