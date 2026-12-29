package hxscript.types;

import haxe.ds.ArraySort;
import hxscript.Environment;
import hxscript.Module;
import hxscript.types.Needs.Mention;

/**
 * Gives the statics of classes their first values: each of them once, in the order Haxe has for them. Constants are there
 * from the start. Then every `static function __init__` runs, and then the statics get theirs, class by class: the classes
 * in the order of their modules' paths, but each behind those it needs.
 *
 * All types of a world are set up before that, so whatever a first value names is there. Where two classes need each
 * other, the static that needs one without a value waits until that has got it.
 */
@:access(hxscript.Environment)
@:access(hxscript.Module)
@:access(hxscript.types.ScriptedClass)
class Starter {
	/** The world the classes belong to, or null. */
	final world:Null<Environment>;

	/** The module they belong to when there is no world, or null. */
	final module:Null<Module>;

	/** How many starts are going on, one inside of another. */
	var open:Int = 0;

	/** Whether first values are being given. */
	var isRunning:Bool = false;

	/** The classes that are set up and whose turn has not come, in the order they were. */
	var waiting:Array<ScriptedClass> = [];

	/** The statics that need another one that has no value yet. */
	var late:Array<{of:ScriptedClass, name:String}> = [];

	/** What to do when all of them have their first values. */
	var after:Array<Void->Void> = [];

	/** What the code of the classes names. */
	var needs:Null<Needs> = null;

	/** The classes something may have made an object of by now, by path. */
	var live:Map<String, Bool> = [];

	/** How many those are. */
	var alive:Int = 0;

	/** The functions that come to no static without a value, each with how many classes had objects when that was found. */
	var clean:Map<String, Int> = [];

	/** Whether only the order of the first values is found out, for bytecode that gives them itself. */
	public var isRecording(default, null):Bool = false;

	/** The members every object may be asked for without a word of it. */
	static final ASKED:Array<String> = ['toString', 'iterator', 'keyValueIterator', 'hasNext', 'next'];

	/**
	 * @param world The world the classes belong to, if any.
	 * @param module The module they belong to when there is no world, if any.
	 */
	public function new(?world:Environment, ?module:Module) {
		this.world = world;
		this.module = module;
	}

	/** Notes that types are about to be set up. No first value is given until `end`. */
	public function begin():Void {
		if (open++ == 0 && !isRunning)
			needs = null;
	}

	/** Notes that they are, and gives the first values unless another start is still going on around this one. */
	public function end():Void {
		if (--open > 0 || isRunning)
			return;

		open = 0;
		isRunning = true;
		try {
			while (waiting.length + late.length > 0)
				if (waiting.length > 0)
					round();
				else
					goOn();
		} catch (e:haxe.Exception) {
			waiting = [];
			late = [];
			after = [];
			finish();
			throw e;
		}

		finish();
		while (after.length > 0)
			after.shift()();
	}

	/** Forgets what was found out for one run. */
	function finish():Void {
		isRunning = false;
		needs = null;
		live.clear();
		clean.clear();
		alive = 0;
	}

	/**
	 * Finds out in which order types get their first values, without giving any but the constants.
	 *
	 * @param start What starts the types.
	 */
	public function record(start:Void->Void):Void {
		isRecording = true;
		start();
		isRecording = false;
	}

	/** Gives the classes that are set up their constants, which a compiler puts in the place of their names. */
	public function settle():Void {
		for (of in waiting)
			for (name in of.lacking())
				if (known().isConstant(of, name))
					constant(of, name);
	}

	/**
	 * Gives a class that is set up its turn.
	 *
	 * @param of The class.
	 */
	public function launch(of:ScriptedClass):Void {
		begin();
		waiting.push(of);
		needs = null;
		end();
	}

	/**
	 * Leaves a class out whose turn has not come.
	 *
	 * @param of The class.
	 */
	public function drop(of:ScriptedClass):Void {
		waiting.remove(of);
	}

	/**
	 * @param run What to do when every class that is set up by then has its first values. When nothing is going on, that is
	 *            now.
	 */
	public function then(run:Void->Void):Void {
		if (open > 0 || isRunning)
			after.push(run);
		else
			run();
	}

	/**
	 * Gives a static its first value for code that is about to use it, or a class all of them when its turn has not come.
	 *
	 * @param of The class.
	 * @param name The static, or null when the class is used some other way.
	 * @return Whether it has one now. While types are still being set up only a constant can get it.
	 */
	public function supply(of:ScriptedClass, name:Null<String>):Bool {
		if (of.lacks(name) && known().isConstant(of, name))
			return constant(of, name);

		if (!of.hasBegun && (isRunning || open == 0)) {
			waiting.remove(of);
			for (one in sorted([of]))
				turn(one);
		}
		return !of.lacks(name);
	}

