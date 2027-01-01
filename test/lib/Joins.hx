#if macro
import haxe.macro.Context;
import haxe.macro.Expr.Position;
import haxe.macro.Type;
import haxe.macro.TypedExprTools;

/**
 * Looks for places where the library means to hand on whatever something is, and Haxe makes it one of a class first:
 * `box ?? value` is of the class of `box` when `value` is a `Dynamic`. HashLink raises there for any other value, hxcpp
 * gives null.
 */
class Joins {
	/** What has been looked at. */
	static var seen:Map<String, Bool> = [];

	/** The places found, each once. */
	static var found:Map<String, Position> = [];

	/** Looks through the library when all is typed, and stops the build when it finds one. */
	public static function check():Void {
		Context.onAfterTyping(function(types:Array<ModuleType>):Void {
			for (type in types)
				switch (type) {
					case TClassDecl(_.get() => c) if (c.pack[0] == 'hxscript'): lookInto(c);
					case _:
				}
			if ([for (_ in found) 1].length > 0) {
				for (what => pos in found)
					Context.warning('$what: a value of any type becomes one of that class here', pos);
				Context.error('The library makes values another type where it hands on whatever they are', Context.currentPos());
			}
			prove();
		});
	}

	/** Has the check find what is wrong in `JoinsSample`, and stops the build when it does not. */
	static function prove():Void {
		if (seen.exists('JoinsSample'))
			return;

		switch (Context.getType('Joins.JoinsSample')) {
			case TInst(_.get() => c, _):
				var before:Map<String, Position> = found;
				found = [];
				lookInto(c);
				var names:Array<String> = [for (name in found.keys()) name.split(' ')[0].split('.').pop()];
				names.sort(Reflect.compare);
				found = before;
				if (names.join(' ') != JoinsSample.WRONG)
					Context.error('The check for joined types is blind: it finds "${names.join(' ')}" in its sample', c.pos);
			case _:
		}
	}

	static function lookInto(c:ClassType):Void {
		var path:String = c.pack.concat([c.name]).join('.');
		if (seen.exists(path))
			return;

		seen.set(path, true);
		for (field in c.fields.get().concat(c.statics.get()))
			look(field.expr(), null, null, '$path.${field.name}');
		if (c.constructor != null)
			look(c.constructor.get().expr(), null, null, '$path.new');
	}

	/**
	 * @param e What to look through.
	 * @param into The type of the place its value goes to, or null when that does not matter.
	 * @param answers The type the function around answers.
	 * @param where Its name.
	 */
	static function look(e:Null<TypedExpr>, into:Null<Type>, answers:Null<Type>, where:String):Void {
		if (e == null)
			return;

		inline function each(list:Array<TypedExpr>, of:Int->Null<Type>):Void
			for (i => part in list)
				look(part, of(i), answers, where);

		switch (e.expr) {
			case TIf(test, yes, no) if (no != null):
				look(test, null, answers, where);
				choose(e, [yes, no], into, answers, where);
			case TSwitch(of, cases, other):
				look(of, null, answers, where);
				choose(e, [for (one in cases) one.expr].concat(other == null ? [] : [other]), into, answers, where);
			case TTry(body, catches):
				choose(e, [body].concat([for (one in catches) one.expr]), into, answers, where);
			case TParenthesis(inner) | TMeta(_, inner):
				look(inner, into, answers, where);
			case TCast(inner, null):
				look(inner, e.t, answers, where);
			case TBlock(list):
				each(list, i -> i == list.length - 1 ? into : null);
			case TFunction(f):
				look(f.expr, null, f.t, where);
			case TReturn(inner):
				look(inner, answers, answers, where);
			case TVar(v, init):
				look(init, v.t, answers, where);
			case TBinop(OpAssign, target, v):
				look(target, null, answers, where);
				look(v, target.t, answers, where);
			case TCall(callee, args):
				look(callee, null, answers, where);
				var takes:Array<{t:Type}> = switch (Context.follow(callee.t)) {
					case TFun(list, _): [for (arg in list) {t: arg.t}];
					case _: [];
				}
				each(args, i -> takes[i]?.t);
			case TNew(_.get() => c, params, args):
				var takes:Array<{t:Type}> = switch (c.constructor == null ? null : Context.follow(c.constructor.get().type)) {
					case TFun(list, _): [for (arg in list) {t: haxe.macro.TypeTools.applyTypeParameters(arg.t, c.params, params)}];
					case _: [];
				}
				each(args, i -> takes[i]?.t);
			case TArrayDecl(list):
				var of:Null<Type> = switch (Context.follow(e.t)) {
					case TInst(_, [one]): one;
					case _: null;
				}
				each(list, i -> of);
			case TObjectDecl(fields):
				var of:Array<ClassField> = switch (Context.follow(e.t)) {
					case TAnonymous(_.get() => shape): shape.fields;
					case _: [];
				}
				for (field in fields)
					look(field.expr, Lambda.find(of, one -> one.name == field.name)?.type, answers, where);
			case _:
				TypedExprTools.iter(e, part -> look(part, null, answers, where));
		}
	}

