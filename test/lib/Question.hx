/** One program a script is asked to run, and what it has to answer. */
typedef Question = {
	/** `part/label`, unique in the whole list. This is what `known-failing.txt` and `differences.txt` name. */
	var id:String;

	/** Which part of the language it is about. */
	var part:String;

	/** What it has to answer, as text. Starting with `threw ` it is the error it has to raise. */
	var want:String;

	/** What the library has to report meanwhile. Where nothing is written here it may report nothing. */
	var ?said:String;

	/** The modules, in the order they are added to the world. */
	var modules:Array<Source>;

	/** The class whose static answers, or null when the first module's code is run as a loose script. */
	var entry:Null<String>;

	/** The static of that class to call. */
	var method:String;

	/** Paths of the modules a compiled column leaves to the interpreter. */
	var interpreted:Array<String>;

	/** Which columns are asked. */
	var asked:Asked;

	/** Whether the host starts the world before it compiles it, where compiling would start it otherwise. */
	var ?isStarted:Bool;

	/** The Haxe targets that have what it names, or none for a question every target can be asked. */
	var targets:Array<String>;

	/** For a twin, the same function as Haxe compiled it, which is what the script is compared with. */
	var ?haxe:Void->Void;

	/** What is taken for disputed in it in place of what `Disputed` has. */
	var ?disputed:Map<Int, String>;

	/** Whether it is a test of Haxe's own, which Haxe answers `ok` already. */
	var ?borrowed:Bool;

	/** Whether it is wrong on purpose: see `Decoys`. */
	var ?isDecoy:Bool;
}

/** One module as a case writes it, with `world` standing for the package it will really have. */
typedef Source = {
	var path:String;
	var code:String;
}

/** Which columns a question is meant for. */
enum abstract Asked(Int) {
	/** Every column. */
	var Everywhere = 0;

	/** Interpreted columns only: a loose script is never compiled. */
	var Interpreted = 1;

	/** Compiled columns only: a world with some of its modules left interpreted. */
	var Compiled = 2;
}
