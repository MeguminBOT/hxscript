package hxscript.types;

#if (hxscript_cppia || hxscript_hl)
import haxe.Constraints.IMap;
import haxe.ds.ObjectMap;
import hxscript.Module;
import hxscript.runtime.Variable;
import hxscript.syntax.Expr;

/**
 * Gives statics of classes that stay interpreted their first value again, where it holds something of a class that was
 * compiled since.
 *
 * A world has started when it is compiled, so such a static may hold an object of the interpreted form of that class, or
 * a list one of its statics held. The compiled class starts with values of its own, and what is left of the other form
 * would be a stranger to it.
 */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedEnumValue)
@:access(hxscript.types.IScriptedInstance)
class Renewal {
	/** The world. */
	var world:Environment;

	/** What the statics of the compiled classes held before, and everything that was in it. */
	var held:ObjectMap<Dynamic, Bool> = new ObjectMap();

	function new(world:Environment) {
		this.world = world;
	}

	/** @param world A world some classes of which were compiled just now. */
	public static function run(world:Environment):Void {
		var all:Array<ScriptedClass> = [];
		for (module in world.modules) {
			for (type in module.types)
				if (type is ScriptedClass)
					all.push(cast type);
				else if (type is ScriptedAbstract)
					all.push((cast type : ScriptedAbstract).impl);
			if (module.moduleFields != null)
				all.push(module.moduleFields);
		}

		new Renewal(world).renew(all.filter(type -> world.compiled.exists(type.path)), all.filter(type -> !world.compiled.exists(type.path)));
	}

	function renew(compiled:Array<ScriptedClass>, interpreted:Array<ScriptedClass>):Void {
		if (compiled.length == 0)
			return;

		var late:Array<{type:ScriptedClass, field:FieldDecl, v:VarDecl, at:Int}> = [];
		for (type in interpreted)
			for (field in type.decl.fields)
				switch (field.kind) {
					case KVar(v) if (field.access.contains(AStatic) && v.expr != null && isFirst(type, field.name)):
						late.push({type: type, field: field, v: v, at: type.ranks.get(field.name)});
					case _:
				}
		if (late.length == 0)
			return;

		for (type in compiled)
			if (type.__vars != null)
				for (variable in type.__vars)
					isStrange(variable.r, held);

		late.sort((a, b) -> a.at - b.at);
		for (one in late)
			if (isStrange(one.type.__vars.get(one.field.name).r, null))
				one.type.startStatic(world, one.field, one.v);
	}

	/** @return Whether a static holds something that has members, and still what it was given first. */
	static function isFirst(type:ScriptedClass, name:String):Bool {
		var variable:Null<Variable> = type.__vars?.get(name);
		return variable != null && variable.r != null && type.firsts.exists(name) && type.firsts.get(name) == variable.r;
	}

	/**
	 * Looks through a value and everything it holds.
	 *
	 * @param v The value.
	 * @param into Where to note what was met, or null to look for what is of a compiled class or was noted before.
	 * @return Whether there is some.
	 */
	function isStrange(v:Dynamic, into:Null<ObjectMap<Dynamic, Bool>>):Bool {
		var met:ObjectMap<Dynamic, Bool> = into ?? new ObjectMap();
		var left:Array<Dynamic> = [v];

		while (left.length > 0) {
			var one:Dynamic = AbstractTools.underlying(left.pop());
			if (one == null || one is String || one is Float || one is Bool || one is IScriptedType || TypeTools.isClass(one))
				continue;
			if (into == null && held.exists(one))
				return true;

			if (one is ScriptedEnumValue) {
				var made:ScriptedEnumValue = cast one;
				if (into == null && made.base != null && world.compiled.exists(made.base.path))
					return true;
				if (made.arguments != null)
					for (argument in made.arguments)
						left.push(argument);
				continue;
			}
			if (Reflect.isEnumValue(one)) {
				for (argument in Type.enumParameters(one))
					left.push(argument);
				continue;
			}

			if (met.exists(one))
				continue;

			if (one is IScriptedInstance) {
				var object:IScriptedInstance = cast one;
				var above:Dynamic = object.__base;
				while (above is ScriptedClass) {
					if (into == null && world.compiled.exists((cast above : ScriptedClass).path))
						return true;
					above = (cast above : ScriptedClass).extending;
				}
				met.set(one, true);
				if (object.__vars != null)
					for (variable in object.__vars)
						left.push(variable.r);
			} else if (one is Array) {
				met.set(one, true);
				for (element in (one : Array<Dynamic>))
					left.push(element);
			} else if (one is IMap) {
				met.set(one, true);
				for (key => value in (cast one : IMap<Dynamic, Dynamic>)) {
					left.push(key);
					left.push(value);
				}
			} else if (Reflect.isFunction(one)) {
				met.set(one, true);
			} else if (Type.getClass(one) == null && Reflect.isObject(one)) {
				met.set(one, true);
				for (name in Reflect.fields(one))
					left.push(Reflect.field(one, name));
			}
		}

		return false;
	}
}
#end
