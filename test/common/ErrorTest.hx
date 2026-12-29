import hxscript.Environment;
import hxscript.Module;
import hxscript.Script;
import hxscript.error.Diagnostic;
import hxscript.error.InterpException;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;

/**
 * Every way a script can fail: the host gets an error that says what happened and on which line, and goes
 * on.
 *
 * `DiagnosticTest` is about how an error is worded. This one is about none being lost, misplaced or fatal.
 */
class ErrorTest {
	/** The line of a module each failing statement is put on. */
	static inline final LINE:Int = 7;

	public static function run():Void {
		var wasPrinting:Bool = Sink.printing;
		Sink.printing = false;

		raised('an unknown name', 'missing + 1;', 'missing');
		raised('an unknown name called', 'missing();', 'missing');
		raised('a field written through null', 'var o:Dynamic = null; o.x = 1;', 'x');
		raised('a method called through null', 'var o:Dynamic = null; o.f();', 'f');
		raised('a method that is not there', 'var o = new Other(); o.nothing();', 'nothing');
		raised('a value that is no function called', 'var n = 5; n();', 'Int');
		raised('a cast that does not hold', 'var d:Dynamic = "x"; var o = cast(d, Other);', 'Other');
		raised('a text put in an Int', 'var n:Int = 1; var d:Dynamic = "x"; n = d;', 'Int');
		raised('a text given to an Int argument', 'var d:Dynamic = "x"; Other.takes(d);', 'Int');
		raised('a thrown text', 'throw "thrown here";', 'thrown here');
		raised('a thrown object', 'throw new Other();', '');
		raised('a method of another class failing', 'new Other().fails();', 'from below', 16);
		raised('a constructor failing', 'new Failing();', 'made badly', 20);
		raised('a closure failing', 'var f = function() { throw "inside"; }; f();', 'inside');
		raised('a switch that throws', 'switch (1) { case 1: throw "case"; case _: }', 'case');
		raised('an array walked that is null', 'var a:Array<Int> = null; for (x in a) {}', '');
		raised('an error no catch takes', 'try { missing(); } catch (e:Int) {}', 'missing');

		throughTheHost();
		laterByTheHost();
		loose();
		again();
		endless();

		Sink.printing = wasPrinting;
	}

	/** The world the statements run in, with the failing one on `LINE`. */
	static function world(statement:String):Environment {
		var env:Environment = new Environment();

		env.addModule(new Module([
			'package p;',
			'',
			'class Fails {',
			'	public static var held:Dynamic;',
			'',
			'	public static function go():Dynamic {',
			statement,
			'		return "went on";',
			'	}',
			'}',
			'',
			'class Other {',
			'	public function new() {}',
			'	public static function takes(n:Int):Int return n;',
			'	public function fails():Void {',
			'		throw "from below";',
			'	}',
			'}',
			'class Failing {',
			'	public function new() { throw "made badly"; }',
			'}'
		].join('\n'), 'Fails', ['p'], 'p/Fails.hx'));

		env.start();
		return env;
	}

	static function fn(env:Environment, name:String = 'go'):Dynamic {
		return (cast env.resolve('p.Fails') : ScriptedClass).reflectGetField(name);
	}

	/** Runs something and answers the diagnostic of the error it raises, or null when it raises none. */
	static function diagnosed(call:Void->Void):Null<Diagnostic> {
		try {
			call();
		} catch (e:InterpException) {
			return e.toDiagnostic();
		} catch (e:haxe.Exception) {
			return Sink.fromException(e, PRun);
		}

		return null;
	}

	/**
	 * One failing statement, reported and survived.
	 *
	 * @param what What it is.
	 * @param statement The statement.
	 * @param says Something the message has to hold.
	 * @param line The line that is to blame.
	 */
	static function raised(what:String, statement:String, says:String, line:Int = LINE):Void {
		var env:Environment = world(statement);
		var d:Null<Diagnostic> = diagnosed(function():Void Reflect.callMethod(null, fn(env), []));

		if (d == null) {
			TestCase.bad(what, 'no error reached the host');
			return;
		}

		TestCase.ok('$what says what', d.message != null && d.message.indexOf(says) >= 0);
		TestCase.eq('$what names the line', d.origin + ':' + d.line, 'p/Fails.hx:$line');
		TestCase.eq('$what leaves the host running', Reflect.callMethod(null, fn(world('')), []), 'went on');
	}

