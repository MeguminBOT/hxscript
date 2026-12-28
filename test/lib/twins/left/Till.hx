package twins.left;

/** Abstracts to leave. */
class Till {}
enum abstract Level(Int) to Int { var Low = 1; var High = 9; }
abstract Cents(Int) from Int { public inline function new(v:Int) this = v; public function raw():Int return this; }
