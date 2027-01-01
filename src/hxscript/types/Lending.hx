package hxscript.types;

import haxe.Constraints.IMap;
import hxscript.proxy.MetaProxy;
import hxscript.proxy.ReflectProxy;
import hxscript.proxy.StdProxy;
import hxscript.proxy.TypeProxy;

/**
 * Gives the host a class for each class of an interpreted script: where it makes objects by one, as in `group.recycle(Bullet)`,
 * asks whether something is of it, or asks for the class of an object.
 */
@:keep
@:access(hxscript.types.IScriptedInstance)
@:access(hxscript.types.ScriptedClass)
#if (cpp && !cppia)
@:cppFileCode('
namespace {
class ScriptClass_obj : public ::hx::Class_obj
{
public:
	::Dynamic of;
	::hx::Class above;

	inline void *operator new(size_t inSize) { return ::hx::InternalNew(inSize, true); }
	void operator delete(void *) { }

	ScriptClass_obj(::Dynamic inOf, ::String inPath, ::hx::Class inAbove, ::Dynamic inTags) : of(inOf), above(inAbove)
	{
		mName = inPath;
		__meta__ = inTags;
		mSuper = above.mPtr ? &above : 0;
		mCanCast = 0;
		mConstructArgs = 0;
		mConstructEmpty = 0;
		mConstructEnum = 0;
		mGetStaticField = 0;
		mSetStaticField = 0;
		mMarkFunc = 0;
		#ifdef HXCPP_VISIT_ALLOCS
		mVisitFunc = 0;
		#endif
		#ifdef HXCPP_SCRIPTABLE
		mMemberStorageInfo = 0;
		mStaticStorageInfo = 0;
		#endif
		#if defined(HXCPP_GC_MOVING) || defined(HXCPP_GC_DEBUG_ALWAYS_MOVE)
		__hxcpp_add_member_finalizer(this, (_hx_member_finalizer)&ScriptClass_obj::stay, true);
		#endif
	}

	void stay() { }

	static inline ::hxscript::types::Lending asked() { return ::hxscript::types::Lending_obj::self; }

	void __Mark(::hx::MarkContext *__inCtx)
	{
		HX_MARK_MEMBER(of);
		HX_MARK_MEMBER(above);
		HX_MARK_MEMBER(mName);
		HX_MARK_MEMBER(__meta__);
	}

	#ifdef HXCPP_VISIT_ALLOCS
	void __Visit(::hx::VisitContext *__inCtx)
	{
		HX_VISIT_MEMBER(of);
		HX_VISIT_MEMBER(above);
		HX_VISIT_MEMBER(mName);
		HX_VISIT_MEMBER(__meta__);
	}
	#endif

	::Dynamic ConstructEmpty() { return asked()->makeEmpty(of); }
	::Dynamic ConstructArgs(::hx::DynamicArray inArgs) { return asked()->make(of, inArgs); }
	bool VCanCast(::hx::Object *inPtr) { return asked()->isOf(of, ::Dynamic(inPtr)); }
	::Array< ::String > GetInstanceFields() { return asked()->members(of); }
	::Array< ::String > GetClassFields() { return asked()->statics(of); }
	bool __HasField(const ::String &inName) { return asked()->has(of, inName); }

	::hx::Val __Field(const ::String &inName, ::hx::PropertyAccess inCallProp)
	{
		if (inName == HX_CSTRING("__meta__")) return __meta__;
		return asked()->read(of, inName, inCallProp == ::hx::paccAlways);
	}

	::hx::Val __SetField(const ::String &inName, const ::hx::Val &inValue, ::hx::PropertyAccess inCallProp)
	{
		return asked()->write(of, inName, ::Dynamic(inValue), inCallProp == ::hx::paccAlways);
	}

	static ::hx::Class made(::Dynamic inOf, ::String inPath, ::Dynamic inAbove, ::Dynamic inTags)
	{
		return ::hx::Class((::hx::Class_obj *)new ScriptClass_obj(inOf, inPath, inAbove, inTags));
	}

	static ::Dynamic meant(::Dynamic inValue)
	{
		ScriptClass_obj *type = dynamic_cast< ScriptClass_obj * >(inValue.mPtr);
		return type ? type->of : inValue;
	}
};
}
')
#end
class Lending #if hl implements LentClass.Lender #end {
	/** What the host asks. */
	static var self:Null<Lending> = null;

	/** Whether the host was handed a class of a script. */
	static var isUsed:Bool = false;

	#if hl
	/** Whether the objects of a class of the host are those of interpreted scripts, for the classes asked about so far. */
	var bridges(default, never):haxe.ds.ObjectMap<Dynamic, Bool> = new haxe.ds.ObjectMap();
	#end

	function new() {}

	/** Lets the host ask, which it does not have to while there is no class of a script. */
	public static function start():Void {
		if (self != null)
			return;
		self = new Lending();
		#if hl
		LentClass.lender = self;
		#end
	}

	/**
	 * @param type A class of a script.
	 * @return The one the host has for it: what was compiled from it, or one that stands for it while it is interpreted. Null
	 *         where the target has none.
	 */
	public static function lend(type:ScriptedClass):Null<Class<Dynamic>> {
		#if (hxscript_cppia || hxscript_hl)
		var home:Null<Class<Dynamic>> = type.standIn();
		if (home != null)
			return home;
		#end
		#if ((cpp && !cppia) || hl)
		if (type.lent == null) {
			isUsed = true;
			#if hl
			type.lent = cast new LentClass(type, type.path, cast type.instanceClass, tags(type));
			#else
			type.lent = untyped __cpp__('ScriptClass_obj::made({0}, {1}, {2}, {3})', type, type.path, self.above(type), tags(type));
			#end
		}
		return type.lent;
		#else
		return null;
		#end
	}

	/**
	 * @param v A value.
	 * @param other What is handed on where the host has no class for that, or null for the value itself.
	 * @return What the host is handed where it takes a class: the one it has for a script's, or the value itself.
	 */
	public static function given(v:Dynamic, ?other:Dynamic):Dynamic {
		var lent:Null<Class<Dynamic>> = v is ScriptedClass ? lend(cast v) : null;
		return lent != null ? (lent : Dynamic) : other == null ? v : other;
	}

	/** @return A list or a map the host takes, with the classes it has for those of scripts in it. */
	public static function filled(held:Dynamic):Dynamic {
		if (held is Array) {
			var list:Array<Dynamic> = held;
			for (i in 0...list.length)
				if (list[i] is ScriptedClass)
					list[i] = given(list[i]);
		} else if (held is IMap) {
			var map:IMap<Dynamic, Dynamic> = held;
			for (key in [for (key in map.keys()) key])
				if (map.get(key) is ScriptedClass)
					map.set(key, given(map.get(key)));
		}
		return held;
	}

	/** @return A class of a script the way a list or a map of classes has it, or takes it. */
	public static function within(held:Dynamic, type:ScriptedClass):Dynamic {
		return held is Array && (held : Array<Dynamic>).contains(type) ? type : given(type);
	}

	/** @return The class of a script that a value the host had stands for, or the value itself. */
	public static inline function back(v:Dynamic):Dynamic {
		return isUsed ? meant(v) : v;
	}

	/** See `back`. */
	static function meant(v:Dynamic):Dynamic {
		#if hl
		return v is LentClass ? (cast v : LentClass).of : v;
		#elseif (cpp && !cppia)
		return untyped __cpp__('ScriptClass_obj::meant({0})', v);
		#else
		return v;
		#end
	}

	/** @return Whether two values that are not the same are one class of a script, as it has it and as the host does. */
	public static inline function areOne(a:Dynamic, b:Dynamic):Bool {
		return isUsed && isOne(a, b);
	}

	/** See `areOne`. */
	static function isOne(a:Dynamic, b:Dynamic):Bool {
		var type:Dynamic = meant(a);
		return type is ScriptedClass && type == meant(b);
	}

	/** Has a class made from one of a script tell the host what that is tagged with. */
	public static function mark(made:Class<Dynamic>, type:ScriptedClass):Void {
		var all:Dynamic = tags(type);
		if (all == null)
			return;
		#if hl
		(cast made : hl.BaseType.Class).__meta__ = all;
		#elseif (cpp && !cppia)
		untyped __cpp__('{0}->__meta__ = {1}', made, all);
		#end
	}

	/**
	 * @param type The class an object is of.
	 * @param o The object.
	 * @return The class the host is told of, which is another one for what the interpreter made.
	 */
	public #if cpp static #end function told(type:Dynamic, o:Dynamic):Dynamic {
		#if hl
		var isBridge:Null<Bool> = bridges.get(type);
		if (isBridge == null) {
			isBridge = o is IScriptedInstance;
			bridges.set(type, isBridge);
		}
		if (!isBridge)
			return type;
		#end

		var base:Null<ScriptedClass> = (cast o : IScriptedInstance).__base;
		return base == null ? type : given(base, type);
	}

	/** @return What a class is tagged with, the way a class of the host holds that, or null. */
	static function tags(type:ScriptedClass):Dynamic {
		var own:Dynamic = MetaProxy.getType(type);
		var fields:Dynamic = MetaProxy.getFields(type);
		var statics:Dynamic = MetaProxy.getStatics(type);
		return Lambda.exists([own, fields, statics], held -> Reflect.fields(held).length > 0) ? {obj: own, fields: fields, statics: statics} : null;
	}

	/** @return Whether a value is an object of a class or of one that extends it. */
	public function isOf(type:Dynamic, v:Dynamic):Bool {
		return StdProxy.isOfType(v, type);
	}

	/** @return What a class extends, or null. */
	public function above(type:Dynamic):Dynamic {
		var over:Dynamic = (cast type : ScriptedClass).extending;
		return over is ScriptedClass ? lend(cast over) : over == null ? null : Type.getSuperClass(over);
	}

	/** @return An object its constructor has run for. */
	public function make(type:Dynamic, args:Dynamic):Dynamic {
		return (cast type : ScriptedClass).typeCreateInstance((args : Array<Dynamic>).copy());
	}

	/** @return An object no constructor has run for. */
	public function makeEmpty(type:Dynamic):Dynamic {
		return (cast type : ScriptedClass).typeCreateEmptyInstance();
	}

	/** @return The names of what its objects have. */
	public function members(type:Dynamic):Array<String> {
		return TypeProxy.getInstanceFields(type);
	}

	/** @return The names of its statics. */
	public function statics(type:Dynamic):Array<String> {
		return TypeProxy.getClassFields(type);
	}

	/** @return Whether it has a static. */
	public function has(type:Dynamic, name:String):Bool {
		return statics(type).contains(name);
	}

	/**
	 * @param type A class of a script.
	 * @param name One of its statics.
	 * @param isAsked Whether a getter answers for it.
	 * @return What it holds, or null.
	 */
	public function read(type:Dynamic, name:String, isAsked:Bool):Dynamic {
		return AbstractTools.opened(isAsked ? ReflectProxy.getProperty(type, name) : ReflectProxy.field(type, name));
	}

	/** Gives a static a value, through its setter where that is asked, and returns it. */
	public function write(type:Dynamic, name:String, v:Dynamic, isAsked:Bool):Dynamic {
		isAsked ? ReflectProxy.setProperty(type, name, v) : ReflectProxy.setField(type, name, v);
		return v;
	}
}