	/** An error in a script function a host function called passes through the host's code and can be caught there. */
	static function throughTheHost():Void {
		var env:Environment = world('held = function() { throw "back"; };');
		Reflect.callMethod(null, fn(env), []);

		var got:String = 'nothing';
		try {
			[1].map(function(_:Int):Dynamic return Reflect.callMethod(null,
				(cast env.resolve('p.Fails') : ScriptedClass).reflectGetField('held'), []));
		} catch (e:Dynamic) {
			got = Std.string(e);
		}

		TestCase.ok('an error passes through a function of the host', got.indexOf('back') >= 0);
	}

	/** A function the host kept fails long after the script that made it has returned. */
	static function laterByTheHost():Void {
		var env:Environment = world('held = function(n) { if (n > 1) throw "too much"; return n; };');
		Reflect.callMethod(null, fn(env), []);

		var held:Dynamic = (cast env.resolve('p.Fails') : ScriptedClass).reflectGetField('held');

		TestCase.eq('a kept function works', Reflect.callMethod(null, held, [1]), 1);

		var d:Null<Diagnostic> = diagnosed(function():Void Reflect.callMethod(null, held, [2]));
		TestCase.eq('a kept function that fails names the line', d == null ? 'nothing' : d.origin + ':' + d.line,
			'p/Fails.hx:$LINE');
		TestCase.eq('and works again', Reflect.callMethod(null, held, [0]), 0);
	}

	static function loose():Void {
		var script:Script = new Script('var a = 1;\nvar b = 2;\nnowhere(a);\n', 'loose.hx');
		var mark:Int = Sink.history.length;
		script.start();

		var d:Null<Diagnostic> = Sink.history.length > mark ? Sink.history[Sink.history.length - 1] : null;
		TestCase.eq('a loose script that fails names the line', d == null ? 'nothing' : d.origin + ':' + d.line,
			'loose.hx:3');
	}

	/** Failing often, as a function called every frame does, costs nothing later. */
	static function again():Void {
		var env:Environment = world('if (held == null) throw "again"; return "went on";');
		var other:Array<String> = [];

		for (i in 0...300) {
			try {
				Reflect.callMethod(null, fn(env), []);
			} catch (e:Dynamic) {
				if (Std.string(e) != 'again')
					other.push('$i gave $e');
			}
		}

		TestCase.eq('a function failing 300 times says the same each time', other.length == 0 ? '' : other[0], '');

		(cast env.resolve('p.Fails') : ScriptedClass).reflectSetField('held', 1);
		TestCase.eq('and works once it can', Reflect.callMethod(null, fn(env), []), 'went on');

		var script:Script = new Script('var n = 0; function f() { n++; if (n <= 300) throw "again"; return n; }',
			'again.hx');
		script.start();
		other = [];

		for (i in 0...300) {
			try {
				script.call('f');
			} catch (e:Dynamic) {
				if (Std.string(e) != 'again')
					other.push('$i gave $e');
			}
		}

		TestCase.eq('a loose function failing 300 times says the same each time', other.length == 0 ? '' : other[0],
			'');
		TestCase.eq('and works once it can too', script.call('f'), 301);
	}

	/** A script that calls itself without end is an error like any other. */
	static function endless():Void {
		var env:Environment = world('return Fails.go();');
		var d:Null<Diagnostic> = diagnosed(function():Void Reflect.callMethod(null, fn(env), []));

		TestCase.ok('a call without end is an error', d != null);
		TestCase.eq('and leaves the host running', Reflect.callMethod(null, fn(world('')), []), 'went on');

		for (how => body in [
			'inside loops and catches' => 'for (i in 0...1) { try { switch (i) { case 0: return [for (q in 0...1) Fails.go()][0]; default: } } catch (e:Int) {} }',
			'through a function of the host' => 'return [1].map(function(q:Int):Dynamic { return Fails.go(); })[0];'
		]) {
			var deep:Environment = world(body);
			var raised:Int = 0;
			for (i in 0...5)
				if (diagnosed(function():Void Reflect.callMethod(null, fn(deep), [])) != null)
					raised++;
			TestCase.eq('a call without end $how is an error each time', raised, 5);
		}
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
}
