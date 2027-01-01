package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.syntax.Expr;

/** Something that can be read, and most of the time written: a local, a field, an element. */
class Place {
	/** The values it takes to get there, such as the object a field is of. */
	public var parts(default, null):Array<Term>;

	/** What it holds. */
	public var kind(default, null):Kind;

	/** The local it is, or null. */
	public var local:Null<Frame.Local> = null;

	/** What is wanted for it, where writing it does the conversions itself, or null. */
	public var takes:Null<Kind> = null;

	/** Whether it is an element that functions of an abstract read and write. */
	public var isIndexed:Bool = false;

	/** The declaration of the field it is, when no type is written there. */
	public var from:Null<{}> = null;

	/** Whether only a type parameter is declared for it, so that it can hold null whatever that stands for. */
	public var isOpen:Bool = false;

	/** Whether it is read and written without its accessors, which `@:bypassAccessor` asks for. */
	public var isBare:Bool = false;

	/** Whether the host declares it, so that a number or a truth value becomes the one it holds. */
	public var isHosted:Bool = false;

	/** Whether what is put there is only stored, so that a script may put anything there, see `Convert.stored`. */
	public var isKept:Bool = false;

	/** Whether what it holds came from a getter. */
	public var isGot:Bool = false;

	/** Whether what is written is what a function left in the place of the value it was called on, see `leave`. */
	public var isLeft(default, null):Bool = false;

	var body:Body;
	var reader:Array<Term>->Term;
	var writer:Null<(Array<Term>, Term)->Term>;

	/**
	 * @param body The function it is used in.
	 * @param parts The values it takes to get there.
	 * @param kind What it holds.
	 * @param reader Reads it, given those values.
	 * @param writer Writes it, given those values and what to write, or null when that is not possible.
	 */
	public function new(body:Body, parts:Array<Term>, kind:Kind, reader:Array<Term>->Term, writer:Null<(Array<Term>, Term)->Term>) {
		this.body = body;
		this.parts = parts;
		this.kind = kind;
		this.reader = reader;
		this.writer = writer;
	}

	/** @return What it holds. */
	public inline function read():Term {
		return reader(parts);
	}

	/**
	 * @param v What to put there.
	 * @return What the assignment gives.
	 */
	public function write(v:Term):Term {
		if (writer == null)
			throw new Unsupported('an assignment to something that cannot be assigned to', body.at);
		return writer(parts, v);
	}

	/**
	 * Puts back what a function left in the place of the value it was called on. That is no assignment: a setter does not
	 * hear of it, and nobody is kept from it. What a getter gives Haxe has nothing changed in, so there it is one.
	 *
	 * @param v What to put there.
	 * @return What that gives.
	 */
	public function leave(v:Term):Term {
		if (isGot)
			return write(v);

		var wasBare:Bool = isBare;
		isBare = true;
		isLeft = true;
		var made:Term = write(v);
		isBare = wasBare;
		isLeft = false;
		return made;
	}

	/**
	 * @param v A value.
	 * @return It in the form that can be put there.
	 */
	public function fitted(v:Term):Term {
		if (takes != null)
			return v;
		if (from != null && Types.isUnknown(kind) && Types.isAbstract(v.kind)) {
			body.world.teach(from, v.kind);
			kind = v.kind;
		}
		if (local != null)
			return body.fitted(local, v);

		var wanted:Kind = isOpen && Types.isBasic(Types.plain(kind)) ? KNull(kind) : kind;
		return isOpen || isKept ? body.convert.stored(v, wanted) : body.convert.to(v, wanted, isHosted);
	}

	/** Makes it possible to get there twice without working out anything twice. */
	public function hold():Void {
		for (i => part in parts)
			parts[i] = body.hold(part);
	}

	/** Keeps the way there when anything was written since `mark`. */
	public inline function keep(mark:Int):Void {
		body.keep(parts, parts.length, mark);
	}
}
#end
