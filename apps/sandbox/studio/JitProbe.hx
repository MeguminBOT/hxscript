package studio;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxGame;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import host.Api;
import host.Project;
import host.Sandbox;
import hxscript.Config;
import hxscript.compile.Compiler;
import hxscript.compile.Report;
import hxscript.debug.Metrics;
import hxscript.error.Diagnostic;
import hxscript.error.Sink;
import hxscript.types.ScriptedClass;
import lime.ui.KeyCode;
import openfl.Lib;
import openfl.display.DisplayObject;
import openfl.display.DisplayObjectContainer;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.text.TextField;

using StringTools;

/**
 * Runs projects without the shell and says what they did, for `test/sandbox.sh` and for finding out what the runtime
 * compiler does to one.
 *
 *     --probe a,b    the projects, one after the other as a host switches between them
 *     --own          Haxe's own program answers: the scripts that were compiled into this one, see `Own`
 *     --interp       the interpreter does
 *     --nojit        compiled scripts do, with the JIT off
 *     --only A,B     only these modules are compiled, the rest is interpreted
 *     --call C.m     calls a static function without arguments
 *     --play 20      runs the entry of the project as the app does, for so many frames, and describes what is on the
 *                    screen then
 *     --entry C      runs this class instead of the entry
 *     --echo C.m     prints the instructions that were written for a method
 *
 * What a project says and what is on its screen are its answers. A line that begins with `# ` is about the run, which
 * ends with 1 when the library reported something, a project threw something, or a module stayed interpreted that was
 * to be compiled. Scripts, and only they, are read with `decoy` defined: by that a project can be wrong on purpose.
 *
 * Every line is flushed before the next thing happens. A fault in bytecode is a segmentation fault rather than something
 * Haxe can catch, so the last line is what tells where it was.
 */
@:access(flixel.FlxGame)
class JitProbe {
	/** How long a frame is for a project. */
	static inline final FRAME:Float = 0.016;

	/** What the library begins a report with that a module stays interpreted, which its result says as well. */
	static final KEPT:Array<String> = ['left interpreted: ', 'the bytecode loader refused '];

	static final isOwn:Bool = Sys.args().contains('--own');
	static final isInterpreted:Bool = Sys.args().contains('--interp');

	/** Whether something was wrong with the run, whatever it answered. */
	static var isWrong:Bool = false;

	/** What flixel's states run in, of which a program has one. */
	static var game:Null<FlxGame> = null;

	/**
	 * Runs projects and ends the program.
	 *
	 * @param names Their names, separated by commas.
	 */
	public static function run(names:String):Void {
		Sink.listen(function(d:Diagnostic):Void {
			if (!Lambda.exists(KEPT, start -> d.message.startsWith(start)))
				wrong('reported ' + d.toString());
		});

		Config.preprocessorValues.set('decoy', '1');
		#if (hxscript_cppia || hxscript_hl)
		if (Sys.args().contains('--nojit'))
			Compiler.jit = false;
		#end

		var only:Null<String> = argument('--only');
		Sandbox.compileOnly = only == null ? null : only.split(',');
		#if hxscript_cppia
		hxscript.cppia.Backend.echoTarget = argument('--echo');
		#end

		for (name in names.split(','))
			once(name);

		Sys.exit(isWrong ? 1 : 0);
	}

	/** Loads one project, compiles what is to be compiled of it, and has it answer. */
	static function once(name:String):Void {
		var project:Null<ProjectInfo> = Lambda.find(Projects.all(), one -> one.name == name);
		if (project == null) {
			wrong('no project named "$name" in ${Projects.root}');
			return;
		}

		note('${project.name}, ${project.scripts.length} script(s)');
		Metrics.on = true;
		Metrics.reset();
		Api.clock = () -> 0;
		Api.screenWidth = Main.WIDTH;
		Api.screenHeight = Main.HEIGHT;
		Api.projectPath = project.path;
		Api.project = project.name;

		if (!isOwn) {
			Sandbox.load(project, !isInterpreted);
			if (!isInterpreted)
				compiled(Sandbox.report);
		}

		var call:Null<String> = argument('--call');
		if (call != null)
			guarded(call, () -> invoke(project, call));

		var frames:Null<String> = argument('--play');
		if (frames != null)
			guarded('the entry', () -> play(project, argument('--entry') ?? project.entry, Std.parseInt(frames)));

		if (!isOwn && !isInterpreted && Sandbox.compileOnly == null && Metrics.calls > 0)
			wrong('the interpreter did ${Metrics.calls} call(s) of a project that is compiled');
	}

