package twins.circles;

import twins.circles.Piece;

/** Reads pieces, with functions that say nothing about what they give and need each other for that. */
class Reader {
	var back:List<{at:Int, piece:Piece}> = new List();
	var text:Array<String>;

	public var at:Int = 0;

	public function new(text:String) {
		this.text = text.split(" ");
	}

	inline function push(piece) {
		back.push({at: at, piece: piece});
	}

	function next() {
		var held = back.pop();
		if (held != null)
			return held.piece;
		at++;
		return found();
	}

	function found() {
		while (true) {
			var word = text.shift();
			switch (word) {
				case null:
					return End;
				case "#":
					return skipped();
				case _:
					return Word(word);
			}
		}
	}

	function skipped() {
		text.shift();
		return next();
	}
}

/** Puts pieces together, and is read before what it extends by its name. */
class Adder extends Reader {
	public function isWord():Bool {
		var piece = next();
		push(piece);
		return piece.match(Word(_)) && !piece.match(Word("+" | "-"));
	}

	public function sum() {
		var first = next();
		return behind(first);
	}

	function behind(first) {
		var piece = next();
		return switch (piece) {
			case Word("+"): behind(Sum(first, next()));
			case Word("("):
				var inner = sum();
				behind(Sum(first, inner));
			case Word(")") | End: first;
			case Word(text): behind(Word(shown(first) + text));
			case Sum(_, _): piece;
		}
	}

	public static function shown(piece:Piece) {
		return switch (piece) {
			case End: ".";
			case Word(text): text;
			case Sum(a, b): "<" + shown(a) + shown(b) + ">";
		}
	}
}
