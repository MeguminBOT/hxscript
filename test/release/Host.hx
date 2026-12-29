import hxscript.Environment;
import hxscript.Module;
import hxscript.types.ScriptedClass;

/** A host that has nothing but the package: it extends one of its own classes from a script and calls it. */
class Host {
	public static function main():Void {
		var env:Environment = new Environment();
		env.addModule(new Module('package p;\nclass Said extends Greeter {\n\toverride function whom():String return "package";\n\tpublic static function go():String return new Said().greet();\n}\n', 'Said', ['p'], 'Said.hx'));
		env.start();

		var said:ScriptedClass = cast env.resolve('p.Said');
		Sys.println('#said ' + Reflect.callMethod(null, said.reflectGetField('go'), []));
	}
}
