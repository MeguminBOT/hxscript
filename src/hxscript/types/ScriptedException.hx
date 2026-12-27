package hxscript.types;

/** What a script's own exceptions are made from: `class Lost extends haxe.Exception` in a script extends this. */
@:keep
class ScriptedException extends haxe.Exception implements IScriptedInstance {}

/** The same for `class Odd extends haxe.ValueException`. */
@:keep
class ScriptedValueException extends haxe.ValueException implements IScriptedInstance {}
