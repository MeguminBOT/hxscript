package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import haxe.ds.ObjectMap;
import hxscript.Config;
import hxscript.compile.Batch;
import hxscript.compile.Kind;
import hxscript.lib.stdlib.Abstracts;
import hxscript.runtime.Border;
import hxscript.runtime.Interp;
import hxscript.runtime.Nulled;
import hxscript.runtime.Origin;
import hxscript.runtime.Reference;
import hxscript.runtime.Shapes;
import hxscript.syntax.Expr;
import hxscript.types.IScriptedType;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedInterface;
import hxscript.types.TypeTools;

/** Everything the modules of one batch declare, and what was found out about it while they are made ready. */
@:access(hxscript.runtime.Origin)
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedInterface)
class World {
	/** The classes asked for so far, by the path of the script's type. */
	var shapes:Map<String, Shape> = [];

	/** What was read about abstracts, by the path of each. */
	var rules:Map<String, Rules> = [];

	/** What members without a written type hold or answer, by path and name. */
	var found:Map<String, Kind> = [];

	/** What stands for the answers that are being worked out, one for another. */
	var asking:Map<String, Slot> = [];

	/** How many those are. */
	var depth:Int = 0;

	/** What was found out by the way since the first of them was asked for. */
	var recent:Array<String> = [];

	/** Whether one of them was asked for while it was worked out itself. */
	var isCircular:Bool = false;

	/** How often an answer is worked out that turns out to be another one than what was made of it by the way. */
	static inline var TRIES:Int = 3;

	/** The abstracts of the standard library that are used, by path. */
	public var library(default, null):Map<String, IScriptedType> = [];

	/** What stands before the path of an abstract of the standard library, so that no name of the host starts to answer. */
	public static final LIBRARY:Array<String> = ['hxscript', 'abstracts'];

	/** What the classes that stand in for one of the host are called there. */
	static var standIns:Null<Map<String, String>> = null;

	/** The variables declared to hold a packed list that are given one that need not be, by the path of their class and their name. */
	var loose:Map<String, Bool> = [];

	/** What is put into parameters and variables no type is written at, where that is a value of an abstract. */
	var taught:ObjectMap<{}, Kind> = new ObjectMap();

	/** The type parameters of classes and functions whose lists have to be told whether they hold null where nothing was put, by the declarations. */
	var gapped:ObjectMap<{}, Array<String>> = new ObjectMap();

	/** What the variable is called that keeps an instance's own value of a name the host puts into reach, behind that name. */
	public static inline var OWN:String = '@own';

	/** The names of the host's that methods give another value, each behind the path of the topmost class of the instance. */
	var rebound:Map<String, Bool> = [];

	/** The classes that are made ready together. */
	var together:Map<String, ScriptedClass> = [];

	/** Whether something was learned that what is made already did not know. */
	public var isOutdated(default, null):Bool = false;

	/** The statics of the host that names stand for, as the host has told the compiler. */
	public var statics(default, null):Map<String, Reference> = [];

	/** The names the host gives a value later. */
	public var promised(default, null):Map<String, Bool> = [];

	/** Whether a name that holds a value may be asked for while the script runs. */
	public var isAsked(default, null):Bool = true;

	/** Whether the host loads the bytecode by itself. */
	public var isApart(default, null):Bool = false;

	/** @param offered What the host has told about names. */
	public function new(?offered:Offered) {
		if (offered == null)
			return;

		isAsked = offered.isAsked;
		isApart = offered.isApart == true;
		for (entry in offered.names)
			promised.set(entry.split(':')[0], true);
		for (entry in offered.statics) {
			var at:Int = entry.indexOf('=');
			var owner:Int = entry.indexOf('::');
			var type:Null<Class<Dynamic>> = at < 0 || owner < at ? null : Type.resolveClass(entry.substring(at + 1, owner));
			if (type != null)
				statics.set(entry.substr(0, at), RProperty(type, entry.substr(owner + 2)));
		}
	}

	/** What was left open at an expression, by that. */
	var slots:ObjectMap<{}, Array<Slot>> = new ObjectMap();

