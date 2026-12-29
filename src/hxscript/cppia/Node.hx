package hxscript.cppia;

#if hxscript_cppia
/** What cppia takes the value of a written expression for, which decides how operators treat it. */
enum abstract Gives(Int) {
	/** Nothing, as a statement. */
	var GNothing = 0;

	/** An object, whatever it is. */
	var GObject = 1;

	/** A whole number. */
	var GInt = 2;

	/** A broken number. */
	var GFloat = 3;

	/** A text. */
	var GText = 4;

	/** Two texts put together: an object to cppia, but never null. */
	var GJoined = 5;

	/** A condition that stays one as an object. */
	var GBool = 6;

	/** A condition that is the number 0 or 1 as an object. */
	var GFlag = 7;
}

/** What follows the name of an instruction. */
enum Part {
	/** A number as it is: a count, the number of a local, or a condition as 0 or 1. */
	PNumber(v:Int);

	/** A text from the pool. */
	PText(v:String);

	/** A type from the pool. An empty path is `Dynamic`. */
	PType(path:String);

	/** The name of an instruction that has no line of its own. */
	PWord(v:String);

	/** An operand. */
	PNode(v:Node);
}

/**
 * One instruction of cppia with its operands.
 *
 * An instruction stands in front of its operands, so one that wraps another has to be known before the other is
 * written. A tree of these is made first and written once it is complete.
 */
class Node {
	/** The name of the instruction. */
	public var token(default, null):String;

	/** The line it is written for. */
	public var line(default, null):Int;

	/** What cppia takes its value for. */
	public var gives(default, null):Gives;

	/** What follows its name. */
	public var parts(default, null):Array<Part>;

	/**
	 * @param token The name of the instruction.
	 * @param line The line it is written for.
	 * @param gives What cppia takes its value for.
	 * @param parts What follows its name.
	 */
	public function new(token:String, line:Int, gives:Gives, ?parts:Array<Part>) {
		this.token = token;
		this.line = line;
		this.gives = gives;
		this.parts = parts ?? [];
	}

	/** Writes it and everything below it. */
	public function write(w:Writer):Void {
		w.pos(line);
		w.token(token);
		for (part in parts)
			switch (part) {
				case PNumber(v): w.int(v);
				case PText(v): w.str(v);
				case PType(path): w.type(path);
				case PWord(v): w.token(v);
				case PNode(v): v.write(w);
			}
	}
}
#end
