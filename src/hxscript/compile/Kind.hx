package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.syntax.Expr;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;

/** What is known of a value while a module is made ready for a compiler. */
enum Kind {
	/** Nothing was written down about it, so only the value itself tells. */
	KUnknown;

	/** The script says that it may be anything: `Dynamic` or a bare `cast`. */
	KAny;

	/** Declared `Any`, which may hold anything as well. Haxe converts nothing into it and nothing out of it. */
	KSealed;

	/** The word `null`. */
	KNothing;

	/** No value. */
	KVoid;

	/** What comes of a `return`, a `throw` or the like: the place it was written in is never reached. */
	KNever;

	/** What only the first use tells of something that was made without saying it. */
	KOpen(slot:Slot);

	/** A whole number. */
	KInt;

	/** A number with a fraction. */
	KFloat;

	/** True or false. */
	KBool;

	/** A text. */
	KText;

	/** Something that may also be null, where `of` by itself may not be. */
	KNull(of:Kind);

	/** An array and what it holds. `fixed` tells that it also keeps its elements as that, as one with a written type does. */
	KArray(of:Kind, fixed:Bool);

	/** A map, by its keys and what it holds. */
	KMap(key:Kind, of:Kind);

	/** A function. */
	KCallable(takes:Array<Parameter>, gives:Kind);

	/** A structure, by the fields written down for it. */
	KStructure(shape:Structure);

	/** An instance of a script's class. */
	KClass(type:ScriptedClass, params:Array<Kind>);

	/** Something that implements a script's interface. */
	KInterface(type:ScriptedInterface, params:Array<Kind>);

	/** A value of a script's enum. */
	KEnum(type:ScriptedEnum, params:Array<Kind>);

	/** A value of an abstract, a script's or one of the standard library. */
	KAbstract(type:ScriptedAbstract, params:Array<Kind>);

	/** An instance of a class of the host, or a value of one of its enums. */
	KHost(path:String, params:Array<Kind>);

	/** A value of a type parameter nothing has been put in for, and the abstract that is constrained to, whose methods it has. */
	KParameter(name:String, ?by:Kind);

	/** A constant that is given for a type parameter. */
	KConstant(e:Expr);

	/** A type named as a value. */
	KType(type:Dynamic);

	/** What an untyped `catch` holds, beside the exception that `raised` names. */
	KCaught(raised:String);
}

/** One argument of a function. */
typedef Parameter = {
	/** Its name. */
	var name:String;

	/** What it takes. */
	var kind:Kind;

	/** Whether a call may leave it out. */
	var opt:Bool;

	/** Whether it takes all that is left. */
	var ?rest:Bool;

	/** What it is when it is left out. */
	var ?value:Expr;

	/** Its declaration in a script, when no type is written there. */
	var ?from:Argument;

	/** What the value it has when it is left out says about it, when no type is written there. */
	var ?hint:Kind;

	/** What the build wrote down of the type it has in the host, see `TypeInfo.ctorSkip`. */
	var ?key:String;

	/** Whether it is one of a function of the host, which makes a number or a truth value the one that is taken. */
	var ?isHosted:Bool;

	/** Whether what it is given is only stored, so that a script may give it anything, see `Convert.stored`. */
	var ?isKept:Bool;

	/** Whether nobody wrote its type, so that something out of `Dynamic` stays what it is there. */
	var ?isUnsaid:Bool;

	/** Whether it is a number or a truth value by what is written where the function goes, so that one it gets becomes that. */
	var ?isTold:Bool;
}
#end
