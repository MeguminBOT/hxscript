package hxscript.macro;

import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Type;

/**
 * The function types a script's function can be turned into on HashLink, where only a type written in the code can be cast
 * to.
 *
 * Each goes by its signature: a letter for how every argument is passed, a colon and the letter of the result.
 */
class Closures {
	/** What stands in place of a signature for a function that is handed an optional number by reference. */
	public static inline var REFERRING:String = '?';

	#if macro
	/** What stands for each letter. */
	static final KINDS:Map<String, ComplexType> = [
		'v' => macro :Void,
		'i' => macro :Int,
		'f' => macro :Float,
		's' => macro :Single,
		'b' => macro :Bool,
		't' => macro :String,
		'd' => macro :Dynamic
	];

	/** The letter of a type there is no cast for. */
	static inline var NONE:String = '?';

	/** @return Every list of arguments a type is made for: any up to two, and more of the same kind each. */
	static function lists():Array<String> {
		var kinds:Array<String> = ['i', 'f', 'b', 'd'];
		var all:Array<String> = ['', 's', 'ss'].concat(kinds);

		for (first in kinds)
			for (second in kinds)
				all.push(first + second);

		for (kind in ['i', 'f', 'd'])
			for (count in 3...6)
				all.push([for (_ in 0...count) kind].join(''));

		return all;
	}

	/**
	 * @param signature The expression answering the signature.
	 * @param make What to answer for a type.
	 * @return A switch over every signature, null for any other.
	 */
	static function choose(signature:Expr, make:ComplexType->Expr):Expr {
		var cases:Array<Case> = [];

		for (taken in lists()) {
			for (returned in KINDS.keys()) {
				var type:ComplexType = TFunction([for (i in 0...taken.length) KINDS[taken.charAt(i)]], KINDS[returned]);
				cases.push({values: [macro $v{taken + ':' + returned}], expr: make(type)});
			}
		}

		return {expr: ESwitch(signature, cases, macro null), pos: Context.currentPos()};
	}

	/**
	 * @param type The type of a field.
	 * @return The signature of the functions in it when it is an array of functions, or a rest argument of them, null for
	 *         anything else.
	 */
	public static function listed(type:Type):Null<String> {
		return switch (Context.follow(type)) {
			case TInst(_.get() => {name: 'Array', pack: []}, [element]) | TAbstract(_.get() => {name: 'Rest', pack: ['haxe']}, [element]):
				switch (Context.follow(element)) {
					case TFun(args, result):
						[for (arg in args) arg.opt ? 'd' : letterOf(arg.t, false)].join('') + ':' + letterOf(result, true);
					case _:
						null;
				}
			case _:
				null;
		}
	}

	/** @return Whether a type is one of functions with an optional number, which HashLink hands over by reference. */
	public static function isReferring(type:Type):Bool {
		return switch (Context.follow(type)) {
			case TFun(args, _): Lambda.exists(args, arg -> arg.opt && !isNull(arg.t) && 'ifsb'.indexOf(letterOf(arg.t, false)) >= 0);
			case TAbstract(_.get() => {name: 'Null', pack: []}, [inner]): isReferring(inner);
			case _: false;
		}
	}

	/** @return Whether a type is written as `Null`, which is an object and no reference. */
	static function isNull(type:Type):Bool {
		return Context.follow(type).match(TAbstract(_.get() => {name: 'Null', pack: []}, _));
	}

	/**
	 * @param type What a function takes or returns.
	 * @param returned Whether it returns it: what a script gives back is not yet an array, a structure or a function of
	 *                 the type the host reads it as, while the host's own pass as the objects they are.
	 * @return Its letter.
	 */
	static function letterOf(type:Type, returned:Bool):String {
		switch (Context.follow(type)) {
			case TAbstract(_.get() => {name: 'Null', pack: []}, _):
				return 'd';
			case _:
		}

		return switch (Context.followWithAbstracts(type)) {
			case TAbstract(_.get() => {name: 'Void'}, _): 'v';
			case TAbstract(_.get() => {name: 'Int' | 'UInt'}, _): 'i';
			case TAbstract(_.get() => {name: 'Float'}, _): 'f';
			case TAbstract(_.get() => {name: 'Single' | 'F32'}, _): 's';
			case TAbstract(_.get() => {name: 'Bool'}, _): 'b';
			case TAbstract(_, _): NONE;
			case TInst(_.get() => {name: 'String', pack: []}, _): returned ? 't' : 'd';
			case TInst(_.get() => {name: 'Array', pack: []}, _) | TAnonymous(_) | TFun(_, _): returned ? NONE : 'd';
			case _: 'd';
		}
	}
	#end

	/**
	 * @param signature The signature.
	 * @param fun The function, a `Dynamic`.
	 * @return An expression turning it into a function of that type, or null when there is none for it.
	 */
	public static macro function typed(signature:ExprOf<String>, fun:ExprOf<Dynamic>):ExprOf<Dynamic> {
		return choose(signature, (type:ComplexType) -> macro($fun : $type));
	}

	/**
	 * @param signature The signature.
	 * @return An expression answering HashLink's own description of that type, or null when there is none for it.
	 */
	public static macro function described(signature:ExprOf<String>):Expr {
		return choose(signature, (type:ComplexType) -> macro hl.Type.get((null : $type)));
	}
}
