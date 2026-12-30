package hxscript.types;

import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;

using StringTools;

/** What a piece of a method does first. */
private enum abstract First(Int) {
	/** Nothing that has an effect, and nothing that needs the object. */
	var NOTHING = 0;

	/** It asks the object for something, which goes wrong where there is none. */
	var ASKS = 1;

	/** Something that does not need the object. */
	var ACTS = 2;
}

/**
 * Tells which inline methods do something where there is no object to call them on.
 *
 * Haxe writes an inline method into the place that calls it, so nothing asks the object for it. What stands in front of the dot may be
 * null then, and a method that begins with `this == null` answers.
 */
@:access(hxscript.types.ScriptedClass)
class Inlined {
	/** What is added to the name of such a method for the function that takes the object as its first argument. */
	public static inline final ALONE:String = '@alone';

	/** The names of the methods that may be such, once a class of a script has one. */
	public static var methods(default, null):Null<Map<String, Bool>> = null;

	/** The names of the variables that may have an accessor like that. */
	public static var variables(default, null):Map<String, Bool> = [];

	/** The class the method is declared in. */
	var type:ScriptedClass;

	/** The names that are arguments or local variables somewhere in the method. */
	var locals:Map<String, Bool> = [];

	/** The names of the methods that are being read. */
	var within:Array<String>;

	function new(type:ScriptedClass, within:Array<String>) {
		this.type = type;
		this.within = within;
	}

	/** Notes which names a class gives to such methods. */
	public static function note(type:ScriptedClass):Void {
		for (field in type.decl.fields) {
			if (!field.access.contains(AInline) || field.access.contains(AStatic) || !new Inlined(type, []).isAlone(field))
				continue;

			methods ??= [];
			methods.set(field.name, true);
			if (field.name.startsWith('get_') || field.name.startsWith('set_'))
				variables.set(field.name.substr(4), true);
		}
	}

	/**
	 * @param type The class that declares it.
	 * @param field A method.
	 * @return Whether it is inline and does something before it asks the object for anything, or never asks.
	 */
	public static function runsAlone(type:ScriptedClass, field:FieldDecl):Bool {
		return methods != null && methods.exists(field.name) && new Inlined(type, []).isAlone(field);
	}

	/**
	 * @param type A class.
	 * @param name The name of a member.
	 * @return The class that declares it for the objects of that one, and how, or null when no script does.
	 */
	public static function find(type:ScriptedClass, name:String):Null<{by:ScriptedClass, field:FieldDecl}> {
		var by:Dynamic = type;
		while (by is ScriptedClass) {
			for (field in (cast by : ScriptedClass).decl.fields)
				if (field.name == name && !field.access.contains(AStatic))
					return {by: by, field: field};
			by = (cast by : ScriptedClass).extending;
		}
		return null;
	}

	/** @return Whether a member is such a method. */
	function isAlone(field:FieldDecl):Bool {
		if (!field.access.contains(AInline) || field.access.contains(AStatic) || field.name == 'new' || within.contains(field.name))
			return false;

		switch (field.kind) {
			case KFunction(fn) if (fn.expr != null):
				for (arg in fn.args)
					locals.set(arg.name, true);
				if (!gather(fn.expr))
					return false;

				within.push(field.name);
				var isIt:Bool = first(fn.expr) != ASKS;
				within.pop();
				return isIt;
			case _:
				return false;
		}
	}

	/** Notes the names that are local somewhere. @return Whether there is nothing in it that a function without an object cannot do. */
	function gather(e:Expr):Bool {
		var isPossible:Bool = true;
		switch (e.e) {
			case EIdent('super'):
				return false;
			case EVar(name, _, _, _, _, _, isStatic):
				locals.set(name, true);
				isPossible = isStatic != true;
			case EFor(name, _, _):
				locals.set(name, true);
			case EFunction(args, _, name, _, _):
				if (name != null)
					locals.set(name, true);
				for (arg in args)
					locals.set(arg.name, true);
			case ETry(_, name, _, _, more):
				locals.set(name, true);
				for (one in more ?? [])
					locals.set(one.v, true);
			case ESwitch(_, cases, _):
				for (one in cases)
					for (value in one.values)
						names(value);
			case EForGen(it, _):
				names(it);
			case _:
		}

		ExprTools.iter(e, inner -> isPossible = gather(inner) && isPossible);
		return isPossible;
	}