	/** How many rounds there were. */
	var rounds:Int = 0;

	/** How many rounds may be asked for by what was left open. */
	static inline var LEARNING:Int = 10;

	/** Whether what is told of something left open is still taken note of. */
	public var isLearning(get, never):Bool;

	inline function get_isLearning():Bool {
		return rounds <= LEARNING;
	}

	/** Asks for another round, as something left open was told. */
	public function relearn():Void {
		isOutdated = true;
	}

	/**
	 * @param e What makes something, as it is written.
	 * @param kind What that is.
	 * @param frame The function it stands in.
	 * @param isAll Whether type parameters nothing is known of are left open too, not only what nothing was put in yet.
	 * @param tell Tells what it is by all that is written, or null where that does not.
	 * @return It with what its uses tell of what it does not say itself.
	 */
	public function opened(e:Expr, kind:Kind, frame:Frame, isAll:Bool, tell:Void->Null<Kind>):Kind {
		var all:Null<Array<Slot>> = slots.get(e);
		var at:Int = 0;
		var isAsked:Bool = false;
		var whole:Null<Kind> = null;

		function next(way:Kind->Null<Kind>):Kind {
			if (all == null)
				slots.set(e, all = []);
			if (at == all.length)
				all.push(new Slot(this));
			if (!isAsked) {
				isAsked = true;
				whole = tell();
			}
			var slot:Slot = all[at++];
			slot.start(frame);
			slot.foretell(whole == null ? null : way(whole));
			return Types.settled(KOpen(slot));
		}

		function each(kind:Kind, way:Kind->Null<Kind>):Kind {
			inline function part(of:Kind, at:Int):Kind {
				var step:Kind->Null<Kind> = whole -> Types.paramAt(way(whole), at);
				return of == KUnknown && isAll ? next(step) : each(of, step);
			}

			return switch (kind) {
				case KNever: next(way);
				case KNull(of): Types.nullable(each(of, way));
				case KArray(of, isFixed): Types.listOf(of, each(of, whole -> Types.paramAt(way(whole), 0)), isFixed);
				case KMap(key, of):
					var by:Kind = each(key, whole -> Types.paramAt(way(whole), 0));
					KMap(by, each(of, whole -> Types.paramAt(way(whole), 1)));
				case KClass(type, params): KClass(type, [for (i => param in params) part(param, i)]);
				case KHost(path, params): KHost(path, [for (i => param in params) part(param, i)]);
				case _: kind;
			}
		}

		return switch (kind) {
			case KNever: kind;
			case KNothing: Types.nullable(next(whole -> whole));
			case _: each(kind, whole -> whole);
		}
	}

	/** Begins another round. */
	public function start():Void {
		rounds++;
		isOutdated = false;
		found = [];
		asking = [];
		recent = [];
		depth = 0;
		isCircular = false;
		library = [];
	}

	/**
	 * Notes that a variable declared to hold a packed list is given one that need not be stored that way.
	 *
	 * @param holder The class it belongs to.
	 * @param field Its declaration.
	 */
	public function loosen(holder:Shape, field:FieldDecl):Void {
		var key:String = holder.path + ' ' + field.name;
		if (loose.exists(key))
			return;
		loose.set(key, true);
		isOutdated = true;
	}

	/** Notes the classes of a module that is made ready together with the others. */
	public function gather(module:Module):Void {
		for (type in module.types)
			if (type is ScriptedClass)
				together.set(type.path, cast type);
	}

	/** @return The topmost class of a script an instance of a class is made of. */
	static function topOf(shape:Shape):Shape {
		while (shape.above != null)
			shape = shape.above;
		return shape;
	}

	/**
	 * Notes that a method gives a name the host puts into reach another value, which only its instance gets to see.
	 *
	 * @param shape The class with the method.
	 * @param name The name.
	 */
	public function rebind(shape:Shape, name:String):Void {
		if (keepsOwn(shape, name))
			return;

		var top:Shape = topOf(shape);
		if (together.get(top.type.path) != top.type)
			throw new Unsupported('$name, which the host has put into reach, is given another value over ${top.path}, which was compiled before');
		rebound.set(top.path + ' ' + name, true);
		isOutdated = true;
	}

