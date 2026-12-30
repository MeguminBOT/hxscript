package twins.circles;

/** What a reader finds in a text. */
enum Piece {
	End;
	Word(text:String);
	Sum(a:Piece, b:Piece);
}

/** A length. */
abstract Paces(Float) {
	public inline function new(by:Float) {
		this = by;
	}

	@:op(A + B) static inline function add(a:Paces, b:Paces):Paces {
		return new Paces(a.get() + b.get());
	}

	public inline function get():Float {
		return this;
	}

	@:to public inline function told():String {
		return this + " paces";
	}
}