	/** @return What reads the code of the classes. */
	function known():Needs {
		if (needs != null)
			return needs;

		var types:Array<IScriptedType> = [];
		var modules:Array<Module> = world != null ? world.inOrder() : module != null ? [module] : [];
		for (module in modules) {
			if (module.moduleFields != null)
				types.push(module.moduleFields);
			for (type in module.declared)
				types.push(type);
		}
		for (of in waiting)
			if (of.module == null)
				types.push(of);
		return needs = new Needs(types);
	}

	/** Gives the classes that wait for it their turn. */
	function round():Void {
		settle();
		var classes:Array<ScriptedClass> = waiting;
		waiting = [];

		classes = sorted(ranked(classes));
		for (of in classes)
			opening(of);
		for (of in classes)
			turn(of);
	}

	/** Gives the statics that wait theirs: those that can have them by now, or else the first of them as things are. */
	function goOn():Void {
		var list:Array<{of:ScriptedClass, name:String}> = late;
		var isFurther:Bool = false;
		late = [];

		for (one in list) {
			if (!one.of.lacks(one.name) || (!hasToWait(one.of, one.name) && one.of.give(one.name, false)))
				isFurther = true;
			else
				late.push(one);
		}

		if (!isFurther && late.length > 0) {
			var first:{of:ScriptedClass, name:String} = late.shift();
			first.of.give(first.name, true);
		}
	}

	/**
	 * Gives a constant its value, behind those it is made of.
	 *
	 * @return Whether it has it.
	 */
	function constant(of:ScriptedClass, name:String):Bool {
		if (!of.lacks(name))
			return true;
		if (of.waits(name))
			return false;

		of.hold(name);
		for (mention in known().first(of, name))
			switch (mention) {
				case MStatic(other, part) if (other.usable):
					constant(other, part);
				case _:
			}
		of.fixed.set(name, true);
		return of.give(name, false);
	}

	/** Runs the `static function __init__` of a class, behind the statics of other classes it uses. */
	function opening(of:ScriptedClass):Void {
		if (of.isOpened)
			return;

		of.isOpened = true;
		var list:Array<Mention> = known().begin(of);
		if (!of.starts())
			return;

		var used:Array<ScriptedClass> = [];
		follow(list, function(other:ScriptedClass, _:String):Bool {
			if (other != of && !used.contains(other))
				used.push(other);
			return true;
		}, () -> true);
		for (one in sorted(used))
			turn(one);
		of.start();
	}

	/** Gives the statics of a class their first values, in the order they are declared. */
	function turn(of:ScriptedClass):Void {
		if (of.hasBegun)
			return;

		of.hasBegun = true;
		opening(of);
		for (name in of.lacking())
			if (of.lacks(name) && (hasToWait(of, name) || !of.give(name, false))) {
				of.hold(name);
				late.push({of: of, name: name});
			}
		of.finish();
	}

	/**
	 * Tells whether the first value of a static comes to another one that has none yet.
	 *
	 * One of its own class is taken as it is, as Haxe does.
	 */
	function hasToWait(of:ScriptedClass, name:String):Bool {
		var isTaken:Bool = false;
		var isThere:Bool = follow(known().first(of, name), function(other:ScriptedClass, used:String):Bool {
			if (other != of || (used != name && of.waits(used)))
				return false;
			isTaken = true;
			return true;
		}, () -> isTaken);
		return !isThere;
	}

	/**
	 * Puts classes in the order Haxe comes to them: by the package and the name of their module, those of one module as they
	 * are declared, and its variables last.
	 *
	 * @param classes The classes.
	 * @return They.
	 */
	static function ranked(classes:Array<ScriptedClass>):Array<ScriptedClass> {
		var list:Array<{of:ScriptedClass, pack:Array<String>, name:String, at:Int}> = [];
		for (of in classes) {
			var declared:Array<IScriptedType> = of.module == null ? [] : of.module.declared;
			var at:Int = 0;
			while (at < declared.length && declared[at] != of
				&& !(declared[at] is ScriptedAbstract && (cast declared[at] : ScriptedAbstract).impl == of))
				at++;
			list.push({of: of, pack: of.module?.pack ?? [], name: of.module?.name ?? '', at: at});
		}

		ArraySort.sort(list, function(a, b):Int {
			for (i in 0...a.pack.length)
				if (i == b.pack.length || a.pack[i] != b.pack[i])
					return i == b.pack.length || a.pack[i] > b.pack[i] ? 1 : -1;
			if (a.pack.length < b.pack.length)
				return -1;
			return a.name == b.name ? a.at - b.at : a.name > b.name ? 1 : -1;
		});
		return [for (one in list) one.of];
	}

