package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import haxe.ds.ObjectMap;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Spot;

/** A local while its function is made ready. */
@:structInit
class Local {
	/** What the script calls it. */
	public var name:String = '';

	/** What it is called in what comes out, which no other local of the outermost function is called. */
	public var id:String;

	/** What it holds. */
	public var kind:Kind;

	/** Whether it holds that in any case. */
	public var isSure:Bool;

	/** What declares it, by which it is known again when the function is done another time. */
	public var from:{};

	/** Whether its type was written down, so that everything put into it is made to fit that. */
	public var isWritten:Bool = false;

	/** Whether it is an argument without a type that a call may leave out. */
	public var isLeft:Bool = false;

	/** Whether nothing is put into it after it was declared. */
	public var isSteady:Bool = false;

	/** Whether it is declared `final`. */
	public var isFinal:Bool = false;

	/** Whether what it holds lies in a list of one, so that a function it is handed to can put something else there. */
	public var isCell:Bool = false;

	/** Whether anything reads or writes it. */
	public var isUsed:Bool = false;

	/** The accessor that stands for reading it, as with a property. */
	public var get:Null<String> = null;

	/** The accessor that stands for writing it. */
	public var set:Null<String> = null;

	/** The static that holds it, when it is a static local. */
	public var kept:Null<String> = null;
}

/** What was found out about a local whose type is not written down. */
typedef Finding = {
	/** What it holds. */
	var kind:Kind;

	/** Whether it holds that in any case. */
	var isSure:Bool;

	/** How often that was found out. */
	var ?count:Int;
}

/** What the outermost function being made ready shares with the functions inside it. */
class Frame {
	/** How often it is found out what a local holds before nothing is said about it anymore. */
	static inline var CHANGES:Int = 8;

	/** How often each name was handed out. */
	var used:Map<String, Int> = [];

	/** What was found out about locals, by what declares them. */
	var findings:ObjectMap<{}, Finding> = new ObjectMap();

	/** The names that are given something after they were declared. */
	var changing:Map<String, Bool> = [];

	/** Whether something was found out too late for what is written already, so that the function has to be done again. */
	public var isOutdated(default, null):Bool = false;

	/** Whether the function is ready. */
	public var isOver:Bool = false;

	/** Asks for the function to be done again. */
	public function redo():Void {
		isOutdated = true;
	}

	/** The statics that hold the static locals. */
	public var statics(default, null):Array<FieldDecl> = [];

	/** The function, or whatever else is made ready by itself. */
	var root:Null<Expr>;

	/** What stands right around each expression, once that was asked for. */
	var around:Null<ObjectMap<Expr, Expr>> = null;

	/** What the script says where an expression was made that stands for it. */
	var meant:ObjectMap<Expr, Expr> = new ObjectMap();

	/** @param body The function, or whatever else is made ready by itself. */
	public function new(body:Null<Expr>) {
		root = body;
		if (body != null)
			look(body);
	}

	/** Takes note that an expression was made that stands for one the script says. */
	public inline function stand(made:Expr, by:Expr):Void {
		meant.set(made, by);
	}

	/**
	 * @param e An expression.
	 * @param pieces What is written for the members of the class.
	 * @return Where it is written, or null for one that was made here.
	 */
	public function placeOf(e:Expr, pieces:Array<Piece>):Null<Spot> {
		if (around == null) {
			around = new ObjectMap();
			if (root != null)
				enclose(root);
			for (piece in pieces)
				switch (piece.root.e) {
					case EFunction(_, inner, _, _, _) | EVar(_, _, inner, _, _, _, _): around.set(inner, piece.root);
					case _:
				}
		}

		var path:Array<Expr> = [meant.get(e) ?? e];
		var outer:Null<Expr> = around.get(path[0]);
		while (outer != null) {
			path.push(outer);
			outer = around.get(outer);
		}
		if (path.length == 1)
			return null;
		path.reverse();
		return new Spot(path);
	}

	function enclose(e:Expr):Void {
		ExprTools.iter(e, function(part:Expr):Void {
			around.set(part, e);
			enclose(part);
		});
	}

	/** Forgets what was written, and keeps what was found out. */
	public function start():Void {
		used = [];
		statics = [];
		isOutdated = false;
	}

	/**
	 * @param id What a local is called in the script.
	 * @return A name no other local of the outermost function has.
	 */
	public function name(id:String):String {
		var count:Int = (used.get(id) ?? 0) + 1;
		used.set(id, count);
		return count == 1 ? id : '$id@$count';
	}

	/** @return A name for something that is held for a moment. */
	public inline function temporary():String {
		return name('held@');
	}

	/** @return Whether anything is put into a local of that name after it was declared. */
	public inline function changes(id:String):Bool {
		return changing.exists(id);
	}

	/** Takes note that something is put into a local of that name in a way that is only seen now. */
	public function change(id:String):Void {
		if (changing.exists(id))
			return;
		changing.set(id, true);
		isOutdated = true;
	}

	/** @return What was found out about the local that `from` declares, or null. */
	public inline function finding(from:{}):Null<Finding> {
		return findings.get(from);
	}

	/**
	 * Takes note of what a local holds, for the next time the function is done. One about which something else is found out
	 * again and again holds anything.
	 *
	 * @param from What declares it.
	 * @param kind What it holds.
	 * @param isSure Whether it holds that in any case.
	 */
	public function decide(from:{}, kind:Kind, isSure:Bool):Void {
		var count:Int = (findings.get(from)?.count ?? 0) + 1;
		findings.set(from, count > CHANGES ? {kind: KUnknown, isSure: false, count: count} : {kind: kind, isSure: isSure, count: count});
		isOutdated = true;
	}

	/** Finds the names that are given something. */
	function look(e:Expr):Void {
		switch (e.e) {
			case EBinop(op, target, _) if (op == '=' || isAssignment(op)): note(target);
			case EUnop('++' | '--', _, target): note(target);
			case _:
		}

		ExprTools.iter(e, look);
	}

	function note(target:Expr):Void {
		switch (target.e) {
			case EIdent(id): changing.set(id, true);
			case EParent(inner): note(inner);
			case _:
		}
	}

	/** @return Whether an operator puts its result back into its first operand. */
	public static function isAssignment(op:String):Bool {
		return op.length > 1 && StringTools.fastCodeAt(op, op.length - 1) == '='.code && op != '==' && op != '!=' && op != '<=' && op != '>=';
	}
}
#end