	/**
	 * @param shape A class.
	 * @param name A name the host puts into reach.
	 * @return Whether its instances may have a value of their own for it.
	 */
	public function keepsOwn(shape:Shape, name:String):Bool {
		var top:Shape = topOf(shape);
		if (together.get(top.type.path) == top.type)
			return rebound.exists(top.path + ' ' + name);

		var made:Null<Class<Dynamic>> = top.scope.environment?.compiled.get(top.type.path);
		return made != null && Type.getInstanceFields(made).indexOf(name + OWN) >= 0;
	}

	/** @return The names of the host's of which the instances of a class have a value of their own, when it is the topmost. */
	public function ownNames(shape:Shape):Array<String> {
		var start:String = shape.path + ' ';
		var names:Array<String> = shape.above != null ? [] : [for (at in rebound.keys()) if (StringTools.startsWith(at, start)) at.substr(start.length)];
		names.sort(Reflect.compare);
		return names;
	}

	/** @return The type parameters of a class or a function that have to be told whether null is given for them, by the declaration. */
	public function gapsOf(by:{}):Array<String> {
		return gapped.get(by) ?? [];
	}

	/** Takes note of one of those. */
	public function needGap(by:{}, name:String):Void {
		if (!gapped.exists(by))
			gapped.set(by, []);
		gapped.get(by).push(name);
		isOutdated = true;
	}

	/** @return Whether the objects of a class keep what is given for type parameters, as the class or one of its bases asks for that. */
	public function keepsGiven(shape:Shape):Bool {
		return asksGiven(shape) || shape.above != null && keepsGiven(shape.above);
	}

	/** @return Whether a class is the one that declares where its objects keep that. */
	public function declaresGiven(shape:Shape):Bool {
		return keepsGiven(shape) && (shape.above == null || !keepsGiven(shape.above));
	}

	function asksGiven(shape:Shape):Bool {
		if (together.get(shape.type.path) == shape.type)
			return Params.areAsked(shape.declaration().asks) || gapped.exists(shape.declaration());

		var made:Null<Class<Dynamic>> = shape.scope.environment?.compiled.get(shape.type.path);
		return made != null && Type.getInstanceFields(made).indexOf(Params.HELD) >= 0;
	}

	/** @return Whether some objects a class is part of report what a method throws that the host calls. */
	public function isSafe(shape:Shape):Bool {
		return Lambda.exists(together, type -> type.safe && type.isOrExtends(shape.type));
	}

	/** @return Whether a class has another class of a script above or below it. */
	public function hasRelatives(shape:Shape):Bool {
		if (shape.above != null)
			return true;
		for (type in together)
			if (type != shape.type && type.isOrExtends(shape.type))
				return true;
		return false;
	}

	/**
	 * Notes which abstract a value is of that is put where no type is written, which is how Haxe finds out what is held there.
	 *
	 * @param from The declaration of a parameter or of a variable.
	 * @param kind The kind of the value.
	 */
	public function teach(from:{}, kind:Kind):Void {
		if (taught.exists(from))
			return;
		taught.set(from, kind);
		isOutdated = true;
	}

	/**
	 * @param args The arguments of a function of a script.
	 * @param within The interpreter of the type that declares it.
	 * @param bound What is put in for the type parameters in reach.
	 * @return What it takes, as far as it is written or was found out.
	 */
	public function parameters(args:Array<Argument>, within:Interp, ?bound:Map<String, Kind>):Array<Parameter> {
		var made:Array<Parameter> = Types.parameters(args, within, bound);
		for (i => param in made)
			if (args[i].t == null) {
				var kind:Null<Kind> = taught.get(args[i]);
				param.from = args[i];
				if (kind != null && Types.isUnknown(param.kind))
					param.kind = param.opt ? Types.nullable(kind) : kind;
			}
		return made;
	}