	/** Notes every name in a pattern, or in front of what is walked. */
	function names(e:Expr):Void {
		switch (e.e) {
			case EIdent(name) if (name != 'this'):
				locals.set(name, true);
			case _:
				ExprTools.iter(e, names);
		}
	}

	/** @return What an expression does first. */
	function first(e:Null<Expr>):First {
		if (e == null)
			return NOTHING;

		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner) | ECheckType(inner, _) | ECast(inner, null) | EUnop(_, _, inner):
				first(inner);
			case EConst(_) | EFunction(_, _, _, _, _):
				NOTHING;
			case EIdent(name):
				locals.exists(name) ? NOTHING : name == 'this' || name == 'abstract' ? ACTS : read(name, true);
			case EField({e: EIdent('this')}, name, isSafe):
				isSafe == true ? ACTS : read(name, false);
			case EField(owner, _, _):
				then(first(owner), ACTS);
			case EBlock(list) | EArrayDecl(list):
				each(list);
			case EObject(fields):
				each([for (field in fields) field.e]);
			case EReturn(value):
				then(first(value), ACTS);
			case EVar(_, _, init, _, _, _, _):
				first(init);
			case EBinop('=', target, value):
				written(target, value);
			case EBinop('&&' | '||' | '??', a, _):
				then(first(a), ACTS);
			case EBinop(_, a, b):
				then(first(a), first(b));
			case ECall(callee, args):
				called(callee, args);
			case EArray(owner, at):
				then(then(first(owner), first(at)), ACTS);
			case EIf(cond, _, _) | ETernary(cond, _, _) | ESwitch(cond, _, _) | EWhile(cond, _) | EFor(_, cond, _):
				then(first(cond), ACTS);
			case _:
				ACTS;
		}
	}

	/** @return What comes first of two things that are done one after the other. */
	static inline function then(before:First, after:First):First {
		return before == NOTHING ? after : before;
	}

	/** @return What comes first of some. */
	function each(list:Array<Expr>):First {
		for (e in list) {
			var by:First = first(e);
			if (by != NOTHING)
				return by;
		}
		return NOTHING;
	}

	/** @return What reading a member does, which without `this` in front may also be the name of something else. */
	function read(name:String, isBare:Bool):First {
		var found:Null<{by:ScriptedClass, field:FieldDecl}> = find(type, name);
		if (found == null)
			return isBare ? NOTHING : ASKS;

		return switch (found.field.kind) {
			case KVar(v) if (v.get == 'get'): asks('get_$name');
			case KVar(_): ASKS;
			case KFunction(_): ACTS;
		}
	}

	/** @return What an assignment does first. */
	function written(target:Expr, value:Expr):First {
		return switch (target.e) {
			case EParent(inner) | EMeta(_, _, inner):
				written(inner, value);
			case EIdent(name) if (locals.exists(name)):
				first(value);
			case EIdent(name) | EField({e: EIdent('this')}, name, _):
				var found:Null<{by:ScriptedClass, field:FieldDecl}> = find(type, name);
				then(first(value), found == null ? ACTS : switch (found.field.kind) {
					case KVar(v) if (v.set == 'set'): asks('set_$name');
					case _: ASKS;
				});
			case EField(owner, _, _):
				then(then(first(owner), first(value)), ACTS);
			case EArray(owner, at):
				then(then(first(owner), first(at)), then(first(value), ACTS));
			case _:
				ACTS;
		}
	}

	/** @return What a call does first. */
	function called(callee:Expr, args:Array<Expr>):First {
		return switch (callee.e) {
			case EParent(inner):
				called(inner, args);
			case EIdent(name) | EField({e: EIdent('this')}, name, _) if (!locals.exists(name) || !callee.e.match(EIdent(_))):
				var found:Null<{by:ScriptedClass, field:FieldDecl}> = find(type, name);
				if (found == null)
					then(each(args), ACTS);
				else
					switch (found.field.kind) {
						case KFunction(_): then(each(args), asks(name));
						case KVar(_): then(read(name, false), ACTS);
					}
			case EField(owner, _, _):
				then(then(first(owner), each(args)), ACTS);
			case _:
				then(each(args), ACTS);
		}
	}

	/** @return What a call of a method of the object itself does. */
	function asks(name:String):First {
		var found:Null<{by:ScriptedClass, field:FieldDecl}> = find(type, name);
		if (found == null)
			return ACTS;
		return new Inlined(found.by, within).isAlone(found.field) ? ACTS : ASKS;
	}
}
