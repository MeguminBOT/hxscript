#if macro
import haxe.macro.Compiler;
import sys.FileSystem;
import sys.io.File;

using StringTools;
#end

/**
 * The scripts of a sandbox's projects once more, compiled by Haxe into the program.
 *
 * They have the answers that the scripts have to give. Both sandboxes add them when they are built `--with-tests`.
 */
class Own {
	static inline final PACKAGE:String = 'own';

	#if macro
	/**
	 * Adds the scripts of the projects in a folder. Each project becomes a package, as two of them may have a module of
	 * the same name.
	 *
	 * @param from The folder the projects are in.
	 * @param into The folder to write them to.
	 * @param known What a script names without importing it, as imports.
	 * @param holding What some script of a project has to hold for that to be added, or null for all of them.
	 */
	public static function add(from:String, into:String, known:String = '', ?holding:String):Void {
		for (project in FileSystem.readDirectory(from)) {
			var scripts:String = '$from/$project/scripts';
			var files:Array<String> = FileSystem.exists(scripts) ? within(scripts, '') : [];
			if (holding != null && !Lambda.exists(files, name -> File.getContent('$scripts/$name').indexOf(holding) >= 0))
				continue;

			var pack:String = '$PACKAGE.${named(project)}';
			for (name in files) {
				var to:String = '$into/${pack.replace('.', '/')}/$name';
				FileSystem.createDirectory(to.substr(0, to.lastIndexOf('/')));
				File.saveContent(to, placed(File.getContent('$scripts/$name'), pack, files, known));
			}
		}

		Compiler.addClassPath(into);
		Compiler.include(PACKAGE);
	}

	/** @return The scripts in a folder and in those below it. */
	static function within(folder:String, path:String):Array<String> {
		var out:Array<String> = [];
		for (name in FileSystem.readDirectory(folder)) {
			if (FileSystem.isDirectory('$folder/$name'))
				out = out.concat(within('$folder/$name', '$path$name/'));
			else if (name.endsWith('.hx'))
				out.push(path + name);
		}
		return out;
	}

	/** @return A script as a module of a package, which the other modules of its project are in as well. */
	static function placed(code:String, pack:String, files:Array<String>, known:String):String {
		for (name in files) {
			var at:Int = name.indexOf('/');
			code = at > 0 ? new EReg('(import |[^\\w.])${name.substr(0, at)}\\.([A-Z])', 'g').replace(code, '$$1$pack.${name.substr(0, at)}.$$2')
				: new EReg('^(import|using) ${name.substr(0, name.length - 3)}([;.])', 'gm').replace(code, '$$1 $pack.${name.substr(0, name.length - 3)}$$2');
		}

		var declared:EReg = ~/^package ([\w.]+);/m;
		return declared.match(code) ? declared.replace(code, 'package $pack.$$1;\n$known') : 'package $pack;\n$known\n$code';
	}
	#end

	/** @return The name of a project's package. */
	static function named(project:String):String {
		return project.split('-').join('_');
	}

	/**
	 * @param project A project.
	 * @param path A class of it, by its path in the project.
	 * @return That class as Haxe compiled it, or null when this program has none.
	 */
	public static function type(project:String, path:String):Null<Class<Dynamic>> {
		return Type.resolveClass('$PACKAGE.${named(project)}.$path');
	}

	/**
	 * @param project A project.
	 * @param path A class of it, by its path in the project.
	 * @param method A static function of that.
	 * @return It as Haxe compiled it, or null when this program has none.
	 */
	public static function of(project:String, path:String, method:String):Null<Void->Dynamic> {
		var type:Null<Class<Dynamic>> = type(project, path);
		return type == null ? null : Reflect.field(type, method);
	}
}