	/** Says what the compiler did, which is wrong where it left a module interpreted that names nothing interpreted. */
	static function compiled(report:Null<Report>):Void {
		if (report == null) {
			wrong('nothing was compiled');
			return;
		}

		note('compiled ${report.compiled.length}, skipped ${report.skipped.length}, failed ${report.failed.length}, ${report.bytes} bytes');
		if (Sandbox.compileOnly == null && report.compiled.length == 0)
			wrong('nothing was compiled');

		for (skip in report.skipped.concat(report.failed)) {
			var line:String = 'left interpreted: ${skip.path}: ${skip.reason}';
			if (Sandbox.compileOnly != null && skip.reason.indexOf('which is interpreted') >= 0)
				note(line);
			else
				wrong(line);
		}

		#if hxscript_cppia
		if (hxscript.cppia.Backend.echoTarget != null)
			note(hxscript.cppia.Backend.echoed ?? 'nothing was written for ${hxscript.cppia.Backend.echoTarget}');
		#end
	}

	/** Does something and says what it throws. */
	static function guarded(what:String, work:Void->Void):Void {
		note('running $what');
		try {
			work();
		} catch (e:haxe.Exception) {
			wrong('$what threw ${e.details()}');
		}
	}

	/** Calls a static function of a project. */
	static function invoke(project:ProjectInfo, path:String):Void {
		var fn:Null<Void->Dynamic> = named(project, path);
		if (fn == null)
			wrong('there is no $path to call');
		else
			fn();
	}

	/** @return A static function of a project, or null when it has none of that name. */
	static function named(project:ProjectInfo, path:String):Null<Void->Dynamic> {
		var dot:Int = path.lastIndexOf('.');
		var owner:String = path.substr(0, dot);
		var method:String = path.substr(dot + 1);
		if (isOwn)
			return #if sandbox_tests Own.of(project.name, owner, method) #else null #end;

		var type:Null<ScriptedClass> = scripted(owner);
		return type == null ? null : type.reflectGetField(method);
	}

	/** @return A class of the project that is loaded, or null. */
	static function scripted(path:String):Null<ScriptedClass> {
		return Lambda.find(Sandbox.classes(), one -> one.path == path);
	}

	/** Runs a class of a project as `Launcher` does its entry, for some frames. */
	static function play(project:ProjectInfo, entry:Null<String>, frames:Int):Void {
		if (entry == null) {
			wrong('project.json names no entry');
			return;
		}

		var main:Null<Void->Dynamic> = named(project, '$entry.main');
		if (main != null) {
			main();
			return;
		}

		if (game == null) {
			game = new FlxGame(Main.WIDTH, Main.HEIGHT, FlxState.new, 60, 60, true);
			Lib.current.addChild(game);
			FlxG.fixedTimestep = true;
		}

		var made:Dynamic = make(project, entry);
		if (made is FlxState)
			playState(cast made, frames);
		else if (made is Sprite)
			playSprite(cast made, frames);
		else if (made is Project)
			playProject(cast made, frames);
		else
			wrong('$entry is nothing this app knows how to run: ' + Std.string(made));
	}

	/** @return An object of a class of a project. */
	static function make(project:ProjectInfo, path:String):Dynamic {
		if (isOwn) {
			var own:Null<Class<Dynamic>> = #if sandbox_tests Own.type(project.name, path) #else null #end;
			return own == null ? null : Type.createInstance(own, []);
		}

		var type:Null<ScriptedClass> = scripted(path);
		return type == null ? null : Sandbox.make(type);
	}