	/**
	 * @param type A script's class.
	 * @return What it declares.
	 */
	public function shapeOf(type:ScriptedClass):Shape {
		var known:Null<Shape> = shapes.get(type.path);
		if (known != null && known.type == type)
			return known;

		var above:Dynamic = type.extending;
		var made:Shape = new Shape(type, pathOf(type), null, above is ScriptedClass ? shapeOf(cast above) : null);
		shapes.set(type.path, made);
		return made;
	}

	/**
	 * @param type An abstract.
	 * @return What it says about its values.
	 */
	public function rulesOf(type:ScriptedAbstract):Rules {
		var shape:Shape = shapeOfAbstract(type);
		var known:Null<Rules> = rules.get(type.path);
		if (known != null && known.shape == shape)
			return known;

		var made:Rules = new Rules(shape);
		rules.set(type.path, made);
		return made;
	}

	/**
	 * @param type An abstract.
	 * @return What it declares.
	 */
	public function shapeOfAbstract(type:ScriptedAbstract):Shape {
		if (Abstracts.owns(type))
			library.set(type.path, type);

		var known:Null<Shape> = shapes.get(type.path);
		if (known != null && known.of == type)
			return known;

		var made:Shape = new Shape(type.impl, type.path, type, null);
		shapes.set(type.path, made);
		return made;
	}

	/**
	 * @param type A script's class.
	 * @return What the compiled class is called. The fields of a module have a path of their own there.
	 */
	public static function pathOf(type:ScriptedClass):String {
		return (type.module != null && type.module.moduleFields == type) ? TypeTools.pathToString(type.name, type.module.pack) : type.path;
	}

	/**
	 * @param type A type of a script or of the host.
	 * @return The name it has in what comes out.
	 */
	public static function nameOf(type:Dynamic):String {
		if (type is IScriptedType && Abstracts.owns(cast type))
			return '@' + LIBRARY.join('.') + '.' + (cast type : IScriptedType).path;
		if (type is ScriptedClass)
			return '@' + pathOf(cast type);
		if (type is IScriptedType)
			return '@' + (cast type : IScriptedType).path;

		var path:Null<String> = TypeTools.pathOf(type);
		if (path == null)
			throw new Unsupported('a type with no name');

		if (standIns == null) {
			standIns = [];
			for (stood => by in Config.typeProxy) {
				var name:Null<String> = Type.getClassName(by);
				if (name != null)
					standIns.set(name, stood);
			}
		}

		return '@' + (standIns.get(path) ?? path);
	}

	/**
	 * @param holder The class that declares a variable.
	 * @param field The variable.
	 * @return What it holds.
	 */
	public function held(holder:Shape, field:FieldDecl):Kind {
		return switch (field.kind) {
			case KFunction(fn): KCallable(parameters(fn.args, holder.scope), gives(holder, field));
			case KVar(v) if (v.type != null):
				var kind:Kind = Types.kindOf(v.type, holder.scope);
				loose.exists(holder.path + ' ' + field.name) ? Types.loosened(kind) : kind;
			case KVar(v): taught.get(v) ?? ask(holder, field, function(_):Kind {
					var kind:Kind = ofAbstract(holder, field) ?? (v.expr == null ? KUnknown : new Body(this, holder, field.access.contains(AStatic), field.name).kindOf(v.expr));
					var world:Null<Environment> = holder.scope.environment;
					return ScriptedClass.isConstantField(field) ? kind
						: Types.holding(Types.kept(kind), world == null ? 0 : world.nothings().at(Nulled.key(holder.type, field.name)));
				});
		}
	}

	/** @return What a variable without a type holds where the rest of the script tells that it is a value of an abstract, or something made of those, or null. */
	function ofAbstract(holder:Shape, field:FieldDecl):Null<Kind> {
		var t:Null<CType> = Shapes.any ? holder.origin.inside(holder.type, field.name) : null;
		var kind:Kind = t == null ? KUnknown : Types.kindOf(t, holder.scope);
		return Types.holdsAbstract(kind) && !Types.isOpen(kind) && !Types.holdsOpen(kind) ? kind : null;
	}

