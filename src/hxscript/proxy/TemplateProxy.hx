package hxscript.proxy;

import haxe.Template;
import hxscript.types.AbstractTools;

/** Stands in for `haxe.Template`, which looks for a name in what an object is made of in the host. */
@:keep
class TemplateProxy extends Template {
	/** `haxe.Template.globals`. */
	public static var globals(get, set):Dynamic;

	static function get_globals():Dynamic {
		return Template.globals;
	}

	static function set_globals(v:Dynamic):Dynamic {
		return Template.globals = v;
	}

	override function resolve(v:String):Dynamic {
		if (v == '__current__')
			return context;

		if (has(context, v))
			return AbstractTools.underlying(ReflectProxy.getProperty(context, v));

		for (outer in stack)
			if (has(outer, v))
				return AbstractTools.underlying(ReflectProxy.getProperty(outer, v));

		return Reflect.field(Template.globals, v);
	}

	/** @return Whether an object has something under a name, a property without a variable of its own included. */
	static function has(o:Dynamic, v:String):Bool {
		return ReflectProxy.isObject(o) && (ReflectProxy.getProperty(o, v) != null || ReflectProxy.hasField(o, v));
	}
}