	/**
	 * Puts classes in the order Haxe has for them: a class comes behind the one it extends and those its `__init__` and its
	 * statics name, the ones in the functions they call included. What is called on an object is not looked at.
	 *
	 * @param roots The classes.
	 * @return They and those they need, without the ones whose turn has come already.
	 */
	function sorted(roots:Array<ScriptedClass>):Array<ScriptedClass> {
		var order:Array<ScriptedClass> = [];
		var met:Map<String, Bool> = [];
		var frames:Array<{list:Array<Mention>, at:Int, root:ScriptedClass, of:Null<ScriptedClass>}> = [];

		function enter(of:ScriptedClass, root:Null<ScriptedClass>):Void {
			if (of == root || of.hasBegun || !of.usable || met.exists(of.path))
				return;
			met.set(of.path, true);
			frames.push({list: known().start(of), at: 0, root: of, of: of});
		}

		function walk(of:ScriptedClass, name:String, list:Array<Mention>, root:ScriptedClass):Void {
			var key:String = of.path + ' ' + name;
			if (list.length == 0 || met.exists(key))
				return;
			met.set(key, true);
			frames.push({list: list, at: 0, root: root, of: null});
		}

		for (one in roots) {
			enter(one, null);
			while (frames.length > 0) {
				var frame = frames[frames.length - 1];
				if (frame.at == frame.list.length) {
					frames.pop();
					if (frame.of != null)
						order.push(frame.of);
					continue;
				}

				switch (frame.list[frame.at++]) {
					case MType(of):
						enter(of, frame.root);
					case MStatic(of, name) if (!known().isConstant(of, name)):
						walk(of, name + ' =', known().first(of, name), frame.root);
						walk(of, name, known().used(of, name), frame.root);
						enter(of, frame.root);
					case MNew(of):
						var above:Array<ScriptedClass> = [of];
						while (above[0].extending is ScriptedClass)
							above.unshift(cast above[0].extending);
						for (part in above)
							walk(part, 'new', known().built(part), frame.root);
						enter(of, frame.root);
					case _:
				}
			}
		}

		return order;
	}

	/**
	 * Follows what a piece of code names through every function it can come to. A member of an object is looked for in every
	 * class something may have made an object of.
	 *
	 * @param list What it names.
	 * @param meet Called for each static without a value: its class and its name. Answers whether to go on.
	 * @param isTaken Tells whether that made light of one, so that the way there may matter to another class.
	 * @return Whether it went through to the end.
	 */
	function follow(list:Array<Mention>, meet:(ScriptedClass, String) -> Bool, ?isTaken:Void->Bool):Bool {
		var seen:Map<String, Bool> = [];
		var asked:Map<String, Bool> = [for (name in ASKED) name => true];
		var frames:Array<{list:Array<Mention>, at:Int}> = [{list: list, at: 0}];

		function enter(of:ScriptedClass, name:String, list:Array<Mention>):Void {
			var key:String = of.path + ' ' + name;
			if (list.length == 0 || seen.exists(key) || clean.get(key) == alive)
				return;
			seen.set(key, true);
			frames.push({list: list, at: 0});
		}

		while (frames.length > 0) {
			var frame = frames[frames.length - 1];
			if (frame.at == frame.list.length) {
				frames.pop();
				continue;
			}

			switch (frame.list[frame.at++]) {
				case MType(_):
				case MStatic(of, name):
					if (of.usable && of.lacks(name) && !meet(of, name))
						return false;
					enter(of, name, known().used(of, name));
				case MMaybe(of, name):
					enter(of, name, known().used(of, name));
				case MNew(of):
					if (!live.exists(of.path)) {
						live.set(of.path, true);
						alive++;
					}
					for (name in asked.keys())
						if (of.declares(name))
							enter(of, name, known().used(of, name));
					enter(of, 'new', known().built(of));
					enter(of, 'new =', known().made(of));
				case MMember(name):
					if (asked.exists(name))
						continue;
					asked.set(name, true);
					for (of in known().classesWith(name))
						if (live.exists(of.path) || of.initialized || of.receivers != null)
							enter(of, name, known().used(of, name));
			}
		}

		if (isTaken == null || !isTaken())
			for (key in seen.keys())
				clean.set(key, alive);
		return true;
	}
}