	/** Looks at something that is one of several, and notes it when one of them is of any type, the whole of a class, and the place takes anything. */
	static function choose(e:TypedExpr, ways:Array<TypedExpr>, into:Null<Type>, answers:Null<Type>, where:String):Void {
		if (into != null && isAnything(into) && isOfClass(e.t))
			for (way in ways)
				if (isAnything(way.t) && !isLeaving(way))
					found.set('$where becomes ${haxe.macro.TypeTools.toString(e.t)}', way.pos);

		for (way in ways)
			look(way, into == null ? null : e.t, answers, where);
	}

	static function isAnything(t:Type):Bool {
		return Context.follow(t).match(TDynamic(null));
	}

	static function isOfClass(t:Type):Bool {
		return switch (Context.follow(t)) {
			case TInst(_.get().kind => KTypeParameter(_), _): false;
			case TInst(_, _) | TEnum(_, _) | TAnonymous(_) | TFun(_, _): true;
			case TAbstract(_.get() => {name: 'Null'}, [inner]): isOfClass(inner);
			case TAbstract(_.get() => {name: name}, _): name != 'Void';
			case _: false;
		}
	}

	/** @return Whether an expression gives no value of its own: null, or it leaves. */
	static function isLeaving(e:TypedExpr):Bool {
		return switch (e.expr) {
			case TConst(TNull) | TThrow(_) | TReturn(_) | TBreak | TContinue: true;
			case TParenthesis(inner) | TMeta(_, inner) | TCast(inner, null): isLeaving(inner);
			case TBlock(list): list.length > 0 && isLeaving(list[list.length - 1]);
			case _: false;
		}
	}
}
#end

/** What `Joins` has to find, and what it may not. */
class JoinsSample {
	/** The functions in which it goes wrong. */
	public static inline final WRONG:String = 'answered assigned given inAList inAStructure kept made';

	var held:Dynamic;

	function new(v:Dynamic)
		held = v;

	static function take(v:Dynamic):Dynamic
		return v;

	static function answered(box:Null<JoinsSample>, v:Dynamic):Dynamic
		return box ?? v;

	static function given(box:Null<JoinsSample>, v:Dynamic):Dynamic
		return take(box ?? v);

	static function made(box:Null<JoinsSample>, v:Dynamic):JoinsSample
		return new JoinsSample(box ?? v);

	static function kept(box:Null<JoinsSample>, v:Dynamic):Void {
		var any:Dynamic = box ?? v;
		take(any);
	}

	static function assigned(box:Null<JoinsSample>, v:Dynamic):Void {
		box.held = box ?? v;
	}

	static function inAList(box:Null<JoinsSample>, v:Dynamic):Array<Dynamic>
		return [box ?? v, 1];

	static function inAStructure(box:Null<JoinsSample>, v:Dynamic):{held:Dynamic}
		return {held: box ?? v};

	static function asItIs(box:Null<JoinsSample>, v:Dynamic):Dynamic
		return take((box : Dynamic) ?? v);

	static function chosen(box:Null<JoinsSample>, v:Dynamic):Dynamic
		return take(box != null ? (box : Dynamic) : v);

	static function wanted(box:Null<JoinsSample>, v:Dynamic):JoinsSample
		return box ?? v;

	static function orNull(box:Null<JoinsSample>, v:Dynamic):Dynamic
		return take(v == null ? null : box);
}