	static function playState(state:FlxState, frames:Int):Void {
		FlxG.switchState(() -> state);
		for (_ in 0...frames) {
			game.step();
			game.draw();
		}

		note('the state has ${state.length} members');
		say('background ${StringTools.hex(state.bgColor, 8)}');
		members(cast state, '');

		FlxG.switchState(FlxState.new);
		game.step();
	}

	static function playSprite(sprite:Sprite, frames:Int):Void {
		var time:Float = 0;
		Api.clock = () -> time;

		Lib.current.addChild(sprite);
		for (_ in 0...frames) {
			time += FRAME;
			sprite.dispatchEvent(new Event(Event.ENTER_FRAME));
		}

		shown(sprite, '');
		Lib.current.removeChild(sprite);
	}

	static function playProject(project:Project, frames:Int):Void {
		project.layer = new Sprite();
		Lib.current.addChild(project.layer);

		project.start();
		for (i in 0...frames) {
			if (i == frames >> 1)
				project.onKeyDown(KeyCode.RIGHT);
			project.update(FRAME);
		}
		project.onKeyDown(KeyCode.SPACE);
		project.update(FRAME);

		say('title ${project.title}');
		shown(project.layer, '');
		project.stop();
		Lib.current.removeChild(project.layer);
	}

	/** Says what is in a group, and where and how each is drawn. */
	static function members(group:FlxTypedGroup<FlxBasic>, indent:String):Void {
		for (member in group.members) {
			if (member is FlxSprite) {
				var sprite:FlxSprite = cast member;
				var text:String = member is FlxText ? ' "${(cast member : FlxText).text}" of ${(cast member : FlxText).size}' : '';
				say('${indent}sprite at ${near(sprite.x)} ${near(sprite.y)} of ${near(sprite.width)} ${near(sprite.height)}, angle ${near(sprite.angle)},'
					+ ' alpha ${near(sprite.alpha)}, color ${StringTools.hex(sprite.color, 6)}, first pixel ${StringTools.hex(sprite.pixels.getPixel32(0, 0), 8)}$text');
			} else if (member is FlxTypedGroup) {
				say('${indent}group');
				members(cast member, indent + '  ');
			} else
				say(indent + (member == null ? 'nothing' : 'something else'));
		}
	}

	/** Says how something of the display list is drawn, and what is in it. */
	static function shown(o:DisplayObject, indent:String):Void {
		var text:String = o is TextField ? ' "${(cast o : TextField).text}"' : '';
		say('${indent}at ${near(o.x)} ${near(o.y)}, scale ${near(o.scaleX)} ${near(o.scaleY)}, rotation ${near(o.rotation)}, alpha ${near(o.alpha)},'
			+ ' blend ${o.blendMode}, of ${near(o.width)} ${near(o.height)}$text');

		if (o is DisplayObjectContainer) {
			var inside:DisplayObjectContainer = cast o;
			for (i in 0...inside.numChildren)
				shown(inside.getChildAt(i), indent + '  ');
		}
	}

	/** @return A number as far as it is the same however it was worked out. */
	static function near(v:Float):Float {
		return Math.round(v * 1000) / 1000;
	}

	/**
	 * Reads a `--name value` argument.
	 *
	 * @param name The flag.
	 * @return Its value, or null.
	 */
	static function argument(name:String):Null<String> {
		var args:Array<String> = Sys.args();
		var at:Int = args.indexOf(name);
		return at < 0 ? null : args[at + 1];
	}

	/** Says something that is an answer. */
	static function say(text:String):Void {
		Sys.stdout().writeString(text + '\n');
		Sys.stdout().flush();
	}

	/** Says something about the run. */
	static function note(text:String):Void {
		say('# ' + text.split('\n').join('\n# '));
	}

	/** Says what is wrong with the run, which has it end with 1. */
	static function wrong(text:String):Void {
		isWrong = true;
		note('WRONG ' + text);
	}
}