	/**
	 * @param holder The class that declares a function.
	 * @param field The function.
	 * @return What is written about what it answers, or null. For an accessor that is the type of its property.
	 */
	public function written(holder:Shape, field:FieldDecl):Null<Kind> {
		return switch (field.kind) {
			case KVar(_): null;
			case KFunction(fn):
				if (fn.ret != null)
					return Types.kindOf(fn.ret, holder.scope);

				var name:String = field.name;
				if (!StringTools.startsWith(name, 'get_') && !StringTools.startsWith(name, 'set_'))
					return null;

				var property:Null<FieldDecl> = (field.access.contains(AStatic) ? holder.statics : holder.members).get(name.substr(4));
				switch (property?.kind) {
					case KVar(v) if (v.type != null && (name.charCodeAt(0) == 'g'.code ? v.get : v.set) == name.substr(0, 3)): Types.kindOf(v.type, holder.scope);
					case _: null;
				}
		}
	}

	/**
	 * @param holder The class that declares a function.
	 * @param field The function.
	 * @return Whether what it answers is that in any case.
	 */
	public inline function isGiven(holder:Shape, field:FieldDecl):Bool {
		return written(holder, field) != null;
	}

	/**
	 * @param holder The class that declares a function.
	 * @param field The function.
	 * @return What it answers.
	 */
	public function gives(holder:Shape, field:FieldDecl):Kind {
		return switch (field.kind) {
			case KVar(_): KUnknown;
			case KFunction(fn):
				written(holder, field) ?? (fn.expr == null ? KUnknown : ask(holder, field, function(slot:Slot):Kind {
					var body:Body = new Body(this, holder, field.access.contains(AStatic), field.name);
					body.asked = slot;
					body.open(fn);
					return body.answerOf(fn);
				}));
		}
	}

	/**
	 * Works something out once. Where it needs to be known for that itself, it is what the function has answered up to there, as
	 * in Haxe, and what was found out by the way without knowing it is worked out again when it is asked for later.
	 */
	function ask(holder:Shape, field:FieldDecl, work:Slot->Kind):Kind {
		var key:String = holder.path + ' ' + field.name;
		var known:Null<Kind> = found.get(key);
		if (known != null)
			return isCircular ? Types.settled(known) : known;

		var open:Null<Slot> = asking.get(key);
		if (open != null) {
			isCircular = true;
			return open.answer();
		}

		var slot:Slot = new Slot();
		var mark:Int = recent.length;
		var answer:Kind = KUnknown;
		asking.set(key, slot);
		depth++;
		for (count in 1...TRIES + 1) {
			var isRead:Bool = true;
			answer = try work(slot) catch (e:Unsupported) {
				isRead = false;
				KUnknown;
			}
			if (!slot.isGiven || slot.kind == KUnknown || isRead && (slot.kind == null || Types.equal(slot.kind, answer, true) != No))
				break;
			while (recent.length > mark)
				found.remove(recent.pop());
			slot.close(isRead && count == 1 ? answer : KUnknown);
		}
		slot.close(answer);
		answer = Types.settled(answer);
		depth--;
		asking.remove(key);
		found.set(key, answer);

		if (depth > 0) {
			recent.push(key);
			return answer;
		}

		if (isCircular)
			for (one in recent) {
				var kind:Kind = Types.settled(found.get(one));
				Types.isVague(kind) ? found.remove(one) : found.set(one, kind);
			}
		recent = [];
		isCircular = false;
		return answer;
	}

	/** Tells those who interpret a module beside the compiled ones what members without a written type hold and answer. */
	public function tell():Void {
		for (shape in [for (known in shapes) known])
			for (field in shape.type.decl.fields) {
				var kind:Kind = switch (field.kind) {
					case KVar(v) if (v.type == null): held(shape, field);
					case KFunction(fn) if (fn.ret == null && field.name != 'new'): gives(shape, field);
					case _: KUnknown;
				}
				if (!Types.isUnknown(kind))
					Border.tell(shape.type, field.name, Types.told(kind));
			}
	}

}
#end
